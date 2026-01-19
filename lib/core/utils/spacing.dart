import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive.dart';

/// Centralized spacing system for consistent UI across the app
/// 
/// Usage:
/// ```dart
/// // Get spacing instance
/// final spacing = AppSpacing(context);
/// 
/// // Use scaled spacing
/// Padding(padding: spacing.paddingAll(AppSpacing.md));
/// SizedBox(height: spacing.vertical(AppSpacing.lg));
/// ```
class AppSpacing {
  final BuildContext context;
  late final Responsive _responsive;
  
  // Base spacing values (design tokens)
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 48.0;
  static const double massive = 64.0;
  
  AppSpacing(this.context) {
    _responsive = Responsive(context);
  }
  
  // Scaled spacing values
  double get xxsScaled => _responsive.sp(xxs);
  double get xsScaled => _responsive.sp(xs);
  double get smScaled => _responsive.sp(sm);
  double get mdScaled => _responsive.sp(md);
  double get lgScaled => _responsive.sp(lg);
  double get xlScaled => _responsive.sp(xl);
  double get xxlScaled => _responsive.sp(xxl);
  double get xxxlScaled => _responsive.sp(xxxl);
  double get hugeScaled => _responsive.sp(huge);
  double get massiveScaled => _responsive.sp(massive);
  
  /// Scale any custom spacing value
  double scale(double value) => _responsive.sp(value);
  
  /// Vertical scale (based on screen height)
  double vScale(double value) => _responsive.vsp(value);
  
  /// Horizontal spacing widget
  Widget horizontal(double size) => SizedBox(width: _responsive.sp(size));
  
  /// Vertical spacing widget
  Widget vertical(double size) => SizedBox(height: _responsive.sp(size));
  
  /// Responsive gap based on screen size
  Widget adaptiveGap({
    double mobile = md,
    double? tablet,
    double? desktop,
  }) {
    final size = _responsive.byDevice(
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
    return SizedBox(
      width: _responsive.sp(size),
      height: _responsive.sp(size),
    );
  }
  
  // EdgeInsets helpers
  EdgeInsets paddingAll(double size) => EdgeInsets.all(_responsive.sp(size));
  
  EdgeInsets paddingHorizontal(double size) => 
      EdgeInsets.symmetric(horizontal: _responsive.sp(size));
  
  EdgeInsets paddingVertical(double size) => 
      EdgeInsets.symmetric(vertical: _responsive.sp(size));
  
  EdgeInsets paddingSymmetric({double horizontal = 0, double vertical = 0}) =>
      EdgeInsets.symmetric(
        horizontal: _responsive.sp(horizontal),
        vertical: _responsive.sp(vertical),
      );
  
  EdgeInsets paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) =>
      EdgeInsets.only(
        left: _responsive.sp(left),
        top: _responsive.sp(top),
        right: _responsive.sp(right),
        bottom: _responsive.sp(bottom),
      );
  
  // Common padding presets
  EdgeInsets get paddingScreen => EdgeInsets.symmetric(
    horizontal: _responsive.sp(lg),
    vertical: _responsive.sp(xl),
  );
  
  EdgeInsets get paddingCard => EdgeInsets.all(_responsive.sp(lg));
  
  EdgeInsets get paddingListItem => EdgeInsets.symmetric(
    horizontal: _responsive.sp(lg),
    vertical: _responsive.sp(md),
  );
  
  EdgeInsets get paddingSection => EdgeInsets.symmetric(
    vertical: _responsive.sp(xxl),
  );
  
  EdgeInsets get paddingButton => EdgeInsets.symmetric(
    horizontal: _responsive.sp(xl),
    vertical: _responsive.sp(md),
  );
  
  // Adaptive padding that changes with screen size
  EdgeInsets adaptivePadding({
    double mobileHorizontal = lg,
    double mobileVertical = lg,
    double? tabletHorizontal,
    double? tabletVertical,
    double? desktopHorizontal,
    double? desktopVertical,
  }) {
    final h = _responsive.byDevice(
      mobile: mobileHorizontal,
      tablet: tabletHorizontal,
      desktop: desktopHorizontal,
    );
    final v = _responsive.byDevice(
      mobile: mobileVertical,
      tablet: tabletVertical,
      desktop: desktopVertical,
    );
    return EdgeInsets.symmetric(
      horizontal: _responsive.sp(h),
      vertical: _responsive.sp(v),
    );
  }
}

/// Extension for easy access to spacing from context
extension SpacingExtension on BuildContext {
  AppSpacing get spacing => AppSpacing(this);
}

/// Pre-defined gap widgets that scale responsively
class Gap extends StatelessWidget {
  final double size;
  final bool vertical;
  
  const Gap(this.size, {super.key, this.vertical = true});
  
  const Gap.xxs({super.key, this.vertical = true}) : size = AppSpacing.xxs;
  const Gap.xs({super.key, this.vertical = true}) : size = AppSpacing.xs;
  const Gap.sm({super.key, this.vertical = true}) : size = AppSpacing.sm;
  const Gap.md({super.key, this.vertical = true}) : size = AppSpacing.md;
  const Gap.lg({super.key, this.vertical = true}) : size = AppSpacing.lg;
  const Gap.xl({super.key, this.vertical = true}) : size = AppSpacing.xl;
  const Gap.xxl({super.key, this.vertical = true}) : size = AppSpacing.xxl;
  const Gap.xxxl({super.key, this.vertical = true}) : size = AppSpacing.xxxl;
  const Gap.huge({super.key, this.vertical = true}) : size = AppSpacing.huge;
  
  @override
  Widget build(BuildContext context) {
    final scaled = context.responsive.sp(size);
    return vertical 
        ? SizedBox(height: scaled) 
        : SizedBox(width: scaled);
  }
}

/// Horizontal gap
class HGap extends StatelessWidget {
  final double size;
  
  const HGap(this.size, {super.key});
  
  const HGap.xxs({super.key}) : size = AppSpacing.xxs;
  const HGap.xs({super.key}) : size = AppSpacing.xs;
  const HGap.sm({super.key}) : size = AppSpacing.sm;
  const HGap.md({super.key}) : size = AppSpacing.md;
  const HGap.lg({super.key}) : size = AppSpacing.lg;
  const HGap.xl({super.key}) : size = AppSpacing.xl;
  const HGap.xxl({super.key}) : size = AppSpacing.xxl;
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: context.responsive.sp(size));
  }
}

/// Vertical gap
class VGap extends StatelessWidget {
  final double size;
  
  const VGap(this.size, {super.key});
  
  const VGap.xxs({super.key}) : size = AppSpacing.xxs;
  const VGap.xs({super.key}) : size = AppSpacing.xs;
  const VGap.sm({super.key}) : size = AppSpacing.sm;
  const VGap.md({super.key}) : size = AppSpacing.md;
  const VGap.lg({super.key}) : size = AppSpacing.lg;
  const VGap.xl({super.key}) : size = AppSpacing.xl;
  const VGap.xxl({super.key}) : size = AppSpacing.xxl;
  const VGap.xxxl({super.key}) : size = AppSpacing.xxxl;
  const VGap.huge({super.key}) : size = AppSpacing.huge;
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: context.responsive.sp(size));
  }
}

/// Flexible gap that expands to fill available space
class FlexGap extends StatelessWidget {
  final int flex;
  
  const FlexGap({super.key, this.flex = 1});
  
  @override
  Widget build(BuildContext context) {
    return Expanded(flex: flex, child: const SizedBox.shrink());
  }
}
