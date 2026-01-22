import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/app/root_page.dart';
import 'package:furqan/features/landing/presentation/landing.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';

void showDeleteAccountDialog(
  BuildContext context,
  bool isDark, {
  required VoidCallback onThemeChanged,
}) {
  // Capture AuthCubit before showing dialog to avoid provider not found error
  final authCubit = context.read<AuthCubit>();
  // Use root navigator to properly clear all routes including dialogs
  final rootNavigator = Navigator.of(context, rootNavigator: true);
  
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      title: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.red[400],
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "settings_delete_account_title".tr(),
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontFamily: context.locale.languageCode == 'ar'
                    ? 'IBM Plex Sans Arabic'
                    : null,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "settings_delete_account_message".tr(),
            style: TextStyle(
              color: isDark ? Colors.blueGrey[200] : Colors.black87,
              fontFamily: context.locale.languageCode == 'ar'
                  ? 'IBM Plex Sans Arabic'
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.red[400], size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "settings_delete_account_warning".tr(),
                    style: TextStyle(
                      color: Colors.red[400],
                      fontSize: 12,
                      fontFamily: context.locale.languageCode == 'ar'
                          ? 'IBM Plex Sans Arabic'
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(
            "common_cancel".tr(),
            style: TextStyle(
              fontFamily: context.locale.languageCode == 'ar'
                  ? 'IBM Plex Sans Arabic'
                  : null,
            ),
          ),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(ctx); // Close confirmation dialog
            
            // Show loading indicator
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (loadingCtx) => PopScope(
                canPop: false,
                child: AlertDialog(
                  backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                  content: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(width: 16),
                      Text(
                        "settings_deleting_account".tr(),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontFamily: context.locale.languageCode == 'ar'
                              ? 'IBM Plex Sans Arabic'
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );

            await authCubit.deleteAccount();
            
            // Navigate to landing page with proper callback to go to RootPage
            rootNavigator.pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (navContext) => LandingPage(
                  onNext: () {
                    Navigator.of(navContext).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const RootPage()),
                      (route) => false,
                    );
                  },
                  onThemeChanged: (isDark) {
                    navContext.read<ThemeCubit>().changeTheme(
                      isDark ? "dark" : "light",
                    );
                  },
                ),
              ),
              (route) => false, // Remove ALL routes including dialogs
            );
          },
          child: Text(
            "settings_delete_account".tr(),
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontFamily: context.locale.languageCode == 'ar'
                  ? 'IBM Plex Sans Arabic'
                  : null,
            ),
          ),
        ),
      ],
    ),
  );
}
