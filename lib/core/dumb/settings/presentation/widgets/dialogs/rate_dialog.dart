import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/dialog_helpers.dart';

void showRateDialog(BuildContext context, bool isDark) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => buildBottomSheetContainer(
      ctx,
      isDark,
      "Rate App",
      Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => Icon(
                Icons.star_rounded,
                size: 40,
                color: index < 4
                    ? Colors.amber
                    : (isDark ? Colors.white24 : Colors.black12),
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            maxLines: 2,
            decoration: InputDecoration(
              hintText: "Leave a comment (optional)",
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
              child: const Text("Submit Review"),
            ),
          ),
        ],
      ),
    ),
  );
}
