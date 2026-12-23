import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

void showPrivacyDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: isDark ? FurqanColors.night : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FurqanRadius.xl)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: FurqanColors.emeraldBright.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: FurqanColors.emeraldBright,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: FurqanSpace.lg),
                  Expanded(
                    child: Text(
                      "settings_privacy_title".tr(),
                      style: TextStyle(
                        fontSize: FurqanType.stat,
                        fontWeight: FontWeight.bold,
                        fontFamily: context.locale.languageCode == 'ar'
                            ? FurqanType.arabicFamily
                            : null,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(
                      context,
                      isDark,
                      "settings_privacy_section1_title".tr(),
                      "settings_privacy_section1_content".tr(),
                    ),
                    _buildSection(
                      context,
                      isDark,
                      "settings_privacy_section2_title".tr(),
                      "settings_privacy_section2_content".tr(),
                    ),
                    _buildSection(
                      context,
                      isDark,
                      "settings_privacy_section3_title".tr(),
                      "settings_privacy_section3_content".tr(),
                    ),
                    _buildSection(
                      context,
                      isDark,
                      "settings_privacy_section4_title".tr(),
                      "settings_privacy_section4_content".tr(),
                    ),
                    // _buildSection(
                    //   context,
                    //   isDark,
                    //   "settings_privacy_section5_title".tr(),
                    //   "settings_privacy_section5_content".tr(),
                    // ),
                    _buildSection(
                      context,
                      isDark,
                      "settings_privacy_section6_title".tr(),
                      "settings_privacy_section6_content".tr(),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            // Close button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FurqanColors.emeraldBright,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                    ),
                  ),
                  child: Text(
                    "settings_privacy_understand".tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: context.locale.languageCode == 'ar'
                          ? FurqanType.arabicFamily
                          : null,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildSection(
  BuildContext context,
  bool isDark,
  String title,
  String content,
) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: context.locale.languageCode == 'ar'
                ? FurqanType.arabicFamily
                : null,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: FurqanSpace.sm),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            fontFamily: context.locale.languageCode == 'ar'
                ? FurqanType.arabicFamily
                : null,
            color: isDark ? Colors.blueGrey[300] : Colors.black54,
          ),
        ),
      ],
    ),
  );
}
