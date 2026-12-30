import 'dart:ui' as ui;
import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive.dart';

Widget settingsPanel({
  required Widget child,
  required bool isDark,
  required Responsive responsive,
  double borderRadius = FurqanRadius.xl,
  EdgeInsetsGeometry? padding,
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(responsive.radius(borderRadius)),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Container(
        padding: padding ?? EdgeInsets.all(responsive.sp(FurqanSpace.lg)),
        decoration: BoxDecoration(
          color: isDark
              ? FurqanColors.night.withValues(alpha: 0.55)
              : Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(responsive.radius(borderRadius)),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.05),
            width: 1.5,
          ),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: responsive.sp(20),
                offset: const Offset(0, 10),
              ),
          ],
        ),
        child: child,
      ),
    ),
  );
}
