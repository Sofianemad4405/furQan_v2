import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'dart:developer' as logger;

class SearchResultCard extends StatefulWidget {
  final SearchAyah ayah;
  final bool isDark;
  final VoidCallback onTap;
  final String? searchQuery;
  final bool isCompact;

  const SearchResultCard({
    super.key,
    required this.ayah,
    required this.isDark,
    required this.onTap,
    this.searchQuery,
    this.isCompact = false,
  });

  @override
  State<SearchResultCard> createState() => _SearchResultCardState();
}

class _SearchResultCardState extends State<SearchResultCard> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _showMore = false; // Toggle for showing more info

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    GlobalAudioManager().registerPlayer(
      _player,
      'search_${widget.ayah.number}',
    );
  }

  @override
  void dispose() {
    GlobalAudioManager().unregisterPlayer('search_${widget.ayah.number}');
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isLoading = true);
      try {
        // Stop all other audio sources first (single audio source rule)
        await GlobalAudioManager().stopAllExcept(
          'search_${widget.ayah.number}',
        );

        logger.log(
          '🎵 Fetching audio for surah ${widget.ayah.surah.number}, ayah ${widget.ayah.numberInSurah}',
        );

        // Use the repository to get audio (same as ayah_card)
        final repository = sl<ReadingRepository>();
        final surahIndex = widget.ayah.surah.number.toString().padLeft(3, '0');
        final verseAudio = await repository.getVerseAudio(
          surahIndex,
          widget.ayah.numberInSurah,
        );

        logger.log('✅ Audio path: ${verseAudio.path}');
        logger.log('🎵 Setting file path and playing...');

        await _player.setFilePath(verseAudio.path);
        _player.play();

        setState(() {
          _isPlaying = true;
          _isLoading = false;
        });

        // Listen for completion
        _player.playerStateStream.listen((state) {
          if (state.processingState == ProcessingState.completed) {
            if (mounted) {
              setState(() => _isPlaying = false);
            }
          }
        });
      } catch (e) {
        logger.log('❌ Audio error: $e');
        setState(() {
          _isLoading = false;
          _isPlaying = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unable to play audio. Try downloading the ayah first.'.tr(),
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  /// Builds a RichText widget with the search query highlighted
  Widget _buildHighlightedText(String text, TextStyle baseStyle) {
    final query = widget.searchQuery;
    if (query == null || query.isEmpty) {
      return Text(
        text,
        textAlign: TextAlign.right,
        textDirection: ui.TextDirection.rtl,
        style: baseStyle,
      );
    }

    final List<TextSpan> spans = [];
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    int start = 0;

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        // Add remaining text
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        }
        break;
      }

      // Add text before match
      if (index > start) {
        spans.add(
          TextSpan(text: text.substring(start, index), style: baseStyle),
        );
      }

      // Add highlighted match
      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: baseStyle.copyWith(
            backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.3),
            color: widget.isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      start = index + query.length;
    }

    return RichText(
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.rtl,
      text: TextSpan(children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final isCompact = widget.isCompact;

    // For compact/landscape mode, use a much simpler card
    if (isCompact) {
      return _buildCompactCard(isArabic);
    }

    // Full card for portrait mode
    return _buildFullCard(isArabic);
  }

  /// Compact card for landscape grid - minimal height, no overflow
  Widget _buildCompactCard(bool isArabic) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFF10B981).withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            // Surah number circle
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.ayah.surah.number.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Surah info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isArabic
                        ? widget.ayah.surah.name
                        : widget.ayah.surah.englishName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      color: widget.isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'search_ayah_number'.tr(
                      namedArgs: {
                        'number': widget.ayah.numberInSurah.toString(),
                      },
                    ),
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      color: widget.isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Play button
            GestureDetector(
              onTap: _togglePlayPause,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _isPlaying
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: _isLoading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 18,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Full card for portrait mode
  Widget _buildFullCard(bool isArabic) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFF10B981).withValues(alpha: 0.1),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with Surah info and play button
              Row(
                children: [
                  // Surah number circle
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        widget.ayah.surah.number.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Surah info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic
                              ? widget.ayah.surah.name
                              : widget.ayah.surah.englishName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            fontFamily: isArabic
                                ? 'IBM Plex Sans Arabic'
                                : null,
                            color: widget.isDark
                                ? Colors.white
                                : Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'search_ayah_number'.tr(
                            namedArgs: {
                              'number': widget.ayah.numberInSurah.toString(),
                            },
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: isArabic
                                ? 'IBM Plex Sans Arabic'
                                : null,
                            color: widget.isDark
                                ? Colors.white60
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Play button
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _isPlaying
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                (_isPlaying
                                        ? const Color(0xFFEF4444)
                                        : const Color(0xFF10B981))
                                    .withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: _isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 20,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Ayah text
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : const Color(0xFF10B981).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : const Color(0xFF10B981).withValues(alpha: 0.1),
                  ),
                ),
                child: _buildHighlightedText(
                  widget.ayah.text,
                  TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    height: 1.8,
                    color: widget.isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Metadata row
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _buildMetadataChip(
                    'search_juz'.tr(
                      namedArgs: {'juz': widget.ayah.juz.toString()},
                    ),
                    Icons.bookmark_outline,
                  ),
                  _buildMetadataChip(
                    'search_page'.tr(
                      namedArgs: {'page': widget.ayah.page.toString()},
                    ),
                    Icons.library_books_outlined,
                  ),
                  _buildMetadataChip(
                    widget.ayah.surah.revelationType == 'Meccan'
                        ? 'search_meccan'.tr()
                        : 'search_medinan'.tr(),
                    Icons.location_on_outlined,
                  ),
                ],
              ),

              // Show more section
              if (_showMore) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildMetadataChip(
                      'search_manzil'.tr(
                        namedArgs: {'manzil': widget.ayah.manzil.toString()},
                      ),
                      Icons.spa_outlined,
                    ),
                    _buildMetadataChip(
                      'search_ruku'.tr(
                        namedArgs: {'ruku': widget.ayah.ruku.toString()},
                      ),
                      Icons.format_list_numbered,
                    ),
                    _buildMetadataChip(
                      'search_hizb'.tr(
                        namedArgs: {'hizb': widget.ayah.hizbQuarter.toString()},
                      ),
                      Icons.segment,
                    ),
                    if (widget.ayah.sajda)
                      _buildMetadataChip(
                        'search_sajda'.tr(),
                        Icons.self_improvement,
                      ),
                  ],
                ),
              ],

              // Show more/less button
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () => setState(() => _showMore = !_showMore),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _showMore
                          ? 'search_show_less'.tr()
                          : 'search_show_more'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _showMore
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 16,
                      color: const Color(0xFF10B981),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetadataChip(String label, IconData icon) {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.white.withValues(alpha: 0.1)
            : const Color(0xFF10B981).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.2)
              : const Color(0xFF10B981).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: widget.isDark
                ? const Color(0xFF10B981)
                : const Color(0xFF059669),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: widget.isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
