import 'package:flutter/material.dart';
import 'package:furqan/features/quran_renderer/data/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/data/qcf_font_loader.dart';

/// Centred Basmala line for Surahs that start with بسم الله.
///
/// Uses the **QCF2BSML** font when loaded, falling back to Amiri.
class BasmalaWidget extends StatefulWidget {
  /// Theme index (0–16).
  final int themeIndex;

  const BasmalaWidget({
    super.key,
    this.themeIndex = 0,
  });

  /// QCF2 Basmala glyph sequence.
  static const String basmalaQcf = 'ﱁﱂﱃﱄﱅ';

  /// Fallback plain-text Basmala.
  static const String basmalaText =
      'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

  @override
  State<BasmalaWidget> createState() => _BasmalaWidgetState();
}

class _BasmalaWidgetState extends State<BasmalaWidget> {
  String? _bsmlFamily;

  @override
  void initState() {
    super.initState();
    _loadFont();
  }

  Future<void> _loadFont() async {
    try {
      final family = await QcfFontLoader.instance.loadBasmalaFont();
      if (mounted) setState(() => _bsmlFamily = family);
    } catch (_) {
      // Silently fall back to Amiri.
    }
  }

  @override
  Widget build(BuildContext context) {
    final idx = clampThemeIndex(widget.themeIndex);
    final color = mushafPrimaryColors[idx].withValues(alpha: 0.9);
    final usesQcf = _bsmlFamily != null;
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: screenWidth,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.2,
          vertical: 8,
        ),
        child: Text(
          usesQcf ? BasmalaWidget.basmalaQcf : BasmalaWidget.basmalaText,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: usesQcf ? _bsmlFamily : 'Amiri',
            fontSize: usesQcf ? 28 : 20,
            color: color,
            fontWeight: usesQcf ? FontWeight.normal : FontWeight.w600,
            height: 1.6,
            letterSpacing: 0,
            wordSpacing: 0,
          ),
        ),
      ),
    );
  }
}
