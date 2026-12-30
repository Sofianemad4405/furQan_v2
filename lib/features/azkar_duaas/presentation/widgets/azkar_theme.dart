import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

/// Theme constants for the Azkar & Duaas feature
class AzkarTheme {
  // Colors
  static const bgDark = FurqanColors.night; // Slate 900
  static const cardDark = FurqanColors.nightRaised;
  static const emerald = FurqanColors.emeraldBright;
  static const amber = Color(0xFFF59E0B);
  static const indigo = Color(0xFF6366F1);
  static const textSec = FurqanColors.mist; // Slate 400

  // Main font for UI text (IBMPlexSansArabic)
  static TextStyle get mainFont =>
      const TextStyle(fontFamily: 'IBMPlexSansArabic', fontSize: 16);

  // Arabic font style for Zikr text only (Amiri)
  static TextStyle get arabicFont =>
      const TextStyle(fontFamily: 'Amiri', fontSize: 24, height: 1.8);

  // Category data with icons, emojis, gradients, and keywords for matching
  static final List<_CategoryData> _categoryData = [
    _CategoryData(
      keywords: ['morning', 'صباح', 'الصباح'],
      icon: Icons.wb_sunny_rounded,
      emoji: '🌅',
      gradient: [Colors.orange.shade400, Colors.amber.shade700],
    ),
    _CategoryData(
      keywords: ['evening', 'مساء', 'المساء'],
      icon: FlutterIslamicIcons.crescentMoon,
      emoji: '🌙',
      gradient: [Colors.indigo.shade500, Colors.purple.shade700],
    ),
    _CategoryData(
      keywords: ['sleep', 'sleeping', 'نوم', 'النوم', 'before sleep'],
      icon: Icons.bedtime_rounded,
      emoji: '🛏️',
      gradient: [Colors.indigo.shade400, Colors.blue.shade700],
    ),
    _CategoryData(
      keywords: ['wake', 'waking', 'استيقاظ', 'الاستيقاظ'],
      icon: FlutterIslamicIcons.tasbih,
      emoji: '⏰',
      gradient: [Colors.teal.shade400, Colors.cyan.shade600],
    ),
    _CategoryData(
      keywords: ['prayer', 'salah', 'صلاة', 'الصلاة', 'sujood', 'ruku'],
      icon: FlutterIslamicIcons.prayer,
      emoji: '🕌',
      gradient: [Colors.green.shade400, Colors.teal.shade600],
    ),
    _CategoryData(
      keywords: ['restroom', 'toilet', 'bathroom', 'خلاء', 'الخلاء'],
      icon: Icons.bathroom_rounded,
      emoji: '🚿',
      gradient: [Colors.blue.shade400, Colors.cyan.shade600],
    ),
    _CategoryData(
      keywords: ['ablution', 'wudu', 'وضوء', 'الوضوء'],
      icon: FlutterIslamicIcons.wudhu,
      emoji: '💧',
      gradient: [Colors.lightBlue.shade400, Colors.blue.shade600],
    ),
    _CategoryData(
      keywords: ['home', 'house', 'entering', 'leaving', 'منزل', 'البيت'],
      icon: Icons.home_rounded,
      emoji: '🏠',
      gradient: [Colors.brown.shade400, Colors.orange.shade700],
    ),
    _CategoryData(
      keywords: ['mosque', 'masjid', 'مسجد', 'المسجد'],
      icon: FlutterIslamicIcons.mosque,
      emoji: '🕌',
      gradient: [Colors.green.shade500, Colors.teal.shade700],
    ),
    _CategoryData(
      keywords: ['athan', 'adhan', 'call', 'أذان', 'الأذان'],
      icon: Icons.campaign_rounded, // No specific icon for this yet
      emoji: '📢',
      gradient: [Colors.purple.shade400, Colors.indigo.shade600],
    ),
    _CategoryData(
      keywords: [
        'dress',
        'clothes',
        'getting dressed',
        'لباس',
        'اللباس',
        'ثوب',
      ],
      icon: Icons.checkroom_rounded,
      emoji: '👕',
      gradient: [Colors.purple.shade400, Colors.pink.shade600],
    ),
    _CategoryData(
      keywords: ['travel', 'journey', 'سفر', 'السفر'],
      icon: Icons.flight_rounded,
      emoji: '✈️',
      gradient: [Colors.blue.shade500, Colors.indigo.shade700],
    ),
    _CategoryData(
      keywords: ['food', 'eating', 'drink', 'أكل', 'طعام', 'شراب'],
      icon: Icons.restaurant_rounded,
      emoji: '🍽️',
      gradient: [Colors.orange.shade400, Colors.red.shade600],
    ),
    _CategoryData(
      keywords: ['fasting', 'fast', 'iftar', 'صيام', 'الصيام', 'إفطار'],
      icon: FlutterIslamicIcons.lantern,
      emoji: '🌙',
      gradient: [Colors.purple.shade500, Colors.deepPurple.shade700],
    ),
    _CategoryData(
      keywords: ['rain', 'thunder', 'wind', 'مطر', 'رعد', 'ريح'],
      icon: Icons.thunderstorm_rounded,
      emoji: '🌧️',
      gradient: [Colors.blueGrey.shade400, Colors.blue.shade700],
    ),
    _CategoryData(
      keywords: ['sick', 'illness', 'visiting', 'مريض', 'المريض'],
      icon: Icons.local_hospital_rounded,
      emoji: '🏥',
      gradient: [Colors.red.shade400, Colors.pink.shade600],
    ),
    _CategoryData(
      keywords: ['worry', 'grief', 'anxiety', 'anguish', 'هم', 'غم', 'حزن'],
      icon: FlutterIslamicIcons.tasbihHand,
      emoji: '💪',
      gradient: [Colors.teal.shade500, Colors.green.shade700],
    ),
    _CategoryData(
      keywords: ['anger', 'غضب', 'الغضب'],
      icon: Icons.spa_rounded,
      emoji: '😌',
      gradient: [Colors.amber.shade500, Colors.orange.shade700],
    ),
    _CategoryData(
      keywords: ['dead', 'death', 'funeral', 'grave', 'موت', 'جنازة', 'قبر'],
      icon: FlutterIslamicIcons.crescentMoon,
      emoji: '🤲',
      gradient: [Colors.grey.shade500, Colors.blueGrey.shade700],
    ),
    _CategoryData(
      keywords: ['marriage', 'wedding', 'groom', 'زواج', 'عروس'],
      icon: Icons.favorite_rounded,
      emoji: '💍',
      gradient: [Colors.pink.shade400, Colors.red.shade600],
    ),
    _CategoryData(
      keywords: ['children', 'child', 'newborn', 'أطفال', 'مولود'],
      icon: Icons.child_care_rounded,
      emoji: '👶',
      gradient: [Colors.pink.shade300, Colors.purple.shade500],
    ),
    _CategoryData(
      keywords: ['hajj', 'umrah', 'pilgrimage', 'حج', 'عمرة'],
      icon: FlutterIslamicIcons.kaaba,
      emoji: '🕋',
      gradient: [Colors.amber.shade600, Colors.brown.shade700],
    ),
    _CategoryData(
      keywords: ['qunut', 'witr', 'قنوت', 'وتر'],
      icon: FlutterIslamicIcons.tasbih2,
      emoji: '🌙',
      gradient: [Colors.deepPurple.shade400, Colors.indigo.shade700],
    ),
    _CategoryData(
      keywords: ['istikhara', 'استخارة'],
      icon: Icons.lightbulb_rounded,
      emoji: '💡',
      gradient: [Colors.amber.shade400, Colors.yellow.shade700],
    ),
    _CategoryData(
      keywords: ['forgiveness', 'repentance', 'توبة', 'استغفار'],
      icon: Icons.healing_rounded,
      emoji: '🤲',
      gradient: [Colors.green.shade400, Colors.teal.shade600],
    ),
    _CategoryData(
      keywords: ['protection', 'evil', 'شر', 'عين', 'حماية'],
      icon: Icons.shield_rounded,
      emoji: '🛡️',
      gradient: [Colors.red.shade400, Colors.orange.shade600],
    ),
    _CategoryData(
      keywords: ['sneeze', 'عطاس'],
      icon: Icons.face_rounded,
      emoji: '🤧',
      gradient: [Colors.teal.shade300, Colors.cyan.shade500],
    ),
    _CategoryData(
      keywords: ['salam', 'greeting', 'سلام', 'تحية'],
      icon: Icons.waving_hand_rounded,
      emoji: '👋',
      gradient: [Colors.green.shade400, Colors.lime.shade600],
    ),
  ];

