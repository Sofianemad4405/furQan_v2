part of 'theme_system.dart';

ThemeData _darkTheme(String languageCode) {
    const ColorScheme darkColorScheme = ColorScheme(
      brightness: Brightness.dark,
      // Primary (Emerald)
      primary: QuranAppTheme.emerald500,
      onPrimary: QuranAppTheme.emerald950,
      primaryContainer: QuranAppTheme.emerald900,
      onPrimaryContainer: QuranAppTheme.emerald200,
      // Secondary (Teal)
      secondary: QuranAppTheme.teal500,
      onSecondary: QuranAppTheme.teal950,
      secondaryContainer: QuranAppTheme.teal900,
      onSecondaryContainer: QuranAppTheme.teal200,
      // Tertiary (Cyan)
      tertiary: QuranAppTheme.cyan500,
      onTertiary: QuranAppTheme.cyan950,
      tertiaryContainer: QuranAppTheme.cyan900,
      onTertiaryContainer: QuranAppTheme.cyan200,
      // Error
      error: Color(0xFFF87171),
      onError: Color(0xFF7F1D1D),
      errorContainer: Color(0xFF7F1D1D),
      onErrorContainer: Color(0xFFFEE2E2),
      // Surface
      surface: Colors.black,
      onSurface: QuranAppTheme.gray50,
      surfaceContainerHighest: QuranAppTheme.gray800,
      onSurfaceVariant: QuranAppTheme.gray400,
      // Outline
      outline: QuranAppTheme.gray600,
      outlineVariant: QuranAppTheme.gray700,
      // Others
      shadow: Colors.black54,
      scrim: Colors.black87,
      inverseSurface: Color(0xFF00231D),
      onInverseSurface: Color(0xff005C42),
      inversePrimary: QuranAppTheme.emerald600,
      surfaceTint: QuranAppTheme.emerald500,
    );

    return ThemeData(
      fontFamilyFallback: const ['Ubuntu', 'IBM Plex Sans Arabic'],
      useMaterial3: true,
      colorScheme: darkColorScheme,
      extensions: const [FurqanPalette.dark],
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
        foregroundColor: QuranAppTheme.gray50,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: IconThemeData(color: QuranAppTheme.gray50, size: 24),
        actionsIconTheme: IconThemeData(color: QuranAppTheme.gray50, size: 24),
      ),

      // ========================================
      // CARD THEME (Glassmorphism)
      // ========================================
      cardTheme: CardThemeData(
        // ignore: deprecated_member_use
        color: Colors.black.withValues(alpha: 0.2),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          // ignore: deprecated_member_use
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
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
          backgroundColor: QuranAppTheme.emerald500,
          foregroundColor: QuranAppTheme.emerald950,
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
          foregroundColor: QuranAppTheme.emerald500,
          side: const BorderSide(color: QuranAppTheme.emerald500, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: QuranAppTheme.emerald500,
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
        fillColor: QuranAppTheme.gray800,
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
          borderSide: const BorderSide(color: QuranAppTheme.emerald500, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF87171), width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        hintStyle: const TextStyle(color: QuranAppTheme.gray400, fontSize: 16),
      ),

      // ========================================
      // BOTTOM NAVIGATION THEME
      // ========================================
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: QuranAppTheme.emerald500,
        unselectedItemColor: QuranAppTheme.gray400,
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
          // fontFamily: 'IBM Plex Sans Arabic',
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: QuranAppTheme.gray50,
          height: 1.2,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.3,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.3,
        ),
        headlineLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.4,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.4,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.4,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.5,
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.5,
        ),
        titleSmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.5,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: QuranAppTheme.gray50,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: QuranAppTheme.gray50,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: QuranAppTheme.gray400,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray50,
          height: 1.4,
        ),
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: QuranAppTheme.gray400,
          height: 1.4,
        ),
      ),

      // ========================================
      // DIVIDER THEME
      // ========================================
      dividerTheme: const DividerThemeData(
        color: QuranAppTheme.gray700,
        thickness: 1,
        space: 1,
      ),

      // ========================================
      // CHIP THEME
      // ========================================
      chipTheme: ChipThemeData(
        backgroundColor: QuranAppTheme.emerald900,
        deleteIconColor: QuranAppTheme.emerald500,
        disabledColor: QuranAppTheme.gray700,
        selectedColor: QuranAppTheme.emerald500,
        secondarySelectedColor: QuranAppTheme.emerald600,
        shadowColor: Colors.transparent,
        elevation: 0,
        labelStyle: const TextStyle(
          color: QuranAppTheme.emerald200,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: QuranAppTheme.emerald950,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        brightness: Brightness.dark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
