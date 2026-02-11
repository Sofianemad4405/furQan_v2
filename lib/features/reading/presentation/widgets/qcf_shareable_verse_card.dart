import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:qcf_quran/qcf_quran.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';

/// Shareable card widget for selected QCF verses
/// Uses actual QCF Mushaf rendering style with QCF fonts and markers
class QcfShareableVerseCard extends StatelessWidget {
  final List<VerseInfo> verses;
  final int pageNumber;

  const QcfShareableVerseCard({
    super.key,
    required this.verses,
    required this.pageNumber,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    // Group verses by surah
    final Map<int, List<VerseInfo>> groupedVerses = {};
    for (final verse in verses) {
      groupedVerses.putIfAbsent(verse.surahNumber, () => []).add(verse);
    }

    // Get QCF font name for this page (format: QCF_P001, QCF_P002, etc.)
    final qcfFontFamily = 'QCF_P${pageNumber.toString().padLeft(3, '0')}';

    return Container(
      width: 800,
      decoration: BoxDecoration(
        color: const Color(0xFFFEF8E2), // Same QCF background color
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF0F172A).withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // QCF-style Surah Header Frame
          if (groupedVerses.isNotEmpty) ...[
            _buildQcfSurahHeader(
              groupedVerses.keys.first,
              isArabic,
            ),
            const SizedBox(height: 32),
          ],

          // Verses content with QCF rendering
          ...groupedVerses.entries.map((entry) {
            final surahNumber = entry.key;
            final surahVerses = entry.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Bismillah with QCF styling (if starting from verse 1 and not Al-Fatiha or At-Tawbah)
                if (surahVerses.first.ayahNumber == 1 &&
                    surahNumber != 1 &&
                    surahNumber != 9)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Text(
                      'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
                      style: const TextStyle(
                        fontSize: 26,
                        fontFamily: 'Amiri', // Bismillah uses Amiri
                        color: Color(0xFF0F172A),
                        height: 2.0,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      textDirection: ui.TextDirection.rtl,
                    ),
                  ),
                
                // Verses with QCF font
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: RichText(
                    textAlign: TextAlign.justify,
                    textDirection: ui.TextDirection.rtl,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 24, // QCF typical size
                        fontFamily: qcfFontFamily, // Use QCF page font
                        color: const Color(0xFF0F172A),
                        height: 1.8,
                      ),
                      children: _buildQcfVerses(surahVerses, qcfFontFamily),
                    ),
                  ),
                ),
              ],
            );
          }),

          const SizedBox(height: 32),

          // Simple footer with app name only
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF059669),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'FurQan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'IBM Plex Sans Arabic',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build QCF-style surah header frame
  Widget _buildQcfSurahHeader(int surahNumber, bool isArabic) {
    String surahNameArabic;
    
    try {
      surahNameArabic = getSurahNameArabic(surahNumber);
    } catch (_) {
      surahNameArabic = 'سورة';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F172A).withValues(alpha: 0.05),
            const Color(0xFF0F172A).withValues(alpha: 0.02),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF0F172A).withValues(alpha: 0.15),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Decorative top border
          Container(
            height: 2,
            width: 200,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF64748B),
                  Color(0xFF0F172A),
                ],
              ),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 12),
          
          // Surah name in Arabic
          Text(
            surahNameArabic,
            style: const TextStyle(
              fontSize: 28,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
            textDirection: ui.TextDirection.rtl,
          ),
          
          const SizedBox(height: 8),
          
          // Page number
          Text(
            '${isArabic ? 'صفحة' : 'Page'} $pageNumber',
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFF0F172A).withValues(alpha: 0.6),
              fontFamily: 'IBM Plex Sans Arabic',
              fontWeight: FontWeight.w500,
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Decorative bottom border
          Container(
            height: 2,
            width: 200,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF64748B),
                  Color(0xFF0F172A),
                ],
              ),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }

  /// Build verses using QCF font with proper ayah markers
  List<InlineSpan> _buildQcfVerses(List<VerseInfo> verses, String qcfFont) {
    final List<InlineSpan> spans = [];

    for (int i = 0; i < verses.length; i++) {
      final verse = verses[i];

      // Get verse text from QCF (already includes QCF formatting)
      String verseText;
      try {
        verseText = getVerse(verse.surahNumber, verse.ayahNumber);
      } catch (_) {
        verseText = verse.verseText;
      }

      // Add verse text with QCF font
      spans.add(
        TextSpan(
          text: verseText,
          style: TextStyle(
            fontSize: 24,
            fontFamily: qcfFont,
            color: const Color(0xFF0F172A),
            height: 1.8,
          ),
        ),
      );

      // Add QCF-style ayah marker
      // Using Unicode ornament with Arabic numerals
      final ayahMarker = _getQcfAyahMarker(verse.ayahNumber);
      spans.add(
        TextSpan(
          text: ' $ayahMarker ',
          style: const TextStyle(
            fontSize: 20,
            fontFamily: 'Amiri', // Ayah markers use Amiri for compatibility
            color: Color(0xFF0F172A),
            height: 1.8,
          ),
        ),
      );

      // Add space between verses
      if (i < verses.length - 1) {
        spans.add(
          const TextSpan(
            text: ' ',
            style: TextStyle(fontSize: 24),
          ),
        );
      }
    }

    return spans;
  }

  /// Get QCF-style ayah marker with number
  String _getQcfAyahMarker(int ayahNumber) {
    // Convert to Eastern Arabic numerals
    final arabicNumber = _toArabicNumber(ayahNumber);
    // Use QCF-style marker: ۝ (ornament) with number inside
    return '۝$arabicNumber۝';
  }

  /// Convert number to Eastern Arabic numerals
  String _toArabicNumber(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    String result = number.toString();
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }
}
