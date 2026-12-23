import 'package:flutter/material.dart';

import '../themes/emerald_colors.dart';

/// Shared app colors. The printed Mushaf uses its own five paper themes.
abstract final class FurqanColors {
  // Brand.
  static const emerald = EmeraldColors.emerald600;
  static const emeraldBright = EmeraldColors.emerald500;
  static const emeraldInk = EmeraldColors.emerald700;
  static const emeraldDeep = EmeraldColors.emerald900;
  static const gold = Color(0xFFD4AF37);
  static const goldInk = Color(0xFF8A6A1F);

  // App surfaces.
  static const night = Color(0xFF0F172A);
  static const nightRaised = Color(0xFF1E293B);

  // Neutrals (slate), used for text and hairlines.
  static const ink = Color(0xFF0F172A);
  static const inkMuted = Color(0xFF475569);
  static const inkSubtle = Color(0xFF64748B);
  static const mist = Color(0xFF94A3B8);
  static const hairline = Color(0xFFE2E8F0);

  // Status.
  static const danger = Color(0xFFDC2626);
}

/// 4pt spacing scale. Use these for padding, gaps and margins.
abstract final class FurqanSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii. Nested shapes step down one level from their container.
abstract final class FurqanRadius {
  /// Icon chips, badges, progress tracks.
  static const double sm = 8;

  /// Buttons, inputs, list tiles, small tiles.
  static const double md = 12;

  /// Cards and dialogs.
  static const double lg = 16;

  /// Bottom sheets and the navigation bar.
  static const double xl = 24;

  static const double pill = 999;

  static const card = BorderRadius.all(Radius.circular(lg));
  static const tile = BorderRadius.all(Radius.circular(md));
  static const chip = BorderRadius.all(Radius.circular(sm));
}

/// Elevation. Cards are separated by a hairline border plus at most one quiet
/// shadow. Colored glows are not part of the system.
abstract final class FurqanElevation {
  static const List<BoxShadow> none = [];

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0A0F172A), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> overlay = [
    BoxShadow(color: Color(0x1F0F172A), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

/// Type sizes outside the Material text theme. Nothing on screen goes below
/// [minimum]; Arabic script loses its dots and marks under it.
abstract final class FurqanType {
  static const arabicFamily = 'IBM Plex Sans Arabic';
  static const latinFamily = 'Ubuntu';
  static const double minimum = 11;
  static const double caption = 12;
  static const double label = 13;
  static const double body = 15;
  static const double stat = 20;
}

/// Material touch target for icon controls.
abstract final class FurqanTouch {
  static const double minTarget = kMinInteractiveDimension;
}

/// Light and dark semantic colors, registered on [ThemeData.extensions].
@immutable
class FurqanPalette extends ThemeExtension<FurqanPalette> {
  const FurqanPalette({
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textMuted,
    required this.accent,
    required this.accentText,
    required this.accentSoft,
    required this.gold,
    required this.goldText,
    required this.navSurface,
    required this.cardShadow,
  });

  /// Card and sheet background.
  final Color surface;

  /// Inset areas inside a card (tracks, wells, secondary chips).
  final Color surfaceMuted;

  /// Hairline card border.
  final Color border;

  final Color textPrimary;
  final Color textMuted;

  /// Icons, progress fills and selected indicators.
  final Color accent;

  /// Accent color that is safe for small text on [surface].
  final Color accentText;

  /// Tinted background behind accent icons.
  final Color accentSoft;

  /// Decorative gold: ornaments, borders, streak flames.
  final Color gold;

  /// Gold that is safe for small text on [surface].
  final Color goldText;

  /// Translucent navigation bar background.
  final Color navSurface;

  /// Card shadow. Dark mode relies on the border alone.
  final List<BoxShadow> cardShadow;

  static const light = FurqanPalette(
    surface: Colors.white,
    surfaceMuted: Color(0xFFF1F5F9),
    border: FurqanColors.hairline,
    textPrimary: FurqanColors.ink,
    textMuted: FurqanColors.inkMuted,
    accent: FurqanColors.emerald,
    accentText: FurqanColors.emeraldInk,
    accentSoft: Color(0xFFD1FAE5),
    gold: FurqanColors.gold,
    goldText: FurqanColors.goldInk,
    navSurface: Color(0xE6FFFFFF),
    cardShadow: FurqanElevation.card,
  );

  static const dark = FurqanPalette(
    surface: FurqanColors.nightRaised,
    surfaceMuted: Color(0xFF273449),
    border: Color(0x1FFFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textMuted: FurqanColors.mist,
    accent: FurqanColors.emeraldBright,
    accentText: Color(0xFF34D399),
    accentSoft: Color(0x2910B981),
    gold: FurqanColors.gold,
    goldText: FurqanColors.gold,
    navSurface: Color(0xCC0F172A),
    cardShadow: FurqanElevation.none,
  );

  /// Card decoration: surface, hairline border and [cardShadow].
  BoxDecoration card({BorderRadius radius = FurqanRadius.card}) {
    return BoxDecoration(
      color: surface,
      borderRadius: radius,
      border: Border.all(color: border),
      boxShadow: cardShadow,
    );
  }

  @override
  FurqanPalette copyWith({
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textMuted,
    Color? accent,
    Color? accentText,
    Color? accentSoft,
    Color? gold,
    Color? goldText,
    Color? navSurface,
    List<BoxShadow>? cardShadow,
  }) {
    return FurqanPalette(
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentText: accentText ?? this.accentText,
      accentSoft: accentSoft ?? this.accentSoft,
      gold: gold ?? this.gold,
      goldText: goldText ?? this.goldText,
      navSurface: navSurface ?? this.navSurface,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  FurqanPalette lerp(FurqanPalette? other, double t) {
    if (other == null) return this;
    return FurqanPalette(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldText: Color.lerp(goldText, other.goldText, t)!,
      navSurface: Color.lerp(navSurface, other.navSurface, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t)!,
    );
  }
}

extension FurqanThemeContext on BuildContext {
  /// The current [FurqanPalette]. Falls back by brightness when a theme was
  /// built without the extension (tests, isolated widgets).
  FurqanPalette get furqan {
    final theme = Theme.of(this);
    return theme.extension<FurqanPalette>() ??
        (theme.brightness == Brightness.dark
            ? FurqanPalette.dark
            : FurqanPalette.light);
  }
}
