import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/enums/ai_enums.dart';

class AiModeTheme {
  static const bgDark = Color(0xFF020617); // Slate 950
  static const bgCard = Color(0xFF0F172A); // Slate 900

  // Mode Colors
  static const hafizColor = Color(0xFF3B82F6); // Blue 500
  static const tajweedColor = Color(0xFF10B981); // Emerald 500
  static const tasmiaColor = Color(0xFFF59E0B); // Amber 500

  static Color getModeColor(LearningMode mode) {
    switch (mode) {
      case LearningMode.hafiz:
        return hafizColor;
      case LearningMode.tajweed:
        return tajweedColor;
      case LearningMode.tasmia:
        return tasmiaColor;
    }
  }

  static LinearGradient getModeGradient(LearningMode mode) {
    switch (mode) {
      case LearningMode.hafiz:
        return const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF172554)], // Blue 900 -> 950
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case LearningMode.tajweed:
        return const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF022C22)], // Emerald 900 -> 950
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case LearningMode.tasmia:
        return const LinearGradient(
          colors: [Color(0xFF78350F), Color(0xFF451A03)], // Amber 900 -> 950
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  // Typography helpers
  static TextStyle fontSerif(
    double size, {
    FontWeight weight = FontWeight.normal,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: 'Georgia', // Fallback for Amiri/Crimson Text
      fontSize: size,
      fontWeight: weight,
      color: color ?? Colors.white,
    );
  }

  static TextStyle fontSans(
    double size, {
    FontWeight weight = FontWeight.normal,
    Color? color,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? Colors.white,
    );
  }
}
