import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive.dart';

/// Responsive typography system for consistent text styling
/// 
/// Usage:
/// ```dart
/// final textStyles = AppTextStyles(context);
/// 
/// Text('Title', style: textStyles.headlineLarge);
/// Text('Body', style: textStyles.bodyMedium);
/// ```
class AppTextStyles {
  final BuildContext context;
  late final Responsive _responsive;
  late final bool _isDark;
  
  // Font families
  static const String primaryFont = 'IBM Plex Sans Arabic';
  static const String arabicFont = 'amiri';
  static const String monoFont = 'monospace';
  
  // Base font sizes (design tokens)
  static const double _displayLarge = 57.0;
  static const double _displayMedium = 45.0;
  static const double _displaySmall = 36.0;
  static const double _headlineLarge = 32.0;
  static const double _headlineMedium = 28.0;
  static const double _headlineSmall = 24.0;
  static const double _titleLarge = 22.0;
  static const double _titleMedium = 18.0;
  static const double _titleSmall = 16.0;
  static const double _labelLarge = 14.0;
  static const double _labelMedium = 12.0;
  static const double _labelSmall = 11.0;
  static const double _bodyLarge = 16.0;
  static const double _bodyMedium = 14.0;
  static const double _bodySmall = 12.0;
  static const double _captionSize = 10.0;
  
  AppTextStyles(this.context) {
    _responsive = Responsive(context);
    _isDark = Theme.of(context).brightness == Brightness.dark;
  }
  
  // Helper to create responsive font size
  double _fontSize(double size) => _responsive.fontSize(size);
  
  // Color getters for convenience
  Color get _primaryTextColor => _isDark ? Colors.white : Colors.black87;
  Color get _secondaryTextColor => _isDark ? Colors.white70 : Colors.black54;
  Color get _tertiaryTextColor => _isDark ? Colors.white54 : Colors.black38;
  Color get _accentColor => _isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
  
