import 'package:flutter/material.dart';

void showSignOutDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      title: Text(
        "Sign Out",
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
      ),
      content: Text(
        "Are you sure you want to sign out?",
        style: TextStyle(color: isDark ? Colors.blueGrey[200] : Colors.black87),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Sign Out", style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}
