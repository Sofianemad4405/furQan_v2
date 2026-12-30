part of 'theme_system.dart';

ThemeData _lightTheme(String languageCode) {
    const ColorScheme lightColorScheme = ColorScheme(
      brightness: Brightness.light,
      // Primary (Emerald)
      primary: QuranAppTheme.emerald600,
      onPrimary: Colors.white,
      primaryContainer: QuranAppTheme.emerald100,
      onPrimaryContainer: QuranAppTheme.emerald900,
      // Secondary (Teal)
      secondary: QuranAppTheme.teal600,
      onSecondary: Colors.white,
      secondaryContainer: QuranAppTheme.teal100,
      onSecondaryContainer: QuranAppTheme.teal900,
      // Tertiary (Cyan)
      tertiary: QuranAppTheme.cyan600,
      onTertiary: Colors.white,
      tertiaryContainer: QuranAppTheme.cyan100,
      onTertiaryContainer: QuranAppTheme.cyan900,
      // Error
      error: Color(0xFFDC2626),
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      // Surface
      surface: Colors.white,
      onSurface: QuranAppTheme.gray900,
      surfaceContainerHighest: QuranAppTheme.gray50,
      onSurfaceVariant: QuranAppTheme.gray600,
      // Outline
      outline: QuranAppTheme.gray300,
      outlineVariant: QuranAppTheme.gray200,
      // Others
      shadow: Colors.black26,
      scrim: Colors.black54,
      //sheikh container
      inverseSurface: Color(0xFFDCEFEC),
      //currentSurahBorder
      onInverseSurface: Color(0xFF9EEAC7),
      inversePrimary: QuranAppTheme.emerald400,
      //modal bottom sheet
      surfaceTint: Color(0xff0F1726),
    );

    return ThemeData(
      fontFamilyFallback: const ['Ubuntu', 'IBM Plex Sans Arabic', 'Amiri'],
      useMaterial3: true,
      colorScheme: lightColorScheme,
      extensions: const [FurqanPalette.light],
      fontFamily: languageCode == 'ar'
          ? FurqanType.arabicFamily
          : FurqanType.latinFamily,

      // ========================================
      // SCAFFOLD THEME
      // ========================================
      scaffoldBackgroundColor:
          Colors.transparent, // Will use gradient container
      // ========================================
      // APP BAR THEME
      // ========================================
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: QuranAppTheme.gray900,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: QuranAppTheme.gray900, size: 24),
        actionsIconTheme: IconThemeData(color: QuranAppTheme.gray900, size: 24),
      ),

      // ========================================
      // CARD THEME (Glassmorphism)
      // ========================================
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.8),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        margin: const EdgeInsets.all(8),
      ),

      // ========================================
      // BUTTON THEMES
      // ========================================
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: QuranAppTheme.emerald600,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: QuranAppTheme.emerald600,
          side: const BorderSide(color: QuranAppTheme.emerald600, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: QuranAppTheme.emerald600,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: languageCode == 'ar'
                ? 'IBM Plex Sans Arabic'
                : 'Ubuntu',
          ),
        ),
      ),

      // ========================================
      // INPUT THEME
      // ========================================
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: QuranAppTheme.gray100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: QuranAppTheme.emerald600, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        hintStyle: const TextStyle(color: QuranAppTheme.gray500, fontSize: 16),
      ),

      // ========================================
      // BOTTOM NAVIGATION THEME
      // ========================================
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: QuranAppTheme.emerald600,
        unselectedItemColor: QuranAppTheme.gray500,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // ========================================
      // TEXT THEME
      // ========================================
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: QuranAppTheme.gray900,
          height: 1.2,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.3,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.3,
        ),
        headlineLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.4,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.4,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.4,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.5,
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.5,
        ),
        titleSmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.5,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: QuranAppTheme.gray900,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: QuranAppTheme.gray900,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: QuranAppTheme.gray600,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray900,
          height: 1.4,
        ),
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray600,
          height: 1.4,
        ),
      ),

      // ========================================
      // DIVIDER THEME
      // ========================================
      dividerTheme: const DividerThemeData(
        color: QuranAppTheme.gray200,
        thickness: 1,
        space: 1,
      ),

      // ========================================
      // CHIP THEME
      // ========================================
      chipTheme: ChipThemeData(
        backgroundColor: QuranAppTheme.emerald100,
        deleteIconColor: QuranAppTheme.emerald600,
        disabledColor: QuranAppTheme.gray200,
        selectedColor: QuranAppTheme.emerald600,
        secondarySelectedColor: QuranAppTheme.emerald500,
        shadowColor: Colors.transparent,
        elevation: 0,
        labelStyle: const TextStyle(
          color: QuranAppTheme.emerald900,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        brightness: Brightness.light,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
