import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';

/// Widget that parses and renders Tajweed text with Dar al-Ma'rifa color-coded rules.
///
/// Tajweed text from `qpc-hafs-tajweed.db` uses tags: `<rule class=rule_name>text</rule>`.
class TajweedText extends StatelessWidget {
  final String text;
  final double fontSize;
  final TextAlign textAlign;
  final TextDirection textDirection;

  const TajweedText({
    super.key,
    required this.text,
    this.fontSize = 24.0,
    this.textAlign = TextAlign.right,
    this.textDirection = TextDirection.rtl,
  });

  /// Dar al-Ma'rifa color mapping covering all 18 rules in `qpc-hafs-tajweed.db`.
  static const Map<String, Color> tajweedColors = {
    // Maddah (Prolongation) - Dar al-Ma'rifa crimson/red spectrum
    'madda_necessary': Color(0xFF991B1B),
    'madda_obligatory': Color(0xFFB91C1C),
    'madda_obligatory_mottasel': Color(0xFFB91C1C),
    'madda_obligatory_monfasel': FurqanColors.danger,
    'madda_permissible': Color(0xFFEA580C),
    'madda_normal': Color(0xFFD97706),
    // Ghunnah & Idgham with Ghunnah - emerald green
    'ghunnah': Color(0xFF16A34A),
    'idgham_ghunnah': Color(0xFF16A34A),
    'idghaam_w_ghunnah': Color(0xFF16A34A),
    'idgham_shafawi': Color(0xFF15803D),
    'idgham_mutajanisayn': Color(0xFF0D9488),
    'idgham_mutaqaribayn': Color(0xFF0D9488),
    'idgham_wo_ghunnah': FurqanColors.inkSubtle,
    'idghaam_wo_ghunnah': FurqanColors.inkSubtle,
    // Ikhfa & Iqlab - warm amber / magenta
    'ikhafa': Color(0xFFD97706),
    'ikhfa': Color(0xFFD97706),
    'ikhafa_shafawi': Color(0xFFD97706),
    'ikhfa_shafawi': Color(0xFFD97706),
    'iqlab': Color(0xFFDB2777),
    // Qalqalah (Echo/bounce) - Dar al-Ma'rifa royal blue
    'qalaqah': Color(0xFF2563EB),
    'qalqalah': Color(0xFF2563EB),
    // Silent / Hamzat Wasl / Laam Shamsiyah - muted grey
    'ham_wasl': FurqanColors.mist,
    'laam_shamsiyah': FurqanColors.mist,
    'slnt': FurqanColors.mist,
  };

  /// Parses `<rule class=...>...</rule>` into styled [TextSpan] segments.
  static List<TextSpan> parseSpans(
    String input, {
    required Color defaultColor,
  }) {
    final List<TextSpan> spans = [];
    final RegExp rulePattern = RegExp(r'<rule class=([^>]+)>([^<]*)</rule>');

    int lastIndex = 0;

    for (final match in rulePattern.allMatches(input)) {
      if (match.start > lastIndex) {
        spans.add(
          TextSpan(
            text: input.substring(lastIndex, match.start),
            style: TextStyle(color: defaultColor),
          ),
        );
      }

      final ruleName = (match.group(1) ?? '').trim();
      final ruleText = match.group(2) ?? '';
      final color = tajweedColors[ruleName] ?? defaultColor;

      spans.add(
        TextSpan(
          text: ruleText,
          style: TextStyle(color: color),
        ),
      );

      lastIndex = match.end;
    }

    if (lastIndex < input.length) {
      spans.add(
        TextSpan(
          text: input.substring(lastIndex),
          style: TextStyle(color: defaultColor),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark ? Colors.white : FurqanColors.night;
    final spans = parseSpans(text, defaultColor: defaultColor);

    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      textDirection: textDirection,
      style: TextStyle(
        fontSize: fontSize,
        fontFamily: 'AmiriQuran',
        height: 1.9,
        letterSpacing: 0.4,
      ),
    );
  }
}
