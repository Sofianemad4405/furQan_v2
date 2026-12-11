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
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/zikr_progress.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/shareable_zikr_card.dart';
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ZikrCard extends StatefulWidget {
  final ZikrItemEntity zikr;
  final String categoryName;
  final String audioUrl;
  final List<Color> gradient;
  final VoidCallback onTap;
  final Responsive responsive;
  final bool isBookmarked;
  final ValueChanged<bool>? onBookmarkToggle;
  final VoidCallback? onDelete;

  /// Shared counts, so a count survives the card being disposed. Cards
  /// without one count on their own.
  final ZikrProgress? progress;

  /// Called once, on the tap that reaches the target.
  final VoidCallback? onCompleted;

  const ZikrCard({
    super.key,
    required this.zikr,
    required this.categoryName,
    required this.audioUrl,
    required this.gradient,
    required this.onTap,
    required this.responsive,
    this.isBookmarked = false,
    this.onBookmarkToggle,
    this.onDelete,
    this.progress,
    this.onCompleted,
  });

  @override
  State<ZikrCard> createState() => _ZikrCardState();
}

class _ZikrCardState extends State<ZikrCard>
    with SingleTickerProviderStateMixin {
  late final ZikrProgress _counts = widget.progress ?? ZikrProgress();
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

  int get _count => _counts.countOf(widget.zikr);
  int get _target => _counts.targetOf(widget.zikr);

  void _incrementCount() {
    final reachedTarget = _counts.increment(widget.zikr);
    setState(() {});
    HapticFeedback.lightImpact();

    _scaleController.forward().then((_) => _scaleController.reverse());
    context.read<UserProgressCubit>().recordDuasAndAzkar(count: 1);

    if (reachedTarget) {
      HapticFeedback.heavyImpact();
      _confettiController.play();
      widget.onCompleted?.call();
    }
  }

  void _resetCount() {
    setState(() => _counts.reset(widget.zikr));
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
    return (_count / _target).clamp(0.0, 1.0);
  }

  bool get _isCompleted => _counts.isCompleted(widget.zikr);

  Future<void> _shareZikrAsCard({required GlobalKey repaintBoundaryKey}) async {
    try {
      final boundary =
          repaintBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return;

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'zikr_${widget.zikr.id}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Zikr from FurQan App',
          subject: 'Zikr - FurQan App',
        ),
      );
    } catch (e) {
      debugPrint('🔴 Share error: $e');
    }
  }

  void _showShareZikrSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final repaintBoundaryKey = GlobalKey();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'azkar_share'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Transform.scale(
                    scale: 0.9,
                    child: ShareableZikrCard(
                      zikr: widget.zikr,
                      categoryName: widget.categoryName,
                      repaintBoundaryKey: repaintBoundaryKey,
                      isArabic: isArabic,
                      isDarkMode: isDark,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await _shareZikrAsCard(
                        repaintBoundaryKey: repaintBoundaryKey,
                      );
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
                    },
                    icon: const Icon(Icons.share, size: 20),
                    label: Text(
                      'azkar_share'.tr(),
                      style: const TextStyle(
                        fontFamily: "IBM Plex Sans Arabic",
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AzkarTheme.emerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = widget.responsive;

    return Container(
      width: double.infinity,
      color: Colors.transparent,
      child: Stack(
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
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(isDark, responsive),
                SizedBox(height: responsive.sp(16)),
                _buildArabicText(isDark, responsive),
                SizedBox(height: responsive.sp(32)),
                _buildCleanCounter(isDark, responsive),
                SizedBox(height: responsive.sp(24)),
                if (widget.audioUrl.isNotEmpty)
                  _buildAudioControls(isDark, responsive),
                // For items without audio (like personal duas),
                // show a standalone translation toggle + translation text
                if (widget.audioUrl.isEmpty &&
                    widget.zikr.translatedText.isNotEmpty) ...[
                  _buildStandaloneTranslationToggle(isDark, responsive),
                ],
                if (_showTranslation && widget.zikr.translatedText.isNotEmpty)
                  _buildTranslation(isDark, responsive),
                SizedBox(height: responsive.sp(32)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Left: Bookmark Icon & Share Icon
          Row(
            children: [
              if (widget.onBookmarkToggle != null) ...[
                GestureDetector(
                  onTap: () => widget.onBookmarkToggle!(!widget.isBookmarked),
                  child: Container(
                    padding: EdgeInsets.all(responsive.sp(10)),
                    decoration: BoxDecoration(
                      color: widget.isBookmarked
                          ? AzkarTheme.emerald.withValues(alpha: 0.1)
                          : (isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.black.withValues(alpha: 0.05)),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: widget.isBookmarked
                          ? AzkarTheme.emerald
                          : (isDark ? Colors.white70 : Colors.black87),
                      size: responsive.iconSize(22),
                    ),
                  ),
                ),
                SizedBox(width: responsive.sp(8)),
              ],
              // GestureDetector(
              //   onTap: _showShareZikrSheet,
              //   child: Container(
              //     padding: EdgeInsets.all(responsive.sp(10)),
              //     decoration: BoxDecoration(
              //       color: isDark
              //           ? Colors.white.withValues(alpha: 0.05)
              //           : Colors.black.withValues(alpha: 0.05),
              //       shape: BoxShape.circle,
              //     ),
              //     child: Icon(
              //       Icons.share_rounded,
              //       color: isDark ? Colors.white70 : Colors.black87,
              //       size: responsive.iconSize(22),
              //     ),
              //   ),
              // ),
              if (widget.onDelete != null) ...[
                GestureDetector(
                  onTap: widget.onDelete,
                  child: Container(
                    padding: EdgeInsets.all(responsive.sp(10)),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                      size: responsive.iconSize(22),
                    ),
                  ),
                ),
                SizedBox(width: responsive.sp(8)),
              ],
            ],
          ),
          // Top Right: Target Indicator
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.sp(12),
              vertical: responsive.sp(6),
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(responsive.radius(20)),
            ),
            child: Text(
              '${'azkar_target'.tr()} ${localizeNumber(_target, context)}',
              style: TextStyle(
                fontSize: responsive.fontSize(12),
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArabicText(bool isDark, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
      child: Text(
        widget.zikr.arabicText,
        style: AzkarTheme.arabicFont.copyWith(
          fontSize: responsive.fontSize(24),
          height: 1.8,
          color: isDark ? Colors.white : Colors.black87,
        ),
        textAlign: TextAlign.center,
        textDirection: ui.TextDirection.rtl,
      ),
    );
  }

  Widget _buildCleanCounter(bool isDark, Responsive responsive) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: _incrementCount,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              width: responsive.sp(160),
              height: responsive.sp(160),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isCompleted
                    ? AzkarTheme.emerald
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.03)),
                boxShadow: _isCompleted
                    ? [
                        BoxShadow(
                          color: AzkarTheme.emerald.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : [],
                border: Border.all(
                  color: _isCompleted
                      ? AzkarTheme.emerald
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.1)),
                  width: 2,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!_isCompleted)
                    SizedBox(
                      width: responsive.sp(160),
                      height: responsive.sp(160),
                      child: CircularProgressIndicator(
                        value: _counterProgress,
                        strokeWidth: 4,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation(
                          widget.gradient.first,
                        ),
                      ),
                    ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        localizeNumber(_count, context),
                        style: TextStyle(
                          fontSize: responsive.fontSize(48),
                          fontWeight: FontWeight.bold,
                          color: _isCompleted
                              ? Colors.white
                              : (isDark ? Colors.white : Colors.black),
                          height: 1.1,
                        ),
                      ),
                      Text(
                        '/${localizeNumber(_target, context)}',
                        style: TextStyle(
                          fontSize: responsive.fontSize(16),
                          fontWeight: FontWeight.w600,
                          color: _isCompleted
                              ? Colors.white70
                              : (isDark ? Colors.white54 : Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: responsive.sp(24)),
            // Replaced reset button outside the bookmark area, put here instead
            if (_count > 0 && !_isCompleted)
              GestureDetector(
                onTap: _resetCount,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.sp(16),
                    vertical: responsive.sp(8),
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(responsive.radius(20)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: responsive.iconSize(16),
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                      SizedBox(width: responsive.sp(8)),
                      Text(
                        'azkar_reset'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(12),
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioControls(bool isDark, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.sp(16),
          vertical: responsive.sp(12),
        ),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.03)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(responsive.radius(16)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: _seekBackward,
                  child: Icon(
                    Icons.replay_10_rounded,
                    color: isDark ? Colors.white54 : Colors.black45,
                    size: responsive.iconSize(24),
                  ),
                ),
                SizedBox(width: responsive.sp(14)),
                GestureDetector(
                  onTap: _togglePlay,
                  child: Container(
                    width: responsive.sp(44),
                    height: responsive.sp(44),
                    decoration: const BoxDecoration(
                      color: AzkarTheme.emerald,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: responsive.iconSize(26),
                    ),
                  ),
                ),
                SizedBox(width: responsive.sp(14)),
                GestureDetector(
                  onTap: _seekForward,
                  child: Icon(
                    Icons.forward_10_rounded,
                    color: isDark ? Colors.white54 : Colors.black45,
                    size: responsive.iconSize(24),
                  ),
                ),
                SizedBox(width: responsive.sp(20)),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: responsive.sp(6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AzkarTheme.emerald,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                      if (_duration.inSeconds > 0)
                        Padding(
                          padding: EdgeInsets.only(top: responsive.sp(6)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(_position),
                                style: TextStyle(
                                  fontSize: responsive.fontSize(10),
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                _formatDuration(_duration),
                                style: TextStyle(
                                  fontSize: responsive.fontSize(10),
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: responsive.sp(14)),
                GestureDetector(
                  onTap: () =>
                      setState(() => _showTranslation = !_showTranslation),
                  child: Container(
                    padding: EdgeInsets.all(responsive.sp(6)),
                    decoration: BoxDecoration(
                      color: _showTranslation
                          ? AzkarTheme.emerald.withValues(alpha: 0.1)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.translate_rounded,
                      color: _showTranslation
                          ? AzkarTheme.emerald
                          : (isDark ? Colors.white54 : Colors.black54),
                      size: responsive.iconSize(22),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Standalone translation toggle for items without audio (e.g. personal duas)
  Widget _buildStandaloneTranslationToggle(bool isDark, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
      child: GestureDetector(
        onTap: () => setState(() => _showTranslation = !_showTranslation),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.sp(16),
            vertical: responsive.sp(10),
          ),
          decoration: BoxDecoration(
            color: _showTranslation
                ? AzkarTheme.emerald.withValues(alpha: 0.1)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.03)),
            borderRadius: BorderRadius.circular(responsive.radius(12)),
            border: Border.all(
              color: _showTranslation
                  ? AzkarTheme.emerald.withValues(alpha: 0.3)
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.08)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.translate_rounded,
                color: _showTranslation
                    ? AzkarTheme.emerald
                    : (isDark ? Colors.white54 : Colors.black54),
                size: responsive.iconSize(20),
              ),
              SizedBox(width: responsive.sp(8)),
              Text(
                _showTranslation
                    ? (context.locale.languageCode == 'ar' ? 'إخفاء الترجمة' : 'Hide Translation')
                    : (context.locale.languageCode == 'ar' ? 'عرض الترجمة' : 'Show Translation'),
                style: TextStyle(
                  fontSize: responsive.fontSize(13),
                  fontWeight: FontWeight.w600,
                  color: _showTranslation
                      ? AzkarTheme.emerald
                      : (isDark ? Colors.white54 : Colors.black54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTranslation(bool isDark, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(24),
        responsive.sp(16),
        responsive.sp(24),
        0,
      ),
      child: Text(
        widget.zikr.translatedText,
        textDirection: ui.TextDirection.ltr,
        style: TextStyle(
          fontSize: responsive.fontSize(15),
          color: isDark ? Colors.white70 : Colors.black87,
          height: 1.6,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes.toString();
    final sec = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$min:$sec';
  }
}
