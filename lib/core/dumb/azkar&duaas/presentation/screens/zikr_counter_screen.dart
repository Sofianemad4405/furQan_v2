import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';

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
              child: Column(
                children: [
                  _buildHeader(isDark),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            _buildArabicCard(isDark),
                            const SizedBox(height: 24),
                            _buildAudioControls(isDark),
                            const SizedBox(height: 40),
                            _buildCounter(isDark, isCompleted, isExceeded),
                            const SizedBox(height: 16),
                            Text(
                              'azkar_tap_to_count'.tr(),
                              style: AzkarTheme.mainFont.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2,
                                color: AzkarTheme.textSec,
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (count > 0) _buildResetButton(isDark),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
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

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black87,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              widget.category.title,
              style: AzkarTheme.mainFont.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 56),
        ],
      ),
    );
  }

  Widget _buildArabicCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AzkarTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Text(
        widget.zikr.arabicText,
        style: AzkarTheme.arabicFont.copyWith(
          fontSize: 24,
          height: 2.0,
          color: isDark ? Colors.white : Colors.black87,
        ),
        textAlign: TextAlign.right,
        textDirection: ui.TextDirection.rtl,
      ),
    );
  }

  Widget _buildAudioControls(bool isDark) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              _formatDuration(_position),
              style: AzkarTheme.mainFont.copyWith(
                fontSize: 12,
                color: AzkarTheme.textSec,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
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
            const SizedBox(width: 12),
            Text(
              _duration.inMilliseconds > 0
                  ? _formatDuration(_duration)
                  : "0:00",
              style: AzkarTheme.mainFont.copyWith(
                fontSize: 12,
                color: AzkarTheme.textSec,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _rewind,
              child: Icon(
                Icons.replay_10,
                color: isDark ? Colors.white70 : Colors.black54,
                size: 28,
              ),
            ),
            const SizedBox(width: 32),
            GestureDetector(
              onTap: _togglePlay,
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AzkarTheme.emerald,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(width: 32),
            GestureDetector(
              onTap: () => _incrementBy(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isDark ? Colors.white70 : Colors.black54,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "+10",
                  style: AzkarTheme.mainFont.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCounter(bool isDark, bool isCompleted, bool isExceeded) {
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
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? AzkarTheme.cardDark : Colors.white,
            border: Border.all(
              color: borderColor,
              width: isCompleted || isExceeded ? 4 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isCompleted && !isExceeded)
                const Icon(
                  Icons.check_circle,
                  color: AzkarTheme.emerald,
                  size: 48,
                )
              else
                Text(
                  "$count",
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: 56,
                    fontWeight: FontWeight.w300,
                    color: isExceeded
                        ? Colors.amber
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                "${'azkar_target'.tr()}: ${widget.zikr.repeatCount}",
                style: AzkarTheme.mainFont.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1,
                  color: AzkarTheme.textSec,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResetButton(bool isDark) {
    return GestureDetector(
      onTap: _reset,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.refresh, size: 16, color: AzkarTheme.textSec),
            const SizedBox(width: 8),
            Text(
              'azkar_reset'.tr(),
              style: AzkarTheme.mainFont.copyWith(
                fontSize: 14,
                color: AzkarTheme.textSec,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
