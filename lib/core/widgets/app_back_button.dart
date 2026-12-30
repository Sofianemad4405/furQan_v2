import 'package:flutter/material.dart';

/// A unified back button widget for consistent navigation across the app.
/// Uses `Icons.arrow_back_ios_new_rounded` as the standard icon.
class AppBackButton extends StatelessWidget {
  /// Callback when the button is pressed. If null, defaults to Navigator.pop(context).
  final VoidCallback? onPressed;

  /// Color of the icon. Defaults to theme-aware color (white in dark, dark in light).
  final Color? color;

  /// Size of the icon. Defaults to 20.
  final double size;

  /// Padding around the icon button.
  final EdgeInsetsGeometry? padding;

  /// If true, wraps the button in a decorated container.
  final bool contained;

  /// Size of the container when [contained] is true. Defaults to 40.
  final double containerSize;

  /// Border radius of the container when [contained] is true. Defaults to 12.
  final double containerBorderRadius;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.color,
    this.size = 20,
    this.padding,
    this.contained = false,
    this.containerSize = 40,
    this.containerBorderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor =
        color ?? (isDark ? Colors.white : const Color(0xFF0F172A));

    if (contained) {
      return GestureDetector(
        onTap: onPressed ?? () => Navigator.of(context).pop(),
        child: Container(
          width: containerSize,
          height: containerSize,
          decoration: BoxDecoration(
            // color: isDark
            //     ? Colors.white.withValues(alpha: 0.1)
            //     : Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(containerBorderRadius),
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: iconColor,
            size: size,
          ),
        ),
      );
    }

    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed ?? () => Navigator.of(context).pop(),
      padding: padding ?? const EdgeInsets.all(8),
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: iconColor,
        size: size,
      ),
    );
  }
}
