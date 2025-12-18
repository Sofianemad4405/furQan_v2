import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/dialogs/dialog_helpers.dart';

void showAboutDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF10B981), width: 2),
                image: const DecorationImage(
                  image: NetworkImage('https://i.pravatar.cc/150?img=68'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Ahmed Ali",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const Text(
              "LEAD DEVELOPER",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: Color(0xFF10B981),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Passionate about building digital experiences that connect hearts to the Quran.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.blueGrey[200] : Colors.blueGrey[600],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildSocialIcon(Icons.code, isDark),
                const SizedBox(width: 24),
                buildSocialIcon(Icons.alternate_email, isDark),
                const SizedBox(width: 24),
                buildSocialIcon(Icons.mail_outline, isDark),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              "v1.0.0 • Made with ❤️",
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
