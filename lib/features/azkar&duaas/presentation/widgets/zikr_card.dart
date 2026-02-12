import 'dart:async';
import 'dart:ui' as ui;

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';

import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';

class ZikrCard extends StatefulWidget {
  final ZikrItemEntity zikr;
  final String audioUrl;
  final List<Color> gradient;
  final VoidCallback onTap;
  final Responsive responsive;
  final VoidCallback onCompleted;
  final bool isFavorite;
  final ValueChanged<bool>? onFavoriteToggle;
  final VoidCallback? onReminderTap;

  const ZikrCard({
    super.key,
    required this.zikr,
    required this.audioUrl,
    required this.gradient,
    required this.onTap,
    required this.responsive,
    required this.onCompleted,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.onReminderTap,
  });

  @override
  State<ZikrCard> createState() => _ZikrCardState();
}

class _ZikrCardState extends State<ZikrCard>
    with SingleTickerProviderStateMixin {
  int _count = 0;
  bool _hasCompletedOnce = false;
  bool _showTranslation = false;

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  late final String _playerId;

  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _playerId = 'azkar_inline_${widget.zikr.hashCode}';
    GlobalAudioManager().registerPlayer(_audioPlayer, _playerId);
    _initAudioListeners();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
  }

  void _initAudioListeners() {
    _positionSubscription = _audioPlayer.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _durationSubscription = _audioPlayer.durationStream.listen((dur) {
      if (mounted && dur != null) setState(() => _duration = dur);
    });

    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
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
    GlobalAudioManager().unregisterPlayer(_playerId);
    _audioPlayer.dispose();
    _scaleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _incrementCount() {
    setState(() => _count++);
    HapticFeedback.lightImpact();

    _scaleController.forward().then((_) => _scaleController.reverse());
    context.read<UserProgressCubit>().recordDuasAndAzkar(count: 1);

    if (_count >= widget.zikr.repeatCount && !_hasCompletedOnce) {
      _hasCompletedOnce = true;
      HapticFeedback.heavyImpact();
      _confettiController.play();

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          widget.onCompleted();
        }
      });
    }
  }

  void _resetCount() {
    setState(() {
      _count = 0;
      _hasCompletedOnce = false;
    });
    HapticFeedback.mediumImpact();
  }

  Future<void> _togglePlay() async {
    if (widget.audioUrl.isEmpty) return;

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        GlobalAudioManager().stopAllExcept(_playerId);
        if (_audioPlayer.processingState == ProcessingState.idle ||
            _audioPlayer.processingState == ProcessingState.completed) {
          await _audioPlayer.setUrl(widget.audioUrl);
        }
        await _audioPlayer.play();
      }
    } catch (e) {
      debugPrint('❌ [ZikrCard] Error playing audio: $e');
    }
  }

  Future<void> _seekBackward() async {
    final newPos = _position - const Duration(seconds: 10);
    await _audioPlayer.seek(newPos < Duration.zero ? Duration.zero : newPos);
  }

  Future<void> _seekForward() async {
    final newPos = _position + const Duration(seconds: 10);
    await _audioPlayer.seek(newPos > _duration ? _duration : newPos);
  }

  double get _progress {
    if (_duration.inMilliseconds == 0) return 0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(
      0.0,
      1.0,
    );
  }

  double get _counterProgress {
    if (widget.zikr.repeatCount == 0) return 0;
    return (_count / widget.zikr.repeatCount).clamp(0.0, 1.0);
  }

  bool get _isCompleted => _count >= widget.zikr.repeatCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = widget.responsive;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AzkarTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          border: Border.all(
            color: _isCompleted
                ? AzkarTheme.emerald.withValues(alpha: 0.5)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.05)),
            width: _isCompleted ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isDark, responsive),
              _buildCounterArea(isDark, responsive),
              _buildAudioControls(isDark, responsive),
              _buildActionButtons(isDark, responsive),
              if (_showTranslation && widget.zikr.translatedText.isNotEmpty)
                _buildTranslation(isDark, responsive),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(12),
      ),
      decoration: BoxDecoration(
        color: _isCompleted
            ? AzkarTheme.emerald.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(responsive.radius(20)),
        ),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: responsive.sp(42),
            height: responsive.sp(42),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(2),
                  child: CircularProgressIndicator(
                    value: _counterProgress,
                    strokeWidth: 3,
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      _isCompleted ? AzkarTheme.emerald : widget.gradient.first,
                    ),
                  ),
                ),
                Text(
                  '$_count',
                  style: TextStyle(
                    fontSize: responsive.fontSize(14),
                    fontWeight: FontWeight.bold,
                    color: _isCompleted
                        ? AzkarTheme.emerald
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
                if (_isCompleted)
                  Positioned(
                    bottom: -1,
                    right: -1,
                    child: Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: isDark ? AzkarTheme.cardDark : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.check_circle,
                        color: AzkarTheme.emerald,
                        size: responsive.iconSize(14),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: responsive.sp(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'azkar_tap_to_count'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: responsive.fontSize(11),
                    fontWeight: FontWeight.w600,
                    color: AzkarTheme.emerald,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: responsive.sp(2)),
                Text(
                  '${'azkar_target'.tr()}: ${widget.zikr.repeatCount}',
                  style: TextStyle(
                    fontSize: responsive.fontSize(10),
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
          if (_count > 0)
            GestureDetector(
              onTap: _resetCount,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.sp(12),
                  vertical: responsive.sp(6),
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(responsive.radius(12)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh,
                      size: responsive.iconSize(14),
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    SizedBox(width: responsive.sp(4)),
                    Text(
                      'azkar_reset'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(11),
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCounterArea(bool isDark, Responsive responsive) {
    return GestureDetector(
      onTap: _count < widget.zikr.repeatCount ? _incrementCount : null,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              AzkarTheme.emerald,
              Colors.amber,
              Colors.blue,
              Colors.pink,
            ],
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(responsive.sp(16)),
            child: Column(
              children: [
                Text(
                  widget.zikr.arabicText,
                  style: AzkarTheme.arabicFont.copyWith(
                    fontSize: responsive.fontSize(20),
                    height: 1.8,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.right,
                  textDirection: ui.TextDirection.rtl,
                ),
                SizedBox(height: responsive.sp(8)),
                Text(
                  '✨ ${'azkar_tap_anywhere'.tr()}',
                  style: TextStyle(
                    fontSize: responsive.fontSize(11),
                    color: isDark ? Colors.white38 : Colors.black26,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioControls(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(12),
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _seekBackward,
                child: Icon(
                  Icons.replay_10,
                  color: isDark ? Colors.white54 : Colors.black45,
                  size: responsive.iconSize(22),
                ),
              ),
              SizedBox(width: responsive.sp(12)),
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  width: responsive.sp(40),
                  height: responsive.sp(40),
                  decoration: const BoxDecoration(
                    color: AzkarTheme.emerald,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: responsive.iconSize(24),
                  ),
                ),
              ),
              SizedBox(width: responsive.sp(12)),
              GestureDetector(
                onTap: _seekForward,
                child: Icon(
                  Icons.forward_10,
                  color: isDark ? Colors.white54 : Colors.black45,
                  size: responsive.iconSize(22),
                ),
              ),
              SizedBox(width: responsive.sp(16)),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: responsive.sp(4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: _progress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AzkarTheme.emerald,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    if (_duration.inSeconds > 0)
                      Padding(
                        padding: EdgeInsets.only(top: responsive.sp(4)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(_position),
                              style: TextStyle(
                                fontSize: responsive.fontSize(9),
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                            Text(
                              _formatDuration(_duration),
                              style: TextStyle(
                                fontSize: responsive.fontSize(9),
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: responsive.sp(12)),
              GestureDetector(
                onTap: () =>
                    setState(() => _showTranslation = !_showTranslation),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showTranslation
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AzkarTheme.textSec,
                      size: responsive.iconSize(24),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isDark, Responsive responsive) {
    if (widget.onFavoriteToggle == null && widget.onReminderTap == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.02)
            : Colors.grey.withValues(alpha: 0.02),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(responsive.radius(20)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Favorite Button
          if (widget.onFavoriteToggle != null)
            TextButton.icon(
              onPressed: () => widget.onFavoriteToggle!(!widget.isFavorite),
              icon: Icon(
                widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: widget.isFavorite
                    ? Colors.red
                    : (isDark ? Colors.white54 : Colors.black45),
                size: responsive.iconSize(20),
              ),
              label: Text(
                widget.isFavorite ? 'Saved' : 'Save',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                  fontSize: responsive.fontSize(12),
                ),
              ),
            ),

          // Reminder Button
          if (widget.onReminderTap != null)
            TextButton.icon(
              onPressed: widget.onReminderTap,
              icon: Icon(
                Icons.notifications_active_outlined,
                color: isDark ? Colors.white54 : Colors.black45,
                size: responsive.iconSize(20),
              ),
              label: Text(
                'Reminder',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                  fontSize: responsive.fontSize(12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTranslation(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(16),
        0,
        responsive.sp(16),
        responsive.sp(16),
      ),
      child: Text(
        widget.zikr.translatedText,
        textDirection: ui.TextDirection.ltr,
        style: TextStyle(
          fontSize: responsive.fontSize(14),
          color: isDark ? Colors.white70 : Colors.black54,
          height: 1.5,
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes.toString();
    final sec = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$min:$sec';
  }
}
