import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/features/settings/domain/liked_ayah_display.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/features/reading/domain/repo/reading_cache_data_source.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class DownloadedAyahCard extends StatefulWidget {
  final LikedAyahDisplay ayah;
  final bool isDark;
  final AudioPlayer player;
  final VoidCallback? onDelete;

  const DownloadedAyahCard({
    super.key,
    required this.ayah,
    required this.isDark,
    required this.player,
    this.onDelete,
  });

  @override
  State<DownloadedAyahCard> createState() => _DownloadedAyahCardState();
}

class _DownloadedAyahCardState extends State<DownloadedAyahCard> {
  bool _isPlaying = false;
  double _progress = 0.0;
  final List<StreamSubscription> _subscriptions = [];

  @override
  void initState() {
    super.initState();
    _initPlayerListeners();
  }

  @override
  void dispose() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }

  void _initPlayerListeners() {
    _subscriptions.add(
      widget.player.positionStream.listen((position) {
        if (mounted) {
          final duration = widget.player.duration;
          // Only update progress if this card is the one playing
          final isThisCardPlaying = _checkIfThisCardIsPlaying();

          if (isThisCardPlaying &&
              duration != null &&
              duration.inMilliseconds > 0) {
            setState(() {
              _isPlaying = true;
              _progress = position.inMilliseconds / duration.inMilliseconds;
            });
          } else if (!isThisCardPlaying && _isPlaying) {
            setState(() {
              _isPlaying = false;
              _progress = 0.0;
            });
          }
        }
      }),
    );

    _subscriptions.add(
      widget.player.playerStateStream.listen((state) {
        if (mounted) {
          if (state.processingState == ProcessingState.completed ||
              state.processingState == ProcessingState.idle) {
            setState(() {
              _isPlaying = false;
              _progress = 0.0;
            });
          }
        }
      }),
    );
  }

  bool _checkIfThisCardIsPlaying() {
    final source = widget.player.audioSource;
    if (source is ProgressiveAudioSource) {
      final uri = source.uri.toString();
      // The path contains reciterId_surahIndex_vVerseNumber
      // Format: s{reciterId}_{surahIndex}_v{verseNumber}.mp3
      final cacheReciterId = widget.ayah.reciterId ?? 'default';
      final surahPadded = int.parse(
        widget.ayah.surahIndex,
      ).toString().padLeft(3, '0');
      return uri.contains(
        's${cacheReciterId}_${surahPadded}_v${widget.ayah.verseNumber}',
      );
    }
    return false;
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await widget.player.stop();
      setState(() {
        _isPlaying = false;
      });
    } else {
      try {
        // Stop all other audio sources first (fire-and-forget)
        GlobalAudioManager().stopAllExcept('settings_player');

        final cacheDataSource = context.read<ReadingCacheDataSource>();
        // Construct the cache key with reciterId if available
        final cacheReciterId = widget.ayah.reciterId ?? 'default';
        final cacheKey = '${cacheReciterId}_${widget.ayah.surahIndex}';
        final path = await cacheDataSource.getCachedVersePath(
          surahIndex: cacheKey,
          verseNumber: widget.ayah.verseNumber,
        );

        await widget.player.setFilePath(path);
        await widget.player.play();
        setState(() {
          _isPlaying = true;
        });
      } catch (e) {
        debugPrint('Error playing cached audio: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              gradient: widget.isDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF6366F1).withValues(alpha: 0.15),
                        FurqanColors.night.withValues(alpha: 0.6),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.9),
                        Colors.white.withValues(alpha: 0.6),
                      ],
                    ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: widget.isDark
                    ? Colors.white.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.05),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.isDark
                      ? const Color(0xFF6366F1).withValues(alpha: 0.15)
                      : Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
      child: Padding(
        padding: const EdgeInsets.all(FurqanSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: FurqanColors.emeraldBright.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(FurqanRadius.md),
                  ),
                  child: Text(
                    isArabic
                        ? "${widget.ayah.surahNameAr} • ${localizeNumber(widget.ayah.verseNumber, context)}"
                        : "${widget.ayah.surahName} • ${widget.ayah.verseNumber}",
                    style: TextStyle(
                      fontSize: FurqanType.caption,
                      fontWeight: FontWeight.bold,
                      color: FurqanColors.emeraldBright,
                      fontFamily: isArabic ? FurqanType.arabicFamily : 'Amiri',
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (widget.onDelete != null)
                      IconButton(
                        onPressed: widget.onDelete,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    const SizedBox(width: FurqanSpace.md),
                    GestureDetector(
                      onTap: _togglePlay,
                      child: Container(
                        padding: const EdgeInsets.all(FurqanSpace.sm),
                        decoration: BoxDecoration(
                          color: FurqanColors.emeraldBright,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: FurqanSpace.md),
            if (_isPlaying) ...[
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: widget.isDark
                    ? Colors.white10
                    : Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation<Color>(
                  FurqanColors.emeraldBright,
                ),
                minHeight: 2,
              ),
              const SizedBox(height: FurqanSpace.sm),
            ],
            Text(
              widget.ayah.text,
              textAlign: TextAlign.right,
              textDirection: ui.TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: FurqanType.stat,
                height: 1.8,
                color: widget.isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: FurqanSpace.sm),
            Text(
              widget.ayah.translation,
              style: TextStyle(
                fontSize: FurqanType.label,
                color: widget.isDark ? Colors.white60 : Colors.black54,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
      ),
      ),
      ),
    );
  }
}
