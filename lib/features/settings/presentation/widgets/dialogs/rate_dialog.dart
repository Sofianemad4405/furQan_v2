import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';

const String _playStoreUrl =
    'https://play.google.com/store/apps/details?id=com.sofian.furqaaan';

void showRateDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              // Title
              Text(
                "settings_rate_title".tr(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? 'IBM Plex Sans Arabic'
                      : null,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              // Subtitle
              Text(
                "settings_rate_subtitle".tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? 'IBM Plex Sans Arabic'
                      : null,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              // Stars (decorative)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (index) => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(
                      Icons.star_rounded,
                      size: 36,
                      color: Colors.amber,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Rate on Google Play Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final uri = Uri.parse(_playStoreUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                  icon: const FaIcon(FontAwesomeIcons.googlePlay),
                  label: Text(
                    "settings_rate_submit".tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: context.locale.languageCode == 'ar'
                          ? 'IBM Plex Sans Arabic'
                          : null,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Maybe Later Button
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  "common_cancel".tr(),
                  style: TextStyle(
                    fontFamily: context.locale.languageCode == 'ar'
                        ? 'IBM Plex Sans Arabic'
                        : null,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
