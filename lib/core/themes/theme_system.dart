import '../design/furqan_tokens.dart';
import 'emerald_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

part 'light_theme.dart';
part 'dark_theme.dart';

/// Complete Flutter Theme System for Islamic Quran App
/// Based on emerald/teal/cyan Islamic color palette with glassmorphism effects
/// This file contains all theme data and color definitions needed for the app

class QuranAppTheme {
  QuranAppTheme._();

  // ========================================
  // COLOR CONSTANTS - ISLAMIC PALETTE
  // ========================================

  // Emerald Colors (Primary Islamic Green)
  static const Color emerald50 = EmeraldColors.emerald50;
  static const Color emerald100 = EmeraldColors.emerald100;
  static const Color emerald200 = EmeraldColors.emerald200;
  static const Color emerald300 = EmeraldColors.emerald300;
  static const Color emerald400 = EmeraldColors.emerald400;
  static const Color emerald500 = EmeraldColors.emerald500;
  static const Color emerald600 = EmeraldColors.emerald600;
  static const Color emerald700 = EmeraldColors.emerald700;
  static const Color emerald800 = EmeraldColors.emerald800;
  static const Color emerald900 = EmeraldColors.emerald900;
  static const Color emerald950 = Color(0xFF022C22);
  static const Color green = Color(0xff00B578);
  static const Color containerBorderDark = Color(0xff0A0A0A);
  static const Color containerBorderLight = Color(0xffDCDCDC);
  static const Color readingModeContainerLight = Color(0xff009362);
  static const Color listeningModeContainerLight = Color(0xffA133F1);
  static const Color tafsirContainerBorderLight = Color(0xff9EEAC7);
  static const Color tafsirContainerBorderDark = Color(0xff005C42);
  static const Color tafsirSecondContainerBorderDark = Color(0xff0F1726);

  ///Azkar containers gredient
  static const List<Color> morningAzkar = [
    Color(0xFFF77900),
    Color(0xFFF7AC00),
  ];
  static const List<Color> nightAzkar = [Color(0xFF6D61F6), Color(0xFFB677FA)];
  static const List<Color> afterPrayerAzkar = [
    Color.fromARGB(255, 130, 198, 13),
    Color.fromARGB(255, 164, 166, 75),
  ];

  static const List<Color> theRest = [Color(0xFF00CE92), Color(0xFF00B9A1)];

  ///home icons containers colors (light Theme)

  static const List<Color> homeIconsContainersColorsLight = [
    Color(0xffC8F0DC),
    Color(0xffD2E1F4),
    Color(0xffF9E7F9),
  ];

  ///home icons containers colors (dark Theme)
  static const List<Color> homeIconsContainersColorsDark = [
    Color(0xff133236),
    Color(0xff1B2B4E),
    Color(0xff143236),
  ];

  // Teal Colors (Secondary Islamic Green)
  static const Color teal50 = Color(0xFFF0FDFA);
  static const Color teal100 = Color(0xFFCCFBF1);
  static const Color teal200 = Color(0xFF99F6E4);
  static const Color teal300 = Color(0xFF5EEAD4);
  static const Color teal400 = Color(0xFF2DD4BF);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal600 = Color(0xFF0D9488);
  static const Color teal700 = Color(0xFF0F766E);
  static const Color teal800 = Color(0xFF115E59);
  static const Color teal900 = Color(0xFF134E4A);
  static const Color teal950 = Color(0xFF042F2E);

  // Cyan Colors (Accent Blue)
  static const Color cyan50 = Color(0xFFECFEFF);
  static const Color cyan100 = Color(0xFFCFFAFE);
  static const Color cyan200 = Color(0xFFA5F3FC);
  static const Color cyan300 = Color(0xFF67E8F9);
  static const Color cyan400 = Color(0xFF22D3EE);
  static const Color cyan500 = Color(0xFF06B6D4);
  static const Color cyan600 = Color(0xFF0891B2);
  static const Color cyan700 = Color(0xFF0E7490);
  static const Color cyan800 = Color(0xFF155E75);
  static const Color cyan900 = Color(0xFF164E63);
  static const Color cyan950 = Color(0xFF083344);

