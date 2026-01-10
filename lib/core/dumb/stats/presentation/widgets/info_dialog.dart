import 'package:easy_localization/easy_localization.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';

class InfoDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final dynamic icon; // Can be IconData or String (for emoji)
  final Color iconColor;
  final List<Color>? gradientColors;

  const InfoDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCustomGradient =
        gradientColors != null && gradientColors!.isNotEmpty;

    // If custom gradient (usually dark/vibrant), force white text.
    // Otherwise rely on theme colors.
    final textColor = isCustomGradient
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final subTextColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.8)
        : Theme.of(context).colorScheme.onSurfaceVariant;

    final iconBgColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.2)
        : (isDark ? const Color(0xFF1E293B) : Colors.grey.shade100);

    final iconBorderColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.2)
        : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300);

    final btnBgColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.15)
        : (isDark ? const Color(0xFF1E293B) : Colors.grey.shade200);

    final btnTextColor = isCustomGradient
        ? Colors.white
        : (isDark ? Colors.white : Colors.grey.shade800);

    final btnBorderColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.2)
        : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade300);

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        width: MediaQuery.of(context).size.width * 0.9,
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradientColors != null
                        ? gradientColors!
                              .map((c) => c.withValues(alpha: 0.9))
                              .toList()
                        : (isDark
                              ? [
                                  const Color(
                                    0xFF1E293B,
                                  ).withValues(alpha: 0.95),
                                  const Color(
                                    0xFF0F172A,
                                  ).withValues(alpha: 0.98),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.95),
                                  Colors.grey.shade50.withValues(alpha: 0.98),
                                ]),
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isCustomGradient
                        ? Colors.white.withValues(alpha: 0.2)
                        : (isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.shade300),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: iconBorderColor),
                      ),
                      child: icon is IconData
                          ? Icon(
                              icon as IconData,
                              color: isCustomGradient
                                  ? Colors.white
                                  : iconColor,
                              size: 32,
                            )
                          : Center(
                              child: Text(
                                icon.toString(),
                                style: const TextStyle(fontSize: 32),
                              ),
                            ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: subTextColor,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: btnBgColor,
                          foregroundColor: btnTextColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: btnBorderColor),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'common_close'.tr(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: "IBM Plex Sans Arabic",
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
