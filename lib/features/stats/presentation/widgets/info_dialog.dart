import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui';
import 'package:flutter/material.dart';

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

    final textColor = isCustomGradient
        ? Colors.white
        : (isDark ? Colors.white : Colors.black87);
    final subTextColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.8)
        : (isDark ? Colors.white60 : Colors.black54);

    final iconBgColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.2)
        : (isDark ? FurqanColors.nightRaised : Colors.grey.shade100);

    final iconBorderColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.2)
        : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300);

    final btnBgColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.15)
        : (isDark ? FurqanColors.nightRaised : Colors.grey.shade200);

    final btnTextColor = isCustomGradient
        ? Colors.white
        : (isDark ? Colors.white : Colors.grey.shade800);

    final btnBorderColor = isCustomGradient
        ? Colors.white.withValues(alpha: 0.2)
        : (isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade300);

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        width: MediaQuery.of(context).size.width * 0.9,
        child: Material(
          color: Colors.transparent,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(FurqanSpace.xl),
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
                                FurqanColors.nightRaised.withValues(alpha: 0.95),
                                FurqanColors.night.withValues(alpha: 0.98),
                              ]
                            : [
                                Colors.white.withValues(alpha: 0.95),
                                Colors.grey.shade50.withValues(alpha: 0.98),
                              ]),
                ),
                borderRadius: BorderRadius.circular(FurqanRadius.xl),
                border: Border.all(
                  color: isCustomGradient
                      ? Colors.white.withValues(alpha: 0.2)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.1)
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
                      borderRadius: BorderRadius.circular(FurqanRadius.lg),
                      border: Border.all(color: iconBorderColor),
                    ),
                    child: icon is IconData
                        ? Icon(
                            icon as IconData,
                            color: isCustomGradient ? Colors.white : iconColor,
                            size: 32,
                          )
                        : Center(
                            child: Text(
                              icon.toString(),
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                  ),
                  const SizedBox(height: FurqanSpace.xl),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: FurqanType.stat,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.md),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: subTextColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xl),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: btnBgColor,
                        foregroundColor: btnTextColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FurqanRadius.md),
                          side: BorderSide(color: btnBorderColor),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'common_close'.tr(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: FurqanType.arabicFamily,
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
    );
  }
}
