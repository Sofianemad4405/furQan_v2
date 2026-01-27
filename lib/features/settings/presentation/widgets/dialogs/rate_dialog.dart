import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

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
              const SizedBox(height: 24),
              // Stars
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
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? 'IBM Plex Sans Arabic'
                      : null,
                ),
                decoration: InputDecoration(
                  hintText: "settings_rate_hint".tr(),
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
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "settings_rate_submit".tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: context.locale.languageCode == 'ar'
                          ? 'IBM Plex Sans Arabic'
                          : null,
                      color: Colors.white,
                    ),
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
