import 'package:flutter/material.dart';

/// Centred, styled Basmala line for Surahs that start with بسم الله.
///
/// Al-Fatihah (1) includes Basmala as verse 1, and At-Tawbah (9) has no
/// Basmala. All other surahs display this widget before verse 1.
class BasmalaWidget extends StatelessWidget {
  final bool isDark;
  final double fontSize;

  const BasmalaWidget({
    super.key,
    this.isDark = false,
    this.fontSize = 24,
  });

  static const String basmalaText =
      'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final color = isDark ? const Color(0xFF10B981) : const Color(0xFF065F46);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        basmalaText,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: fontSize,
          color: color,
          fontWeight: FontWeight.w600,
          height: 1.6,
        ),
      ),
    );
  }
}
