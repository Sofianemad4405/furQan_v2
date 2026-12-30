import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const String _playStoreUrl =
    'https://play.google.com/store/apps/details?id=com.sofiiiaaan.furqan';

void showRateDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: isDark ? FurqanColors.night : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FurqanRadius.xl)),
      child: Padding(
        padding: const EdgeInsets.all(FurqanSpace.xl),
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
                    colors: [FurqanColors.emeraldBright, FurqanColors.emerald],
                  ),
                  borderRadius: BorderRadius.circular(FurqanRadius.lg),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: FurqanSpace.lg),
              // Title
              Text(
                "settings_rate_title".tr(),
                style: TextStyle(
                  fontSize: FurqanType.stat,
                  fontWeight: FontWeight.bold,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? FurqanType.arabicFamily
                      : null,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: FurqanSpace.sm),
              // Subtitle
              Text(
                "settings_rate_subtitle".tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? FurqanType.arabicFamily
                      : null,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              const SizedBox(height: FurqanSpace.xl),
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
              const SizedBox(height: FurqanSpace.xl),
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
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: Text(
                    "settings_rate_submit".tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: context.locale.languageCode == 'ar'
                          ? FurqanType.arabicFamily
                          : null,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FurqanColors.emeraldBright,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: FurqanSpace.md),
              // Maybe Later Button
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  "common_cancel".tr(),
                  style: TextStyle(
                    fontFamily: context.locale.languageCode == 'ar'
                        ? FurqanType.arabicFamily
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
