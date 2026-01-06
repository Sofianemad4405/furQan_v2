import 'package:easy_localization/easy_localization.dart';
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
              "settings_about_developer".tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            Text(
              "settings_about_role".tr(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
                color: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "settings_about_bio".tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.blueGrey[200] : Colors.blueGrey[600],
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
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
              "settings_about_version".tr(namedArgs: {'version': '1.0.0'}),
              style: TextStyle(
                fontSize: 10,
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
