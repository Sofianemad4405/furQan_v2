import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/dialog_helpers.dart';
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
        "Send Feedback",
        Column(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                GestureDetector(
                  onTap: () => setState(() => selectedType = 'Bug Report'),
                  child: buildChip(
                    "Bug Report",
                    Icons.bug_report_rounded,
                    selectedType == 'Bug Report',
                    isDark,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => selectedType = 'Feature'),
                  child: buildChip(
                    "Feature",
                    Icons.lightbulb_outline,
                    selectedType == 'Feature',
                    isDark,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => selectedType = 'Other'),
                  child: buildChip(
                    "Other",
                    Icons.chat_bubble_outline,
                    selectedType == 'Other',
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              maxLines: 4,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: "Tell us more...",
                hintStyle: TextStyle(
                  color: isDark ? Colors.white30 : Colors.black38,
                ),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withOpacity(0.05)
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
                  final subject = Uri.encodeComponent(
                    '[$selectedType] FurQan App Feedback',
                  );
                  final body = Uri.encodeComponent(messageController.text);
                  final emailUri = Uri.parse(
                    'mailto:sofianemad012@gmail.com?subject=$subject&body=$body',
                  );

                  if (await canLaunchUrl(emailUri)) {
                    await launchUrl(
                      emailUri,
                      mode: LaunchMode.externalApplication,
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: getButtonStyle(),
                child: const Text("Submit Feedback"),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
