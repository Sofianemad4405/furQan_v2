import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/mushaf_page_themes.dart';

/// Centred Basmala line for Surahs that start with بسم الله.
///
/// Always uses the Amiri font for reliable rendering on all devices.
class BasmalaWidget extends StatelessWidget {
  /// Theme index (0–16).
  final int themeIndex;

  const BasmalaWidget({
    super.key,
    this.themeIndex = 0,
  });

  /// Plain-text Basmala.
  static const String basmalaText =
      'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final idx = clampThemeIndex(themeIndex);
    final color = mushafPrimaryColors[idx].withValues(alpha: 0.9);
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: screenWidth,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.2,
          vertical: 8,
        ),
        child: Text(
          basmalaText,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 20,
            color: color,
            fontWeight: FontWeight.w600,
            height: 1.6,
            letterSpacing: 0,
            wordSpacing: 0,
          ),
        ),
      ),
    );
  }
}
