import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/rendering/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/rendering/qcf_ornaments.dart';

/// The basmala line that opens a surah, in the Mushaf's own calligraphy.
class BasmalaWidget extends StatelessWidget {
  final int themeIndex;

  /// Height of the line; one Mushaf line on a page.
  final double? height;

  const BasmalaWidget({super.key, this.themeIndex = 0, this.height});

  @override
  Widget build(BuildContext context) {
    final theme = MushafPageTheme.of(themeIndex);
    final h = height ?? 48;
    return Semantics(
      label: 'بسم الله الرحمن الرحيم',
      excludeSemantics: true,
      child: SizedBox(
        height: h,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              basmalaGlyphs,
              // The glyphs are left-to-right characters in visual order.
              textDirection: TextDirection.ltr,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: kQcfOrnamentFamily,
                // About 0.85 of the text size: the basmala then spans a bit
                // over half the line, as in the printed Mushaf.
                fontSize: h * 0.48,
                height: 1,
                color: theme.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
