import 'package:flutter/material.dart';

/// Theme constants for Ahadith feature styling
class AhadithTheme {
  // Colors
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color accent = Color(0xFF8B5CF6); // Purple
  static const Color emerald = Color(0xFF10B981);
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
        return [const Color(0xFF10B981), const Color(0xFF059669)];
      case 3: // Tirmidhi
        return [const Color(0xFFF59E0B), const Color(0xFFD97706)];
      case 4: // Abu Dawud
        return [const Color(0xFF3B82F6), const Color(0xFF2563EB)];
      case 5: // Nasai
        return [const Color(0xFFEF4444), const Color(0xFFDC2626)];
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
        return Icons.auto_stories_rounded;
      case 2: // Muslim
        return Icons.menu_book_rounded;
      case 3: // Tirmidhi
        return Icons.library_books_rounded;
      case 4: // Abu Dawud
        return Icons.book_rounded;
      case 5: // Nasai
        return Icons.chrome_reader_mode_rounded;
      case 6: // Ibn Majah
        return Icons.import_contacts_rounded;
      case 7: // Malik
        return Icons.collections_bookmark_rounded;
      case 8: // Ahmed
        return Icons.bookmark_rounded;
      case 9: // Darimi
        return Icons.bookmark_border_rounded;
      default:
        return Icons.auto_stories_rounded;
    }
  }

  /// Get gradient for index (fallback)
  static List<Color> getGradientForIndex(int index) {
    final gradients = [
      [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
      [const Color(0xFF10B981), const Color(0xFF059669)],
      [const Color(0xFFF59E0B), const Color(0xFFD97706)],
      [const Color(0xFF3B82F6), const Color(0xFF2563EB)],
      [const Color(0xFFEF4444), const Color(0xFFDC2626)],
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
      Icons.auto_stories_rounded,
      Icons.menu_book_rounded,
      Icons.library_books_rounded,
      Icons.book_rounded,
      Icons.chrome_reader_mode_rounded,
      Icons.import_contacts_rounded,
      Icons.collections_bookmark_rounded,
      Icons.bookmark_rounded,
      Icons.bookmark_border_rounded,
    ];
    return icons[index % icons.length];
  }
}
