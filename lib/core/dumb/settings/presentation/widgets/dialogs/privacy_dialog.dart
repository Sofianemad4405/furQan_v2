import 'package:flutter/material.dart';

void showPrivacyDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      title: Text(
        "Privacy Policy",
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
      ),
      content: Text(
        "We do not collect personal usage data. Your progress is stored locally on your device.",
        style: TextStyle(color: isDark ? Colors.blueGrey[200] : Colors.black87),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Close"),
        ),
      ],
    ),
  );
}
