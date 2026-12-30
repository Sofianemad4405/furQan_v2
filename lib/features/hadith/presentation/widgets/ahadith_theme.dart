import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

/// Theme constants for Ahadith feature styling
class AhadithTheme {
  // Colors
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color accent = Color(0xFF8B5CF6); // Purple
  static const Color emerald = FurqanColors.emeraldBright;
  static const Color cardDark = Color(0xFF1E1E2E);
  static const Color textSec = Color(0xFF9CA3AF);

  // Fonts
  static const TextStyle mainFont = TextStyle(
    fontFamily: 'Poppins',
    letterSpacing: 0.3,
  );

  static const TextStyle arabicFont = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 22,
    height: 1.8,
  );

  /// Get gradient for a book based on its ID
  static List<Color> getGradientForBook(int bookId) {
    switch (bookId) {
      case 1: // Bukhari
        return [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];
      case 2: // Muslim
        return [FurqanColors.emeraldBright, FurqanColors.emerald];
      case 3: // Tirmidhi
        return [const Color(0xFFF59E0B), const Color(0xFFD97706)];
      case 4: // Abu Dawud
        return [const Color(0xFF3B82F6), const Color(0xFF2563EB)];
      case 5: // Nasai
        return [const Color(0xFFEF4444), FurqanColors.danger];
      case 6: // Ibn Majah
        return [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)];
      case 7: // Malik
        return [const Color(0xFF14B8A6), const Color(0xFF0D9488)];
      case 8: // Ahmed
        return [const Color(0xFFEC4899), const Color(0xFFDB2777)];
      case 9: // Darimi
        return [const Color(0xFF6B7280), const Color(0xFF4B5563)];
      default:
        return [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];
    }
  }

  /// Get icon for a book
  static IconData getIconForBook(int bookId) {
    switch (bookId) {
      case 1: // Bukhari
        return FlutterIslamicIcons.quran;
      case 2: // Muslim
        return FlutterIslamicIcons.quran;
      case 3: // Tirmidhi
        return FlutterIslamicIcons.quran2;
      case 4: // Abu Dawud
        return FlutterIslamicIcons.quran;
      case 5: // Nasai
        return FlutterIslamicIcons.quran;
      case 6: // Ibn Majah
        return FlutterIslamicIcons.quran;
      case 7: // Malik
        return FlutterIslamicIcons.quran2;
      case 8: // Ahmed
        return FlutterIslamicIcons.quran;
      case 9: // Darimi
        return FlutterIslamicIcons.quran;
      default:
        return FlutterIslamicIcons.quran;
    }
  }

  /// Get gradient for index (fallback)
  static List<Color> getGradientForIndex(int index) {
    final gradients = [
      [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
      [FurqanColors.emeraldBright, FurqanColors.emerald],
      [const Color(0xFFF59E0B), const Color(0xFFD97706)],
      [const Color(0xFF3B82F6), const Color(0xFF2563EB)],
      [const Color(0xFFEF4444), FurqanColors.danger],
      [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)],
      [const Color(0xFF14B8A6), const Color(0xFF0D9488)],
      [const Color(0xFFEC4899), const Color(0xFFDB2777)],
      [const Color(0xFF6B7280), const Color(0xFF4B5563)],
    ];
    return gradients[index % gradients.length];
  }

  /// Get icon for index (fallback)
  static IconData getIconForIndex(int index) {
    final icons = [
      FlutterIslamicIcons.quran,
      FlutterIslamicIcons.quran,
      FlutterIslamicIcons.quran2,
      FlutterIslamicIcons.quran,
      FlutterIslamicIcons.quran,
      FlutterIslamicIcons.quran,
      FlutterIslamicIcons.quran2,
      FlutterIslamicIcons.quran,
      FlutterIslamicIcons.quran,
    ];
    return icons[index % icons.length];
  }
}