  // Display styles - for large, prominent text
  TextStyle get displayLarge => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_displayLarge),
    fontWeight: FontWeight.bold,
    color: _primaryTextColor,
    height: 1.12,
    letterSpacing: -0.25,
  );
  
  TextStyle get displayMedium => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_displayMedium),
    fontWeight: FontWeight.bold,
    color: _primaryTextColor,
    height: 1.16,
  );
  
  TextStyle get displaySmall => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_displaySmall),
    fontWeight: FontWeight.w600,
    color: _primaryTextColor,
    height: 1.22,
  );
  
  // Headline styles - for section headers
  TextStyle get headlineLarge => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_headlineLarge),
    fontWeight: FontWeight.bold,
    color: _primaryTextColor,
    height: 1.25,
  );
  
  TextStyle get headlineMedium => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_headlineMedium),
    fontWeight: FontWeight.w600,
    color: _primaryTextColor,
    height: 1.29,
  );
  
  TextStyle get headlineSmall => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_headlineSmall),
    fontWeight: FontWeight.w600,
    color: _primaryTextColor,
    height: 1.33,
  );
  
  // Title styles - for card titles, dialog titles
  TextStyle get titleLarge => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_titleLarge),
    fontWeight: FontWeight.w600,
    color: _primaryTextColor,
    height: 1.27,
  );
  
  TextStyle get titleMedium => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_titleMedium),
    fontWeight: FontWeight.w600,
    color: _primaryTextColor,
    height: 1.33,
    letterSpacing: 0.15,
  );
  
  TextStyle get titleSmall => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_titleSmall),
    fontWeight: FontWeight.w500,
    color: _primaryTextColor,
    height: 1.43,
    letterSpacing: 0.1,
  );
  
  // Label styles - for buttons, tabs, chips
  TextStyle get labelLarge => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_labelLarge),
    fontWeight: FontWeight.w600,
    color: _primaryTextColor,
    height: 1.43,
    letterSpacing: 0.1,
  );
  
  TextStyle get labelMedium => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_labelMedium),
    fontWeight: FontWeight.w500,
    color: _secondaryTextColor,
    height: 1.33,
    letterSpacing: 0.5,
  );
  
  TextStyle get labelSmall => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_labelSmall),
    fontWeight: FontWeight.w500,
    color: _tertiaryTextColor,
    height: 1.45,
    letterSpacing: 0.5,
  );
  
  // Body styles - for paragraphs, content
  TextStyle get bodyLarge => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_bodyLarge),
    fontWeight: FontWeight.normal,
    color: _primaryTextColor,
    height: 1.5,
    letterSpacing: 0.15,
  );
  
  TextStyle get bodyMedium => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_bodyMedium),
    fontWeight: FontWeight.normal,
    color: _primaryTextColor,
    height: 1.43,
    letterSpacing: 0.25,
  );
  
  TextStyle get bodySmall => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_bodySmall),
    fontWeight: FontWeight.normal,
    color: _secondaryTextColor,
    height: 1.33,
    letterSpacing: 0.4,
  );
  
  // Caption style
  TextStyle get caption => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_captionSize),
    fontWeight: FontWeight.normal,
    color: _tertiaryTextColor,
    height: 1.4,
    letterSpacing: 0.4,
  );
  
  // Accent text styles
  TextStyle get accentTitle => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_titleMedium),
    fontWeight: FontWeight.w600,
    color: _accentColor,
    height: 1.33,
  );
  
  TextStyle get accentBody => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_bodyMedium),
    fontWeight: FontWeight.normal,
    color: _accentColor,
    height: 1.43,
  );
  
  // Arabic Quran text style
  TextStyle quranText({double sizeFactor = 1.0}) => TextStyle(
    fontFamily: arabicFont,
    fontSize: _fontSize(24 * sizeFactor),
    fontWeight: FontWeight.normal,
    color: _primaryTextColor,
    height: 2.0,
    wordSpacing: 4,
  );
  
  // Monospace style for numbers, times
  TextStyle get mono => TextStyle(
    fontFamily: monoFont,
    fontSize: _fontSize(_bodyMedium),
    fontWeight: FontWeight.w500,
    color: _primaryTextColor,
    letterSpacing: 0.5,
  );
  
  TextStyle get monoLarge => TextStyle(
    fontFamily: monoFont,
    fontSize: _fontSize(_titleLarge),
    fontWeight: FontWeight.bold,
    color: _primaryTextColor,
  );
  
  // Button text
  TextStyle get button => TextStyle(
    fontFamily: primaryFont,
    fontSize: _fontSize(_labelLarge),
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  
  // Method to get a custom sized style
  TextStyle custom({
    double size = 14,
    FontWeight weight = FontWeight.normal,
    Color? color,
    double height = 1.4,
    double letterSpacing = 0,
    String? fontFamily,
    FontStyle fontStyle = FontStyle.normal,
  }) =>
      TextStyle(
        fontFamily: fontFamily ?? primaryFont,
        fontSize: _fontSize(size),
        fontWeight: weight,
        color: color ?? _primaryTextColor,
        height: height,
        letterSpacing: letterSpacing,
        fontStyle: fontStyle,
      );
  
  // Convenience method to copy with different color
  TextStyle withColor(TextStyle style, Color color) => style.copyWith(color: color);
  
  // Convenience method to make italic
  TextStyle italic(TextStyle style) => style.copyWith(fontStyle: FontStyle.italic);
  
  // Convenience method to make bold
  TextStyle bold(TextStyle style) => style.copyWith(fontWeight: FontWeight.bold);
}

/// Extension for easy access to text styles from context
extension TextStylesExtension on BuildContext {
  AppTextStyles get textStyles => AppTextStyles(this);
}

/// Responsive text widget that automatically scales
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? baseSize;
  
  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.baseSize,
  });
  
  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    
    TextStyle effectiveStyle = style ?? const TextStyle();
    if (baseSize != null) {
      effectiveStyle = effectiveStyle.copyWith(
        fontSize: responsive.fontSize(baseSize!),
      );
    }
    
    return Text(
      text,
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Auto-sizing text that fits within constraints
class FittedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double minFontSize;
  final double maxFontSize;
  final int? maxLines;
  final TextAlign? textAlign;
  
  const FittedText(
    this.text, {
    super.key,
    this.style,
    this.minFontSize = 10,
    this.maxFontSize = 100,
    this.maxLines,
    this.textAlign,
  });
  
  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
      ),
    );
  }
}
