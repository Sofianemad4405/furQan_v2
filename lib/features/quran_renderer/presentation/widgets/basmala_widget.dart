import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';

/// Centred Basmala line for Surahs that start with بسم الله.
class BasmalaWidget extends StatelessWidget {
  /// Theme index (0–16).
  final int themeIndex;

  const BasmalaWidget({
    super.key,
    this.themeIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final idx = clampThemeIndex(themeIndex);
    final color = mushafPrimaryColors[idx].withValues(alpha: 0.9);
    final screenWidth = MediaQuery.of(context).size.width;

    // Grab the first verse of Al-Fatihah as the basmalah text.
    final basmalaText = getVerse(1, 1);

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
            fontFamily: 'UthmanicHafs1',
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
