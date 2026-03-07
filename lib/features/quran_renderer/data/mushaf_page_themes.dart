/// Mushaf page colour themes — ported from the reference implementation.
///
/// Each theme index maps to a [background, text, accent, highlight] colour
/// tuple.  The user can pick a theme from a bottom-sheet or settings screen.
library;

import 'package:flutter/material.dart';

/// Background colours for each theme index (0–16).
const List<Color> mushafBackgroundColors = [
  Color.fromARGB(255, 255, 248, 240), // 0  Warm paper
  Color(0xFFFEFAE0),                  // 1  Cream
  Color(0xFFFFFCE7),                  // 2  Light gold
  Colors.white,                       // 3  White
  Colors.white,                       // 4  White (blue text)
  Color(0xFF22303C),                  // 5  Dark blue
  Color(0xFF213440),                  // 6  Teal dark
  Color(0xFF6D6D6D),                  // 7  Grey
  Color(0xFF4E4C4F),                  // 8  Charcoal
  Color(0xFFF3F6F4),                  // 9  Subtle green
  Color.fromARGB(255, 38, 38, 38),    // 10 Near-black
  Color(0xFFE7F7FE),                  // 11 Light cyan
  Color(0xFFF4FDD3),                  // 12 Lime-cream
  Color(0xFFFEEED4),                  // 13 Peach
  Color(0xFFD2F4CF),                  // 14 Mint
  Color(0xFFFEFADF),                  // 15 Buttermilk
  Color(0xFFEAF0FE),                  // 16 Lavender
];

/// Primary text colours for Quran glyphs.
const List<Color> mushafPrimaryColors = [
  Colors.black,                       // 0
  Color(0xFF283618),                  // 1
  Color.fromARGB(255, 141, 74, 29),   // 2  (accent brown)
  Colors.black,                       // 3
  Color(0xFF4C76BA),                  // 4
  Colors.white,                       // 5
  Color(0xFFBFAE99),                  // 6
  Color.fromARGB(255, 255, 255, 255), // 7
  Color.fromARGB(255, 255, 211, 167), // 8
  Color.fromARGB(255, 0, 0, 0),       // 9
  Colors.white,                       // 10
  Colors.black,                       // 11
  Colors.black,                       // 12
  Colors.black,                       // 13
  Colors.black,                       // 14
  Colors.black,                       // 15
  Colors.black,                       // 16
];

/// Secondary / accent colours (header frame, icons, etc.).
const List<Color> mushafSecondaryColors = [
  Color(0xFF946735),                  // 0
  Color(0xFF606C38),                  // 1
  Color.fromARGB(255, 189, 139, 2),   // 2
  Color.fromARGB(255, 43, 43, 43),    // 3
  Color.fromARGB(255, 0, 95, 184),    // 4
  Color.fromARGB(255, 23, 147, 255),  // 5
  Color.fromARGB(255, 102, 95, 0),    // 6
  Color.fromARGB(255, 255, 204, 129), // 7
  Color.fromARGB(255, 255, 180, 82),  // 8
  Color.fromARGB(255, 22, 21, 20),    // 9
  Color.fromARGB(255, 216, 216, 216), // 10
  Color.fromARGB(255, 18, 28, 32),    // 11
  Color.fromARGB(255, 28, 29, 23),    // 12
  Color.fromARGB(255, 58, 45, 23),    // 13
  Color.fromARGB(255, 31, 46, 29),    // 14
  Color.fromARGB(255, 36, 34, 22),    // 15
  Color.fromARGB(255, 24, 29, 43),    // 16
];

/// Highlight / selection colours.
const List<Color> mushafHighlightColors = [
  Color.fromARGB(172, 255, 201, 54),  // 0
  Color.fromARGB(96, 188, 107, 37),   // 1
  Color.fromARGB(255, 255, 244, 157), // 2
  Color.fromARGB(255, 89, 216, 255),  // 3
  Color.fromARGB(255, 89, 216, 255),  // 4
  Color.fromARGB(255, 120, 192, 255), // 5
  Color.fromARGB(255, 255, 244, 157), // 6
  Color.fromARGB(255, 255, 244, 157), // 7
  Color.fromARGB(255, 255, 244, 157), // 8
  Color.fromARGB(255, 120, 192, 255), // 9
  Color.fromARGB(255, 120, 192, 255), // 10
  Color.fromARGB(255, 120, 192, 255), // 11
  Color.fromARGB(255, 120, 192, 255), // 12
  Color.fromARGB(255, 255, 244, 157), // 13
  Color.fromARGB(255, 120, 192, 255), // 14
  Color.fromARGB(255, 120, 192, 255), // 15
  Color.fromARGB(255, 120, 192, 255), // 16
];

/// Number of available themes.
const int mushafThemeCount = 17;

/// Default theme index.
const int defaultMushafThemeIndex = 0;

/// Clamp a theme index to valid range.
int clampThemeIndex(int index) => index.clamp(0, mushafThemeCount - 1);

/// Whether a theme index represents a dark background.
bool isMushafThemeDark(int index) {
  return const {5, 6, 7, 8, 10}.contains(index);
}
