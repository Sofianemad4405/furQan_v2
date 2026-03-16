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
    final place = getPlace(surahNumber);
    final primaryColor = mushafPrimaryColors[idx];
    final secondaryColor = mushafSecondaryColors[idx];
    final bgColor = mushafBackgroundColors[idx];
    final isDark = isMushafThemeDark(idx);

    final revealLabel = place == 'Makkah' ? 'مكية' : 'مدنية';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            secondaryColor.withValues(alpha: isDark ? 0.24 : 0.15),
            bgColor.withValues(alpha: 0.96),
            secondaryColor.withValues(alpha: isDark ? 0.18 : 0.09),
          ],
        ),
        border: Border.all(
          color: secondaryColor.withValues(alpha: 0.75),
          width: 1.4,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(
            color: secondaryColor.withValues(alpha: 0.28),
            width: 0.9,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 64,
                    child: Column(
                      children: [
                        Text(
                          'آياتها',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: primaryColor.withValues(alpha: 0.75),
                            fontSize: 10,
                            fontFamily: 'Amiri',
                            height: 1.3,
                          ),
                        ),
                        Text(
                          _toArabicNumerals(verseCount),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 18,
                            fontFamily: 'UthmanicHafs1',
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: secondaryColor.withValues(
                              alpha: isDark ? 0.16 : 0.10,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: secondaryColor.withValues(alpha: 0.45),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'سُورَةُ $surahName',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'UthmanicHafs1',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: primaryColor,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '❖',
                              style: TextStyle(
                                color: secondaryColor.withValues(alpha: 0.7),
                                fontSize: 8,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              revealLabel,
                              style: TextStyle(
                                color: primaryColor.withValues(alpha: 0.7),
                                fontSize: 12,
                                fontFamily: 'Amiri',
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '❖',
                              style: TextStyle(
                                color: secondaryColor.withValues(alpha: 0.7),
                                fontSize: 8,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Column(
                      children: [
                        Text(
                          'ترتيبها',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: primaryColor.withValues(alpha: 0.75),
                            fontSize: 10,
                            fontFamily: 'Amiri',
                            height: 1.3,
                          ),
                        ),
                        Text(
                          _toArabicNumerals(surahNumber),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 18,
                            fontFamily: 'UthmanicHafs1',
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