  // Gray Colors (Neutral)
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray450 = Color(0xFFC2C4C7);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);
  static const Color gray950 = Color(0xFF030712);

  // ========================================
  // LIGHT THEME
  // ========================================

  static ThemeData lightTheme(String languageCode) => _lightTheme(languageCode);

  // ========================================
  // DARK THEME
  // ========================================

  static ThemeData darkTheme(String languageCode) => _darkTheme(languageCode);

  // ========================================
  // GRADIENT DEFINITIONS
  // ========================================

  /// Light mode scaffold gradient (emerald-50 → teal-50 → cyan-50)
  static const LinearGradient lightScaffoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFECFDF5), // emerald-50
      Color(0xFFCCFBF1), // teal-50
      Color(0xFFECFEFF), // cyan-50
    ],
  );

  /// Dark mode scaffold gradient (emerald-950 → teal-950 → cyan-950)
  static const LinearGradient darkScaffoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF022C22), // emerald-950
      Color(0xFF042F2E), // teal-950
      Color(0xFF083344),
    ],

    // dark:from-emerald-950 dark:via-teal-950 dark:to-cyan-950
  );

  /// Primary emerald gradient for buttons and accents
  static const LinearGradient emeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emerald500, emerald600],
  );

  /// Secondary teal gradient
  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [teal500, teal600],
  );

  /// Multi-color Islamic gradient
  static const LinearGradient islamicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emerald500, teal500, cyan500],
  );

  // ========================================
  // STAT CARD COLORS (Hasanat, Surahs, Minutes)
  // ========================================

  // ========================================
  // GLASSMORPHISM UTILITIES
  // ========================================

  /// Light mode glass container decoration
  static BoxDecoration lightGlassDecoration({
    double borderRadius = 16.0,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ?? Colors.white.withValues(alpha: 0.2),
        width: 0.3,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  /// Dark mode glass container decoration
  static BoxDecoration darkGlassDecoration({
    double borderRadius = 20.0,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ?? Colors.white.withValues(alpha: 0.2),
        width: 0.8,
      ),
      // boxShadow: [
      //   BoxShadow(
      //     color: Colors.black.withValues(alpha: 0.1),
      //     blurRadius: 10,
      //     // offset: const Offset(0, 2),
      //   ),
      // ],
    );
  }

  /// Adaptive glass decoration that changes with theme
  static BoxDecoration adaptiveGlassDecoration(
    BuildContext context, {
    double borderRadius = 16.0,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? darkGlassDecoration(
            borderRadius: borderRadius,
            backgroundColor: backgroundColor,
            borderColor: borderColor,
          )
        : lightGlassDecoration(
            borderRadius: borderRadius,
            backgroundColor: backgroundColor,
            borderColor: borderColor,
          );
  }

  // ========================================
  // ARABIC TEXT STYLES
  // ========================================

  static const TextStyle arabicTextStyle = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 24,
    height: 1.8,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle arabicLargeTextStyle = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 28,
    height: 1.8,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle arabicSmallTextStyle = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 20,
    height: 1.6,
    fontWeight: FontWeight.w400,
  );
}

/// Extension methods for easy theme access
extension QuranThemeExtension on BuildContext {
  /// Check if current theme is dark
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Get scaffold gradient based on current theme
  LinearGradient get scaffoldGradient => isDarkMode
      ? QuranAppTheme.darkScaffoldGradient
      : QuranAppTheme.lightScaffoldGradient;

  /// Get adaptive glass decoration
  BoxDecoration glassDecoration({double borderRadius = 16.0}) =>
      QuranAppTheme.adaptiveGlassDecoration(this, borderRadius: borderRadius);

  /// Get stat card colors
  // Map<String, Color> getStatCardColors(String cardType) {
  //   final colors = isDarkMode
  //       ? QuranAppTheme.darkStatCardColors
  //       : QuranAppTheme.lightStatCardColors;
  //   return colors[cardType] ?? colors['hasanat']!;
  // }
}
