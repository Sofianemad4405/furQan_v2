import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/rendering/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/rendering/qcf_ornaments.dart';
import 'package:furqan/core/quran/quran_data_service.dart';

/// Surah title band, as printed Mushafs set it: the calligraphic name inside
/// a thin double-ruled frame, with the ayah count and place of revelation in
/// small type at the two ends.
class SurahHeaderWidget extends StatelessWidget {
  final int surahNumber;
  final int themeIndex;

  /// Height of the band; one Mushaf line on a page.
  final double? height;

  const SurahHeaderWidget({
    super.key,
    required this.surahNumber,
    this.themeIndex = 0,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = MushafPageTheme.of(themeIndex);
    final h = height ?? 56;
    final noteStyle = TextStyle(
      fontFamily: FurqanType.arabicFamily,
      fontSize: h * 0.17,
      height: 1.2,
      color: theme.muted,
    );
    final place = getPlace(surahNumber) == 'Makkah' ? 'مكية' : 'مدنية';
    final ayahs = 'آياتها ${_arabicDigits(getVerseCount(surahNumber))}';

    return Semantics(
      header: true,
      label: 'سورة ${getSurahNameArabic(surahNumber)}',
      excludeSemantics: true,
      child: SizedBox(
        height: h,
        child: CustomPaint(
          painter: _FramePainter(color: theme.accent),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: h * 0.36),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                SizedBox(
                  width: h * 1.3,
                  child: Text(
                    ayahs,
                    textAlign: TextAlign.right,
                    textScaler: TextScaler.noScaling,
                    maxLines: 1,
                    style: noteStyle,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        surahNameGlyph(surahNumber),
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontFamily: kQcfOrnamentFamily,
                          fontSize: h * 0.5,
                          height: 1,
                          color: theme.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: h * 1.3,
                  child: Text(
                    place,
                    textAlign: TextAlign.left,
                    textScaler: TextScaler.noScaling,
                    maxLines: 1,
                    style: noteStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two hairline rectangles with pointed ends, like a cartouche.
class _FramePainter extends CustomPainter {
  final Color color;

  const _FramePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final outer = _cartouche(size, inset: h * 0.1, point: h * 0.3);
    final inner = _cartouche(size, inset: h * 0.18, point: h * 0.3);
    canvas
      ..drawPath(
        outer,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color,
      )
      ..drawPath(
        inner,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = color.withValues(alpha: 0.7),
      );
  }

  Path _cartouche(Size size, {required double inset, required double point}) {
    final top = inset;
    final bottom = size.height - inset;
    final mid = size.height / 2;
    final left = inset;
    final right = size.width - inset;
    return Path()
      ..moveTo(left, mid)
      ..lineTo(left + point, top)
      ..lineTo(right - point, top)
      ..lineTo(right, mid)
      ..lineTo(right - point, bottom)
      ..lineTo(left + point, bottom)
      ..close();
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}

String _arabicDigits(int n) => n
    .toString()
    .split('')
    .map((c) => String.fromCharCode(0x0660 + int.parse(c)))
    .join();
