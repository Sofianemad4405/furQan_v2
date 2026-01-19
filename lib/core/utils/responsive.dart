import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Device type enumeration for responsive layouts
enum DeviceType {
  mobile,
  tablet,
  desktop,
}

/// Screen size category for fine-grained control
enum ScreenSize {
  xSmall,  // < 360
  small,   // 360 - 400
  medium,  // 400 - 600
  large,   // 600 - 900
  xLarge,  // 900 - 1200
  xxLarge, // > 1200
}

/// Responsive utilities for building adaptive UIs
/// 
/// Usage:
/// ```dart
/// // In build method
/// final responsive = Responsive(context);
/// 
/// // Get responsive values
/// final padding = responsive.sp(16);
/// final fontSize = responsive.fontSize(14);
/// final width = responsive.wp(50); // 50% of screen width
/// ```
class Responsive {
  final BuildContext context;
  late final MediaQueryData _mediaQuery;
  late final double _screenWidth;
  late final double _screenHeight;
  late final double _safeAreaTop;
  late final double _safeAreaBottom;
  late final double _safeAreaLeft;
  late final double _safeAreaRight;
  late final Orientation _orientation;
  late final double _textScaleFactor;
  late final DeviceType _deviceType;
  late final ScreenSize _screenSize;
  
  // Base design dimensions (iPhone 14 Pro as reference)
  static const double _designWidth = 393.0;
  static const double _designHeight = 852.0;
  
  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
  
  Responsive(this.context) {
    _mediaQuery = MediaQuery.of(context);
    _screenWidth = _mediaQuery.size.width;
    _screenHeight = _mediaQuery.size.height;
    _safeAreaTop = _mediaQuery.padding.top;
    _safeAreaBottom = _mediaQuery.padding.bottom;
    _safeAreaLeft = _mediaQuery.padding.left;
    _safeAreaRight = _mediaQuery.padding.right;
    _orientation = _mediaQuery.orientation;
    _textScaleFactor = _mediaQuery.textScaler.scale(1);
    _deviceType = _calculateDeviceType();
    _screenSize = _calculateScreenSize();
  }
  
  // Getters
  double get screenWidth => _screenWidth;
  double get screenHeight => _screenHeight;
  double get safeAreaTop => _safeAreaTop;
  double get safeAreaBottom => _safeAreaBottom;
  double get safeAreaLeft => _safeAreaLeft;
  double get safeAreaRight => _safeAreaRight;
  Orientation get orientation => _orientation;
  double get textScaleFactor => _textScaleFactor;
  DeviceType get deviceType => _deviceType;
  ScreenSize get screenSize => _screenSize;
  
  bool get isPortrait => _orientation == Orientation.portrait;
  bool get isLandscape => _orientation == Orientation.landscape;
  bool get isMobile => _deviceType == DeviceType.mobile;
  bool get isTablet => _deviceType == DeviceType.tablet;
  bool get isDesktop => _deviceType == DeviceType.desktop;
  
  /// Safe screen width (excluding system UI)
  double get safeWidth => _screenWidth - _safeAreaLeft - _safeAreaRight;
  
  /// Safe screen height (excluding system UI)
  double get safeHeight => _screenHeight - _safeAreaTop - _safeAreaBottom;
  
  /// Aspect ratio of the screen
  double get aspectRatio => _screenWidth / _screenHeight;
  
  /// Calculate device type based on screen width
  DeviceType _calculateDeviceType() {
    if (_screenWidth < mobileBreakpoint) {
      return DeviceType.mobile;
    } else if (_screenWidth < tabletBreakpoint) {
      return DeviceType.tablet;
    } else {
      return DeviceType.desktop;
    }
  }
  
  /// Calculate screen size category
  ScreenSize _calculateScreenSize() {
    if (_screenWidth < 360) return ScreenSize.xSmall;
    if (_screenWidth < 400) return ScreenSize.small;
    if (_screenWidth < 600) return ScreenSize.medium;
    if (_screenWidth < 900) return ScreenSize.large;
    if (_screenWidth < 1200) return ScreenSize.xLarge;
    return ScreenSize.xxLarge;
  }
  
  /// Width percentage - returns a value based on percentage of screen width
  /// Example: wp(50) returns 50% of screen width
  double wp(double percentage) => _screenWidth * (percentage / 100);
  
  /// Height percentage - returns a value based on percentage of screen height
  /// Example: hp(50) returns 50% of screen height
  double hp(double percentage) => _screenHeight * (percentage / 100);
  
  /// Scaled pixels - scales a value based on screen width ratio
  /// Use for spacing, padding, margins, icon sizes
  double sp(double size) {
    final ratio = _screenWidth / _designWidth;
    // Clamp the ratio to prevent extreme scaling
    final clampedRatio = ratio.clamp(0.75, 1.5);
    return size * clampedRatio;
  }
  
