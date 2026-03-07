import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';

/// Converts a Latin integer into Eastern Arabic-Indic numeral characters.
String _toArabicNumerals(int n) {
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) {
    final d = int.tryParse(c);
    return d != null ? eastern[d] : c;
  }).join();
}

/// Decorative Surah header matching the Madinah Mushaf style.
///
/// Shows:
///   - Verse count on the right
///   - Surah Arabic name centred (large)
///   - Surah order number on the left
///   - Ornamental border frame with theme-aware colours
class SurahHeaderWidget extends StatelessWidget {
  final int surahNumber;

  /// Theme index (0–16) from [mushafBackgroundColors] etc.
  final int themeIndex;

  const SurahHeaderWidget({
    super.key,
    required this.surahNumber,
    this.themeIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final idx = clampThemeIndex(themeIndex);
    final surahName = getSurahNameArabic(surahNumber);
    final verseCount = getVerseCount(surahNumber);
    final primaryColor = mushafPrimaryColors[idx];
    final secondaryColor = mushafSecondaryColors[idx];

    return SizedBox(
      height: 50,
      width: MediaQuery.of(context).size.width,
      child: Stack(
        children: [
          // ── Decorative frame (drawn with BoxDecoration, since we don't
          //    have the reference image asset) ──
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.92,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: secondaryColor.withValues(alpha: 0.5),
                  width: 1.5,
                ),
                gradient: LinearGradient(
                  colors: [
                    secondaryColor.withValues(alpha: 0.08),
                    secondaryColor.withValues(alpha: 0.15),
                    secondaryColor.withValues(alpha: 0.08),
                  ],
                ),
              ),
            ),
          ),

          // ── Content row ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Verse count
                Text(
                  'اياتها\n${_toArabicNumerals(verseCount)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: primaryColor.withValues(alpha: 0.9),
                    fontSize: 10,
                    fontFamily: 'Amiri',
                    height: 1.3,
                  ),
                ),

                // Surah name (centred, large)
                Expanded(
                  child: Center(
                    child: Text(
                      'سورة $surahName',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: primaryColor.withValues(alpha: 0.9),
                        height: 1.3,
                      ),
                    ),
                  ),
                ),

                // Surah order number
                Text(
                  'ترتيبها\n${_toArabicNumerals(surahNumber)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: primaryColor.withValues(alpha: 0.9),
                    fontSize: 10,
                    fontFamily: 'Amiri',
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
