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
  final int themeIndex;
  final double? height;
  final String quranFontFamily;

  const SurahHeaderWidget({
    super.key,
    required this.surahNumber,
    this.themeIndex = 0,
    this.height,
    this.quranFontFamily = 'IBM Plex Sans Arabic',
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
    final resolvedHeight = height ?? 56;

    return SizedBox(
      height: resolvedHeight,
      child: CustomPaint(
        painter: _SurahHeaderPainter(
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
          bgColor: bgColor,
          isDark: isDark,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              SizedBox(
                width: resolvedHeight * 0.54,
                child: Text(
                  'آياتها\n${_toArabicNumerals(verseCount)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans Arabic',
                    fontSize: resolvedHeight * 0.14,
                    color: primaryColor,
                    height: 1.15,
                  ),
                ),
              ),
              // surah details
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: resolvedHeight * 0.08,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: resolvedHeight * 0.18,
                        vertical: resolvedHeight * 0.03,
                      ),
                      decoration: BoxDecoration(
                        color: secondaryColor.withValues(
                          alpha: isDark ? 0.16 : 0.10,
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: secondaryColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'سُورَةُ $surahName',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: quranFontFamily,
                            fontSize: resolvedHeight * 0.33,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: resolvedHeight * 0.02),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '❖',
                          style: TextStyle(
                            color: secondaryColor.withValues(alpha: 0.7),
                            fontSize: resolvedHeight * 0.09,
                          ),
                        ),
                        SizedBox(width: resolvedHeight * 0.06),
                        Text(
                          revealLabel,
                          style: TextStyle(
                            color: primaryColor.withValues(alpha: 0.7),
                            fontSize: resolvedHeight * 0.25,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                        SizedBox(width: resolvedHeight * 0.06),
                        Text(
                          '❖',
                          style: TextStyle(
                            color: secondaryColor.withValues(alpha: 0.7),
                            fontSize: resolvedHeight * 0.09,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: resolvedHeight * 0.54,
                child: Text(
                  'ترتيبها\n${_toArabicNumerals(surahNumber)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans Arabic',
                    fontSize: resolvedHeight * 0.14,
                    color: primaryColor,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahHeaderPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;
  final Color bgColor;
  final bool isDark;

  const _SurahHeaderPainter({
    required this.primaryColor,
    required this.secondaryColor,
    required this.bgColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = h * 0.18;

    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(r),
    );
    canvas.drawRRect(
      outerRect,
      Paint()
        ..color = secondaryColor.withValues(alpha: isDark ? 0.35 : 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    const inset = 3.5;
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, w - inset * 2, h - inset * 2),
      Radius.circular(r * 0.7),
    );
    canvas.drawRRect(
      innerRect,
      Paint()
        ..color = secondaryColor.withValues(alpha: isDark ? 0.22 : 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final fillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset + 0.5,
        inset + 0.5,
        w - inset * 2 - 1,
        h - inset * 2 - 1,
      ),
      Radius.circular(r * 0.6),
    );
    canvas.drawRRect(
      fillRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            secondaryColor.withValues(alpha: isDark ? 0.06 : 0.08),
            secondaryColor.withValues(alpha: isDark ? 0.12 : 0.16),
            secondaryColor.withValues(alpha: isDark ? 0.06 : 0.08),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    _drawMedallion(
      canvas,
      Offset(r + 4, h / 2),
      h * 0.22,
      secondaryColor,
      isDark,
    );
    _drawMedallion(
      canvas,
      Offset(w - r - 4, h / 2),
      h * 0.22,
      secondaryColor,
      isDark,
    );

    final accent = Paint()
      ..color = secondaryColor.withValues(alpha: isDark ? 0.15 : 0.2)
      ..strokeWidth = 0.5;
    canvas.drawLine(
      Offset(r * 2, h * 0.15),
      Offset(w - r * 2, h * 0.15),
      accent,
    );
    canvas.drawLine(
      Offset(r * 2, h * 0.85),
      Offset(w - r * 2, h * 0.85),
      accent,
    );
  }

  void _drawMedallion(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    bool dark,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius * 0.65, center.dy)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius * 0.65, center.dy)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: dark ? 0.12 : 0.18)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: dark ? 0.3 : 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.drawCircle(
      center,
      radius * 0.3,
      Paint()
        ..color = color.withValues(alpha: dark ? 0.2 : 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );
  }

  @override
  bool shouldRepaint(_SurahHeaderPainter oldDelegate) =>
      primaryColor != oldDelegate.primaryColor ||
      secondaryColor != oldDelegate.secondaryColor ||
      bgColor != oldDelegate.bgColor ||
      isDark != oldDelegate.isDark;
}
