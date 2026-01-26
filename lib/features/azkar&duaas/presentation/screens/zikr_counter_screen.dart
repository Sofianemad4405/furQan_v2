import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

/// Screen for counting zikr repetitions with audio playback
class ZikrCounterScreen extends StatefulWidget {
  final ZikrItemEntity zikr;
  final AzkarCategoryEntity category;
  final List<Color> gradient;
  final IconData icon;
  final VoidCallback onBack;

  const ZikrCounterScreen({
    super.key,
    required this.zikr,
    required this.category,
    required this.gradient,
    required this.icon,
    required this.onBack,
  });

  @override
  State<ZikrCounterScreen> createState() => _ZikrCounterScreenState();
}

class _ZikrCounterScreenState extends State<ZikrCounterScreen>
    with SingleTickerProviderStateMixin {
  int count = 0;
  bool _hasCompletedOnce = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  late ConfettiController _confettiController;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _scaleController, curve: Curves.easeOut));
    GlobalAudioManager().registerPlayer(_audioPlayer, 'zikr_counter');
    _initAudio();
  }

  Future<void> _initAudio() async {
    debugPrint('🎵 [ZikrCounter] Initializing audio...');
    debugPrint('🎵 [ZikrCounter] Zikr audioUrl: ${widget.zikr.audioUrl}');
    debugPrint(
      '🎵 [ZikrCounter] Category audioUrl: ${widget.category.audioUrl}',
    );

    _positionSubscription = _audioPlayer.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _durationSubscription = _audioPlayer.durationStream.listen((dur) {
      if (mounted && dur != null) setState(() => _duration = dur);
    });

    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      debugPrint(
        '🎵 [ZikrCounter] Player state changed: ${state.processingState}',
      );
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          if (state.processingState == ProcessingState.completed) {
            _isPlaying = false;
            _position = Duration.zero;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    GlobalAudioManager().unregisterPlayer('zikr_counter');
    _audioPlayer.dispose();
    _confettiController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _increment() {
    _incrementBy(1);
  }

  void _incrementBy(int amount) {
    setState(() => count += amount);
    HapticFeedback.lightImpact();

    // Record progress to database
    context.read<UserProgressCubit>().recordDuasAndAzkar(count: amount);

    // Trigger scale animation
    _scaleController.forward().then((_) => _scaleController.reverse());

    // Check if target just reached or exceeded
    if (count >= widget.zikr.repeatCount && !_hasCompletedOnce) {
      _hasCompletedOnce = true;
      _confettiController.play();
      HapticFeedback.heavyImpact();
    }
  }

  void _reset() {
    setState(() {
      count = 0;
      _hasCompletedOnce = false;
    });
    HapticFeedback.mediumImpact();
  }

  String get _audioUrl {
    if (widget.zikr.audioUrl.isNotEmpty) {
      return widget.zikr.audioUrl;
    }
    return widget.category.audioUrl;
  }

  Future<void> _togglePlay() async {
    final audioUrl = _audioUrl;
    debugPrint('🔊 [ZikrCounter] Play button pressed');
    debugPrint('🔊 [ZikrCounter] Audio URL: $audioUrl');

    if (audioUrl.isEmpty) {
      debugPrint('❌ [ZikrCounter] Audio URL is empty!');
      return;
    }

    try {
      if (_isPlaying) {
        debugPrint('⏸️ [ZikrCounter] Pausing audio...');
        await _audioPlayer.pause();
      } else {
        // Stop all other audio sources first (single audio source rule)
        await GlobalAudioManager().stopAllExcept('zikr_counter');

        if (_audioPlayer.processingState == ProcessingState.idle ||
            _audioPlayer.processingState == ProcessingState.completed) {
          debugPrint('🔗 [ZikrCounter] Setting URL: $audioUrl');
          await _audioPlayer.setUrl(audioUrl);
          debugPrint(
            '✅ [ZikrCounter] URL set successfully, duration: ${_audioPlayer.duration}',
          );
        }
        debugPrint('▶️ [ZikrCounter] Starting playback...');
        await _audioPlayer.play();
        debugPrint('✅ [ZikrCounter] Play started');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [ZikrCounter] Error playing audio: $e');
      debugPrint('❌ [ZikrCounter] Stack trace: $stackTrace');
    }
  }

  Future<void> _rewind() async {
    final newPosition = _position - const Duration(seconds: 10);
    await _audioPlayer.seek(
      newPosition < Duration.zero ? Duration.zero : newPosition,
    );
  }

  //increase audio player (the reverse of rewind)
  Future<void> _fastForward() async {
    final newPosition = _position + const Duration(seconds: 10);
    await _audioPlayer.seek(newPosition > _duration ? _duration : newPosition);
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(1, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompleted = count >= widget.zikr.repeatCount;
    final isExceeded = count > widget.zikr.repeatCount;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onBack();
      },
      child: Scaffold(
        backgroundColor: isDark ? AzkarTheme.bgDark : Colors.grey.shade100,
        body: Stack(
          children: [
            SafeArea(
              child: isLandscape
                  ? _buildLandscapeLayout(
                      isDark,
                      isCompleted,
                      isExceeded,
                      responsive,
                    )
                  : _buildPortraitLayout(
                      isDark,
                      isCompleted,
                      isExceeded,
                      responsive,
                    ),
            ),
            // Confetti overlay
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirection: pi / 2,
                maxBlastForce: 5,
                minBlastForce: 2,
                emissionFrequency: 0.05,
                numberOfParticles: 50,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple,
                  Colors.amber,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(
    bool isDark,
    bool isCompleted,
    bool isExceeded,
    Responsive responsive,
  ) {
    return Column(
      children: [
        _buildHeader(isDark, responsive),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(20)),
              child: Column(
                children: [
                  SizedBox(height: responsive.sp(16)),
                  _buildArabicCard(isDark, responsive, false),
                  SizedBox(height: responsive.sp(24)),
                  _buildAudioControls(isDark, responsive),
                  SizedBox(height: responsive.sp(40)),
                  _buildCounter(
                    isDark,
                    isCompleted,
                    isExceeded,
                    responsive,
                    false,
                  ),
                  SizedBox(height: responsive.sp(16)),
                  Text(
                    'azkar_tap_to_count'.tr(),
                    style: AzkarTheme.mainFont.copyWith(
                      fontSize: responsive.fontSize(12),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                      color: AzkarTheme.textSec,
                    ),
                  ),
                  SizedBox(height: responsive.sp(20)),
                  if (count > 0) _buildResetButton(isDark, responsive, false),
                  SizedBox(height: responsive.sp(40)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLandscapeLayout(
    bool isDark,
    bool isCompleted,
    bool isExceeded,
    Responsive responsive,
  ) {
    return Row(
      children: [
        // Left side - Header, Arabic card, Audio controls
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildCompactHeader(isDark, responsive),
                const SizedBox(height: 8),
                Expanded(child: _buildArabicCard(isDark, responsive, true)),
                const SizedBox(height: 12),
                _buildCompactAudioControls(isDark, responsive),
              ],
            ),
          ),
        ),
        // Right side - Counter
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildCounter(
                  isDark,
                  isCompleted,
                  isExceeded,
                  responsive,
                  true,
                ),
                const SizedBox(height: 8),
                Text(
                  'azkar_tap_to_count'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: AzkarTheme.textSec,
                  ),
                ),
                const SizedBox(height: 12),
                if (count > 0) _buildResetButton(isDark, responsive, true),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactHeader(bool isDark, Responsive responsive) {
    return Row(
      children: [
        GestureDetector(
          onTap: widget.onBack,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.arrow_back,
              color: isDark ? Colors.white : Colors.black87,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            widget.category.title,
            style: AzkarTheme.mainFont.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactAudioControls(bool isDark, Responsive responsive) {
    return Row(
      children: [
        // Progress slider
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
              activeTrackColor: AzkarTheme.emerald,
              inactiveTrackColor: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.shade300,
              thumbColor: AzkarTheme.emerald,
              overlayColor: AzkarTheme.emerald.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: _duration.inMilliseconds > 0
                  ? (_position.inMilliseconds / _duration.inMilliseconds).clamp(
                      0.0,
                      1.0,
                    )
                  : 0.0,
              onChanged: (value) async {
                final newPosition = Duration(
                  milliseconds: (value * _duration.inMilliseconds).toInt(),
                );
                await _audioPlayer.seek(newPosition);
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Play button
        GestureDetector(
          onTap: _togglePlay,
          child: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AzkarTheme.emerald,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(20),
        responsive.sp(16),
        responsive.sp(20),
        responsive.sp(8),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: Container(
              width: responsive.sp(40),
              height: responsive.sp(40),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(responsive.radius(12)),
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black87,
                size: responsive.iconSize(20),
              ),
            ),
          ),
          SizedBox(width: responsive.sp(16)),
          Expanded(
            child: Text(
              widget.category.title,
              style: AzkarTheme.mainFont.copyWith(
                fontSize: responsive.fontSize(16),
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: responsive.sp(56)),
        ],
      ),
    );
  }

  Widget _buildArabicCard(
    bool isDark,
    Responsive responsive, [
    bool isCompact = false,
  ]) {
    final padding = isCompact ? 12.0 : responsive.sp(24);
    final fontSize = isCompact ? 20.0 : responsive.fontSize(24);
    final lineHeight = isCompact ? 1.6 : 2.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isDark ? AzkarTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(
          isCompact ? 12 : responsive.radius(20),
        ),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: SingleChildScrollView(
        child: Text(
          widget.zikr.arabicText,
          style: AzkarTheme.arabicFont.copyWith(
            fontSize: fontSize,
            height: lineHeight,
            color: isDark ? Colors.white : Colors.black87,
          ),
          textAlign: TextAlign.right,
          textDirection: ui.TextDirection.rtl,
        ),
      ),
    );
  }

  Widget _buildAudioControls(bool isDark, Responsive responsive) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              _formatDuration(_position),
              style: AzkarTheme.mainFont.copyWith(
                fontSize: responsive.fontSize(12),
                color: AzkarTheme.textSec,
              ),
            ),
            SizedBox(width: responsive.sp(12)),
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: responsive.sp(3),
                  thumbShape: RoundSliderThumbShape(
                    enabledThumbRadius: responsive.sp(6),
                  ),
                  overlayShape: RoundSliderOverlayShape(
                    overlayRadius: responsive.sp(14),
                  ),
                  activeTrackColor: AzkarTheme.emerald,
                  inactiveTrackColor: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.grey.shade300,
                  thumbColor: AzkarTheme.emerald,
                  overlayColor: AzkarTheme.emerald.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: _duration.inMilliseconds > 0
                      ? (_position.inMilliseconds / _duration.inMilliseconds)
                            .clamp(0.0, 1.0)
                      : 0.0,
                  onChanged: (value) async {
                    final newPosition = Duration(
                      milliseconds: (value * _duration.inMilliseconds).toInt(),
                    );
                    await _audioPlayer.seek(newPosition);
                  },
                ),
              ),
            ),
            SizedBox(width: responsive.sp(12)),
            Text(
              _duration.inMilliseconds > 0
                  ? _formatDuration(_duration)
                  : "0:00",
              style: AzkarTheme.mainFont.copyWith(
                fontSize: responsive.fontSize(12),
                color: AzkarTheme.textSec,
              ),
            ),
          ],
        ),
        SizedBox(height: responsive.sp(16)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _rewind,
              child: Icon(
                Icons.replay_10,
                color: isDark ? Colors.white70 : Colors.black54,
                size: responsive.iconSize(28),
              ),
            ),
            SizedBox(width: responsive.sp(32)),
            GestureDetector(
              onTap: _togglePlay,
              child: Container(
                width: responsive.sp(56),
                height: responsive.sp(56),
                decoration: const BoxDecoration(
                  color: AzkarTheme.emerald,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: responsive.iconSize(32),
                ),
              ),
            ),
            SizedBox(width: responsive.sp(32)),
            GestureDetector(
              onTap: _fastForward,
              child: Icon(
                Icons.forward_10,
                color: isDark ? Colors.white70 : Colors.black54,
                size: responsive.iconSize(28),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCounter(
    bool isDark,
    bool isCompleted,
    bool isExceeded,
    Responsive responsive, [
    bool isCompact = false,
  ]) {
    final size = isCompact ? 120.0 : responsive.sp(180);
    final countFontSize = isCompact ? 36.0 : responsive.fontSize(56);
    final targetFontSize = isCompact ? 10.0 : responsive.fontSize(12);
    final checkIconSize = isCompact ? 32.0 : responsive.iconSize(48);
    final borderWidth = isCompact
        ? 3.0
        : (isCompleted || isExceeded ? responsive.sp(4) : responsive.sp(3));

    Color borderColor;
    if (isExceeded) {
      borderColor = Colors.amber;
    } else if (isCompleted) {
      borderColor = AzkarTheme.emerald;
    } else {
      borderColor = isDark
          ? Colors.white.withValues(alpha: 0.1)
          : Colors.grey.shade300;
    }

    return GestureDetector(
      onTap: _increment,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? AzkarTheme.cardDark : Colors.white,
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: isCompact ? 10 : responsive.sp(20),
                offset: Offset(0, isCompact ? 3 : responsive.sp(5)),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isCompleted && !isExceeded)
                Icon(
                  Icons.check_circle,
                  color: AzkarTheme.emerald,
                  size: checkIconSize,
                )
              else
                Text(
                  "$count",
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: countFontSize,
                    fontWeight: FontWeight.w300,
                    color: isExceeded
                        ? Colors.amber
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
              SizedBox(height: isCompact ? 2 : responsive.sp(4)),
              Text(
                "${'azkar_target'.tr()}: ${widget.zikr.repeatCount}",
                style: AzkarTheme.mainFont.copyWith(
                  fontSize: targetFontSize,
                  fontWeight: FontWeight.w500,
                  letterSpacing: isCompact ? 0.5 : 1,
                  color: AzkarTheme.textSec,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResetButton(
    bool isDark,
    Responsive responsive, [
    bool isCompact = false,
  ]) {
    return GestureDetector(
      onTap: _reset,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 16 : responsive.sp(24),
          vertical: isCompact ? 8 : responsive.sp(12),
        ),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(
            isCompact ? 12 : responsive.radius(20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.refresh,
              size: isCompact ? 14 : responsive.iconSize(16),
              color: AzkarTheme.textSec,
            ),
            SizedBox(width: isCompact ? 6 : responsive.sp(8)),
            Text(
              'azkar_reset'.tr(),
              style: AzkarTheme.mainFont.copyWith(
                fontSize: isCompact ? 12 : responsive.fontSize(14),
                color: AzkarTheme.textSec,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
