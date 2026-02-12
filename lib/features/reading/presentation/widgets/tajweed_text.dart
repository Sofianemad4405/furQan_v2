import 'package:flutter/material.dart';

/// Widget that parses and renders Tajweed text with color-coded rules
/// 
/// Tajweed text contains XML-like tags: <rule class=rule_name>text</rule>
/// 
/// Examples:
/// - <rule class=ham_wasl>ٱ</rule> - Hamza Wasl
/// - <rule class=laam_shamsiyah>ل</rule> - Laam Shamsiyah
/// - <rule class=madda_normal>ـٰ</rule> - Normal Madda
/// - <rule class=qalaqah>ب</rule> - Qalaqah
/// - <rule class=ghunnah>ن</rule> - Ghunnah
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

  /// Color mapping for Tajweed rules
  static const Map<String, Color> tajweedColors = {
    // Ghunnah (Nasal sound)
    'ghunnah': Color(0xFF00A86B), // Green
    
    // Qalqalah (Echo/bounce)
    'qalqalah': Color(0xFF8A2BE2), // Purple
    
    // Madda (Prolongation)
    'madda_normal': Color(0xFF2196F3), // Blue
    'madda_permissible': Color(0xFF64B5F6), // Light Blue
    'madda_necessary': Color(0xFF1565C0), // Dark Blue
    'madda_obligatory': Color(0xFF0D47A1), // Darker Blue
    
    // Hamza Wasl (Connecting Hamza)
    'ham_wasl': Color(0xFF9E9E9E), // Grey
    
    // Laam Shamsiyah (Sun letter Laam)
    'laam_shamsiyah': Color(0xFF9E9E9E), // Grey
    
    // Idghaam (Merging)
    'idghaam_wo_ghunnah': Color(0xFF00A86B), // Green
    'idghaam_w_ghunnah': Color(0xFF00A86B), // Green
    'idghaam_mutajanisayn': Color(0xFF00A86B), // Green
    'idghaam_mutaqaribayn': Color(0xFF00A86B), // Green
    
    // Ikhfa (Hiding)
    'ikhfa': Color(0xFFFF9800), // Orange
    'ikhfa_shafawi': Color(0xFFFF9800), // Orange
    
    // Iqlab (Conversion)
    'iqlab': Color(0xFFE91E63), // Pink
    
    // Slnt (Silent)
    'slnt': Color(0xFFBDBDBD), // Light Grey
    
    // Default color for unrecognized rules
    'default': Color(0xFF000000), // Black
  };

  @override
  Widget build(BuildContext context) {
    final spans = _parseTajweedText(text);
    
    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      textDirection: textDirection,
      style: TextStyle(
        fontSize: fontSize,
        fontFamily: 'AmiriQuran', // Use Amiri Quran font for Arabic text
        height: 1.8,
        letterSpacing: 0.5,
      ),
    );
  }

  /// Parse Tajweed text and create TextSpan widgets with appropriate colors
  List<TextSpan> _parseTajweedText(String input) {
    final List<TextSpan> spans = [];
    final RegExp rulePattern = RegExp(r'<rule class=([^>]+)>([^<]*)</rule>');
    
    int lastIndex = 0;
    
    for (final match in rulePattern.allMatches(input)) {
      // Add text before the match (normal text)
      if (match.start > lastIndex) {
        final normalText = input.substring(lastIndex, match.start);
        spans.add(
          TextSpan(
            text: normalText,
            style: const TextStyle(color: Color(0xFF0F172A)), // Default dark color
          ),
        );
      }
      
      // Add the matched rule text with color
      final ruleName = match.group(1) ?? 'default';
      final ruleText = match.group(2) ?? '';
      final color = tajweedColors[ruleName] ?? tajweedColors['default']!;
      
      spans.add(
        TextSpan(
          text: ruleText,
          style: TextStyle(color: color),
        ),
      );
      
      lastIndex = match.end;
    }
    
    // Add remaining text after last match
    if (lastIndex < input.length) {
      final remainingText = input.substring(lastIndex);
      spans.add(
        TextSpan(
          text: remainingText,
          style: const TextStyle(color: Color(0xFF0F172A)),
        ),
      );
    }
    
    return spans;
  }
}
