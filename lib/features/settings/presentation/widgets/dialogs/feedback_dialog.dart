import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/settings/presentation/widgets/dialogs/dialog_helpers.dart';
import 'package:url_launcher/url_launcher.dart';

void showFeedbackDialog(BuildContext context, bool isDark) {
  String selectedType = 'Bug Report';
  final TextEditingController messageController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setState) => buildBottomSheetContainer(
        ctx,
        isDark,
        "settings_feedback_title".tr(),
        Column(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                GestureDetector(
                  onTap: () => setState(() => selectedType = 'Bug Report'),
                  child: buildChip(
                    "settings_feedback_bug".tr(),
                    Icons.bug_report_rounded,
                    selectedType == 'Bug Report',
                    isDark,
                    context,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => selectedType = 'Feature'),
                  child: buildChip(
                    "settings_feedback_feature".tr(),
                    Icons.lightbulb_outline,
                    selectedType == 'Feature',
                    isDark,
                    context,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => selectedType = 'Other'),
                  child: buildChip(
                    "settings_feedback_other".tr(),
                    Icons.chat_bubble_outline,
                    selectedType == 'Other',
                    isDark,
                    context,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              maxLines: 4,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
              ),
              decoration: InputDecoration(
                hintText: "settings_feedback_hint".tr(),
                hintStyle: TextStyle(
                  color: isDark ? Colors.white30 : Colors.black38,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? 'IBM Plex Sans Arabic'
                      : null,
                ),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  // Validate message
                  if (messageController.text.trim().isEmpty) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.locale.languageCode == 'ar'
                                ? 'الرجاء كتابة رسالة'
                                : 'Please write a message',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }

                  try {
                    final subject = Uri.encodeComponent(
                      'settings_feedback_email_subject'.tr(
                        namedArgs: {'type': selectedType},
                      ),
                    );
                    final body = Uri.encodeComponent(messageController.text);
                    final emailUri = Uri.parse(
                      'mailto:sofianemad4405@gmail.com?subject=$subject&body=$body',
                    );

                    // Try to launch email directly
                    final launched = await launchUrl(
                      emailUri,
                      mode: LaunchMode.externalApplication,
                    );
                    
                    if (launched) {
                      if (ctx.mounted) Navigator.pop(ctx);
                    } else {
                      // Fallback: try platformDefault mode
                      final launchedDefault = await launchUrl(
                        emailUri,
                        mode: LaunchMode.platformDefault,
                      );
                      
                      if (launchedDefault) {
                        if (ctx.mounted) Navigator.pop(ctx);
                      } else {
                        throw Exception('Could not launch email client');
                      }
                    }
                  } catch (e) {
                    // Error launching email
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.locale.languageCode == 'ar'
                                ? 'لا يمكن فتح تطبيق البريد الإلكتروني. الرجاء التأكد من تثبيت تطبيق بريد إلكتروني.'
                                : 'Cannot open email app. Please ensure you have an email app installed.',
                          ),
                          backgroundColor: Colors.red,
                          duration: const Duration(seconds: 4),
                        ),
                      );
                      Navigator.pop(ctx);
                    }
                  }
                },
                style: getButtonStyle(),
                child: Text(
                  "settings_feedback_submit".tr(),
                  style: TextStyle(
                    fontFamily: context.locale.languageCode == 'ar'
                        ? 'IBM Plex Sans Arabic'
                        : null,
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
