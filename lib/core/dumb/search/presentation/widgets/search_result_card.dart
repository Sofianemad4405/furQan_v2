import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/search/data/models/search_response.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:just_audio/just_audio.dart';

class SearchResultCard extends StatefulWidget {
  final SearchAyah ayah;
  final bool isDark;
  final VoidCallback onTap;

  const SearchResultCard({
    super.key,
    required this.ayah,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<SearchResultCard> createState() => _SearchResultCardState();
}

class _SearchResultCardState extends State<SearchResultCard> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _player.stop();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isLoading = true);
      try {
        // Construct audio URL based on surah and ayah number
        final surahNum = widget.ayah.surah.number.toString().padLeft(3, '0');
        final ayahNum = widget.ayah.numberInSurah.toString().padLeft(3, '0');
        final audioUrl =
            'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$surahNum$ayahNum.mp3';

        await _player.setUrl(audioUrl);
        await _player.play();
        setState(() {
          _isPlaying = true;
          _isLoading = false;
        });

        _player.playerStateStream.listen((state) {
          if (state.processingState == ProcessingState.completed) {
            setState(() => _isPlaying = false);
          }
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
          _isPlaying = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('errors_general'.tr()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.isDark
                ? [
                    const Color(0xFF1E293B).withValues(alpha: 0.6),
                    const Color(0xFF0F172A).withValues(alpha: 0.8),
                  ]
                : [Colors.white, const Color(0xFFF8FAFC)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isDark
                ? const Color(0xFF10B981).withValues(alpha: 0.1)
                : const Color(0xFF10B981).withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with surah info and play button
              Row(
                children: [
                  // Surah badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      isArabic
                          ? widget.ayah.surah.name
                          : widget.ayah.surah.englishName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'IBM Plex Sans Arabic',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Ayah number
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      localizeNumber(widget.ayah.numberInSurah, context),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: widget.isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Play button
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF10B981),
                                ),
                              ),
                            )
                          : Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                              color: const Color(0xFF10B981),
                              size: 20,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Ayah text (Arabic)
              Text(
                widget.ayah.text,
                textAlign: TextAlign.right,
                textDirection: ui.TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  height: 2.0,
                  color: widget.isDark ? Colors.white : Colors.black87,
                ),
              ),

              const SizedBox(height: 12),

              // Metadata row
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _buildMetadataChip(
                    Icons.menu_book,
                    'quran_juz'.tr(),
                    localizeNumber(widget.ayah.juz, context),
                  ),
                  _buildMetadataChip(
                    Icons.article,
                    'quran_page'.tr(),
                    localizeNumber(widget.ayah.page, context),
                  ),
                  _buildMetadataChip(
                    Icons.info_outline,
                    'reading_type'.tr(),
                    widget.ayah.surah.revelationType == 'Meccan'
                        ? (isArabic ? 'مكية' : 'Meccan')
                        : (isArabic ? 'مدنية' : 'Medinan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetadataChip(IconData icon, String label, String value) {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: widget.isDark ? Colors.white60 : Colors.black54,
          ),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 11,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: widget.isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: widget.isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
