import 'package:flutter/material.dart';

/// Converts a Latin integer into Eastern Arabic-Indic numeral characters.
String _toArabicNumerals(int n) {
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) {
    final d = int.tryParse(c);
    return d != null ? eastern[d] : c;
  }).join();
}

/// An inline verse marker that mimics the Madinah Mushaf end-of-ayah sign.
///
/// Uses the Unicode "End of Ayah" character ۝ (U+06DD) combined with
/// Arabic-Indic digits to form ﴿١٢٣﴾-style markers.
///
/// This is meant to be embedded as an [InlineSpan] inside a [RichText] /
/// [Text.rich] widget, not used on its own as a standalone widget.
class VerseFrameWidget extends StatelessWidget {
  final int verseNumber;
  final Color color;
  final double fontSize;

  const VerseFrameWidget({
    super.key,
    required this.verseNumber,
    required this.color,
    this.fontSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      getVerseMarker(verseNumber),
      style: TextStyle(
        fontSize: fontSize,
        color: color,
        fontFamily: 'Amiri',
        height: 1.0,
      ),
      textDirection: TextDirection.rtl,
    );
  }

  /// Returns the Unicode string for an end-of-ayah marker with the given
  /// verse number rendered in Arabic-Indic digits.
  ///
  /// Example: verse 42 → `" \u06DD٤٢ "` which renders as ۝٤٢
  static String getVerseMarker(int verseNumber) {
    return ' \u06DD${_toArabicNumerals(verseNumber)} ';
  }
}

/// Builds an [InlineSpan] for a verse end marker.
InlineSpan buildVerseMarkerSpan({
  required int verseNumber,
  required Color color,
  required double fontSize,
}) {
  return TextSpan(
    text: VerseFrameWidget.getVerseMarker(verseNumber),
    style: TextStyle(
      fontSize: fontSize * 0.9,
      color: color.withValues(alpha: 0.7),
      fontFamily: 'Amiri',
    ),
  );
}
