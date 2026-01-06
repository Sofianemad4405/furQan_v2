import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

void showPrivacyDialog(BuildContext context, bool isDark) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Color(0xFF10B981),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  "settings_privacy_title".tr(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: context.locale.languageCode == 'ar'
                        ? 'IBM Plex Sans Arabic'
                        : null,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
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
                  _buildSection(
                    context,
                    isDark,
                    "settings_privacy_section5_title".tr(),
                    "settings_privacy_section5_content".tr(),
                  ),
                  _buildSection(
                    context,
                    isDark,
                    "settings_privacy_section6_title".tr(),
                    "settings_privacy_section6_content".tr(),
                  ),
                  const SizedBox(height: 20),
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
                  backgroundColor: const Color(0xFF10B981),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "settings_privacy_understand".tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: context.locale.languageCode == 'ar'
                        ? 'IBM Plex Sans Arabic'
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
                ? 'IBM Plex Sans Arabic'
                : null,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            fontFamily: context.locale.languageCode == 'ar'
                ? 'IBM Plex Sans Arabic'
                : null,
            color: isDark ? Colors.blueGrey[300] : Colors.black54,
          ),
        ),
      ],
    ),
  );
}