  /// Vertical scaled pixels - scales based on screen height
  /// Use for vertical spacing that needs to be proportional to height
  double vsp(double size) {
    final ratio = _screenHeight / _designHeight;
    final clampedRatio = ratio.clamp(0.75, 1.5);
    return size * clampedRatio;
  }
  
  /// Responsive font size with accessibility support
  /// Scales based on screen width and respects system text scaling
  double fontSize(double size, {bool allowScaling = true}) {
    final ratio = _screenWidth / _designWidth;
    // More conservative scaling for fonts
    final clampedRatio = ratio.clamp(0.85, 1.25);
    final scaledSize = size * clampedRatio;
    
    if (allowScaling) {
      // Respect accessibility settings but limit extreme scaling
      final accessibilityScale = _textScaleFactor.clamp(0.8, 1.5);
      return scaledSize * accessibilityScale;
    }
    return scaledSize;
  }
  
  /// Icon size that scales appropriately
  double iconSize(double size) {
    return sp(size).clamp(size * 0.8, size * 1.4);
  }
  
  /// Border radius that scales with screen
  double radius(double size) {
    return sp(size).clamp(size * 0.75, size * 1.25);
  }
  
  /// Returns different values based on device type
  T byDevice<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    switch (_deviceType) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet ?? mobile;
      case DeviceType.desktop:
        return desktop ?? tablet ?? mobile;
    }
  }
  
  /// Returns different values based on screen size
  T bySize<T>({
    required T small,
    T? medium,
    T? large,
    T? xLarge,
  }) {
    switch (_screenSize) {
      case ScreenSize.xSmall:
      case ScreenSize.small:
        return small;
      case ScreenSize.medium:
        return medium ?? small;
      case ScreenSize.large:
        return large ?? medium ?? small;
      case ScreenSize.xLarge:
      case ScreenSize.xxLarge:
        return xLarge ?? large ?? medium ?? small;
    }
  }
  
  /// Returns different values based on orientation
  T byOrientation<T>({
    required T portrait,
    required T landscape,
  }) {
    return isPortrait ? portrait : landscape;
  }
  
  /// Maximum content width for larger screens
  /// Prevents content from stretching too wide on tablets/desktops
  double maxContentWidth({double maxWidth = 600}) {
    return math.min(_screenWidth, maxWidth);
  }
  
  /// Columns for grid layouts based on screen size
  int gridColumns({
    int mobile = 2,
    int tablet = 3,
    int desktop = 4,
  }) {
    return byDevice(mobile: mobile, tablet: tablet, desktop: desktop);
  }
  
  /// Aspect ratio for cards based on device
  double cardAspectRatio({
    double mobile = 1.2,
    double tablet = 1.0,
    double desktop = 0.9,
  }) {
    return byDevice(mobile: mobile, tablet: tablet, desktop: desktop);
  }
}

/// Extension on BuildContext for easy access
extension ResponsiveExtension on BuildContext {
  Responsive get responsive => Responsive(this);
  
  // Quick access helpers
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  bool get isPortrait => MediaQuery.of(this).orientation == Orientation.portrait;
  bool get isLandscape => MediaQuery.of(this).orientation == Orientation.landscape;
  EdgeInsets get safePadding => MediaQuery.of(this).padding;
  
  /// Check if screen is considered small
  bool get isSmallScreen => screenWidth < 360;
  
  /// Check if screen is considered large
  bool get isLargeScreen => screenWidth > 600;
  
  /// Check if device is a tablet
  bool get isTablet => screenWidth >= 600 && screenWidth < 900;
}

/// Responsive widget that rebuilds when constraints change
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, Responsive responsive) builder;
  
  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });
  
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return builder(context, Responsive(context));
      },
    );
  }
}

/// Widget that shows different layouts based on device type
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });
  
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, responsive) {
        switch (responsive.deviceType) {
          case DeviceType.mobile:
            return mobile;
          case DeviceType.tablet:
            return tablet ?? mobile;
          case DeviceType.desktop:
            return desktop ?? tablet ?? mobile;
        }
      },
    );
  }
}

/// Widget that shows different layouts based on orientation
class OrientationLayout extends StatelessWidget {
  final Widget portrait;
  final Widget landscape;
  
  const OrientationLayout({
    super.key,
    required this.portrait,
    required this.landscape,
  });
  
  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return orientation == Orientation.portrait ? portrait : landscape;
      },
    );
  }
}

/// Constrained content width wrapper for larger screens
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final Alignment alignment;
  
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 600,
    this.padding,
    this.alignment = Alignment.center,
  });
  
  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
        ),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(
            horizontal: responsive.sp(16),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Safe area wrapper with responsive padding
class ResponsiveSafeArea extends StatelessWidget {
  final Widget child;
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;
  final EdgeInsetsGeometry? additionalPadding;
  
  const ResponsiveSafeArea({
    super.key,
    required this.child,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
    this.additionalPadding,
  });
  
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: additionalPadding != null
          ? Padding(padding: additionalPadding!, child: child)
          : child,
    );
  }
}
