import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/dialog_helpers.dart';

void showFeedbackDialog(BuildContext context, bool isDark) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => buildBottomSheetContainer(
      ctx,
      isDark,
      "Send Feedback",
      Column(
        children: [
          Row(
            children: [
              buildChip("Bug Report", Icons.bug_report_rounded, true, isDark),
              const SizedBox(width: 8),
              buildChip("Feature", Icons.lightbulb_outline, false, isDark),
              const SizedBox(width: 8),
              buildChip("Other", Icons.chat_bubble_outline, false, isDark),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            maxLines: 4,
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
              onPressed: () => Navigator.pop(ctx),
              style: getButtonStyle(),
              child: const Text("Submit Feedback"),
            ),
          ),
        ],
      ),
    ),
  );
}