  // Default fallback
  static final _CategoryData _defaultCategory = _CategoryData(
    keywords: [],
    icon: Icons.auto_stories_rounded,
    emoji: '📖',
    gradient: [Colors.teal.shade500, Colors.blue.shade700],
  );

  /// Get icon for a category by title
  static IconData getIconForCategory(String title) {
    final lowerTitle = title.toLowerCase();
    for (final data in _categoryData) {
      for (final keyword in data.keywords) {
        if (lowerTitle.contains(keyword.toLowerCase())) {
          return data.icon;
        }
      }
    }
    return _defaultCategory.icon;
  }

  /// Get emoji for a category by title
  static String getEmojiForCategory(String title) {
    final lowerTitle = title.toLowerCase();
    for (final data in _categoryData) {
      for (final keyword in data.keywords) {
        if (lowerTitle.contains(keyword.toLowerCase())) {
          return data.emoji;
        }
      }
    }
    return _defaultCategory.emoji;
  }

  /// Get gradient for a category by title
  static List<Color> getGradientForCategory(String title) {
    final lowerTitle = title.toLowerCase();
    for (final data in _categoryData) {
      for (final keyword in data.keywords) {
        if (lowerTitle.contains(keyword.toLowerCase())) {
          return data.gradient;
        }
      }
    }
    return _defaultCategory.gradient;
  }

  // Legacy methods for backward compatibility (by index)
  static List<Color> getGradientForIndex(int index) {
    if (index < _categoryData.length) {
      return _categoryData[index].gradient;
    }
    return _defaultCategory.gradient;
  }

  static IconData getIconForIndex(int index) {
    if (index < _categoryData.length) {
      return _categoryData[index].icon;
    }
    return _defaultCategory.icon;
  }

  static String getEmojiForIndex(int index) {
    if (index < _categoryData.length) {
      return _categoryData[index].emoji;
    }
    return _defaultCategory.emoji;
  }
}

class _CategoryData {
  final List<String> keywords;
  final IconData icon;
  final String emoji;
  final List<Color> gradient;

  _CategoryData({
    required this.keywords,
    required this.icon,
    required this.emoji,
    required this.gradient,
  });
}
