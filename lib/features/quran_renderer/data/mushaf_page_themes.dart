/// Colour themes for Mushaf pages.
///
/// A short, deliberate set modelled on printed Mushafs and reading lamps:
/// paper, white, sepia and two dark themes. Each theme names its colours by
/// role (ink, muted, rule, accent, highlight) so widgets do not pick raw
/// colours. Ink on background meets WCAG AA contrast in every theme.
library;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MushafPageTheme {
  final int index;
  final String nameAr;
  final String nameEn;
  final Color background;

  /// Quran text.
  final Color ink;

  /// Running head, page number and other secondary marks.
  final Color muted;

  /// Hairlines.
  final Color rule;

  /// Surah header frame.
  final Color accent;

  /// Selected or playing ayah.
  final Color highlight;
  final bool isDark;

  const MushafPageTheme._({
    required this.index,
    required this.nameAr,
    required this.nameEn,
    required this.background,
    required this.ink,
    required this.muted,
    required this.rule,
    required this.accent,
    required this.highlight,
    this.isDark = false,
  });

  static const List<MushafPageTheme> all = [
    MushafPageTheme._(
      index: 0,
      nameAr: 'ورقي',
      nameEn: 'Paper',
      background: Color(0xFFFBF7EE),
      ink: Color(0xFF1C1A16),
      muted: Color(0xFF857B6A),
      rule: Color(0xFFDCD2C0),
      accent: Color(0xFF8C6A3A),
      highlight: Color(0xFFE0AE3A),
    ),
    MushafPageTheme._(
      index: 1,
      nameAr: 'أبيض',
      nameEn: 'White',
      background: Color(0xFFFFFFFF),
      ink: Color(0xFF111111),
      muted: Color(0xFF767676),
      rule: Color(0xFFE3E3E3),
      accent: Color(0xFF5B5B5B),
      highlight: Color(0xFFF0C24B),
    ),
    MushafPageTheme._(
      index: 2,
      nameAr: 'بني',
      nameEn: 'Sepia',
      background: Color(0xFFF1E5D1),
      ink: Color(0xFF2A2017),
      muted: Color(0xFF7D6650),
      rule: Color(0xFFD4C1A2),
      accent: Color(0xFF7A5A33),
      highlight: Color(0xFFD39B32),
    ),
    MushafPageTheme._(
      index: 3,
      nameAr: 'ليلي',
      nameEn: 'Night',
      background: Color(0xFF171614),
      ink: Color(0xFFE6E0D4),
      muted: Color(0xFF928A7C),
      rule: Color(0xFF3A3631),
      accent: Color(0xFFB59868),
      highlight: Color(0xFFC79E45),
      isDark: true,
    ),
    MushafPageTheme._(
      index: 4,
      nameAr: 'أسود',
      nameEn: 'Black',
      background: Color(0xFF000000),
      ink: Color(0xFFD6D6D6),
      muted: Color(0xFF7E7E7E),
      rule: Color(0xFF2A2A2A),
      accent: Color(0xFF9C9C9C),
      highlight: Color(0xFFA9893C),
      isDark: true,
    ),
  ];

  static MushafPageTheme of(int index) => all[clampThemeIndex(index)];
}

// Lists kept for the screens that index colours by theme.
final List<Color> mushafBackgroundColors = [
  for (final t in MushafPageTheme.all) t.background,
];
final List<Color> mushafPrimaryColors = [
  for (final t in MushafPageTheme.all) t.ink,
];
final List<Color> mushafSecondaryColors = [
  for (final t in MushafPageTheme.all) t.accent,
];
final List<Color> mushafHighlightColors = [
  for (final t in MushafPageTheme.all) t.highlight,
];

final int mushafThemeCount = MushafPageTheme.all.length;

const int defaultMushafThemeIndex = 0;

int clampThemeIndex(int index) => index.clamp(0, mushafThemeCount - 1);

bool isMushafThemeDark(int index) => MushafPageTheme.of(index).isDark;

const String _themeKey = 'mushaf_theme';
const String _legacyThemeKey = 'mushaf_theme_index';

/// The saved theme. Users of the old 17-theme set keep their choice of a
/// light, sepia or dark page.
int readMushafTheme(SharedPreferences prefs) {
  final saved = prefs.getInt(_themeKey);
  if (saved != null) return clampThemeIndex(saved);
  return switch (prefs.getInt(_legacyThemeKey)) {
    3 || 4 || 9 || 11 || 16 => 1, // white and cool light pages
    2 || 13 => 2, // gold and peach
    5 || 6 || 7 || 8 => 3, // dark
    10 => 4, // near-black
    _ => defaultMushafThemeIndex,
  };
}

Future<void> writeMushafTheme(SharedPreferences prefs, int index) =>
    prefs.setInt(_themeKey, clampThemeIndex(index));
