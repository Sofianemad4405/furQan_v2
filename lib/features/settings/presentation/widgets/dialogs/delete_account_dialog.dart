import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/landing/presentation/landing.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

void showDeleteAccountDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is DeleteAccountSuccess) {
          Navigator.of(dialogContext).pop();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => LandingPage(
                onNext: () {
                  // Handle landing page completion
                  final prefs = sl<Prefs>();
                  prefs.saveLandingShown(true);
                  // Don't show setup screen again since we already have it shown once
                  prefs.saveSetupScreenShown(true);
                  // Navigate to root page
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/', (route) => false);
                },
                onThemeChanged: (isDark) {
                  context.read<ThemeCubit>().changeTheme(
                    isDark ? "dark" : "light",
                  );
                },
              ),
            ),
            (route) => false,
          );
        } else if (state is DeleteAccountError) {
          Navigator.of(dialogContext).pop(); // Close dialog
          SnackBarHelper.showSnackBarOnce(
            context,
            'Error: ${state.error}',
            content: Text(
              'Error: ${state.error}',
              style: const TextStyle(fontFamily: 'IBM Plex Sans Arabic'),
            ),
            backgroundColor: Colors.red,
          );
        }
      },
      builder: (context, state) {
        final isDeleting = state is DeleteAccountLoading;

        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
          title: Text(
            "auth_delete_account_title".tr(),
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontFamily: context.locale.languageCode == 'ar'
                  ? 'IBM Plex Sans Arabic'
                  : null,
            ),
          ),
          content: isDeleting
              ? Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        "settings_deleting_account".tr(),
                        style: TextStyle(
                          color: isDark ? Colors.blueGrey[200] : Colors.black87,
                          fontFamily: context.locale.languageCode == 'ar'
                              ? 'IBM Plex Sans Arabic'
                              : null,
                        ),
                      ),
                    ),
                  ],
                )
              : Text(
                  "auth_delete_account_confirm".tr(),
                  style: TextStyle(
                    color: isDark ? Colors.blueGrey[200] : Colors.black87,
                    fontFamily: context.locale.languageCode == 'ar'
                        ? 'IBM Plex Sans Arabic'
                        : null,
                  ),
                ),
          actions: isDeleting
              ? []
              : [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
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
                    onPressed: () {
                      context.read<AuthCubit>().deleteAccount();
                    },
                    child: Text(
                      "common_delete".tr(),
                      style: TextStyle(
                        color: Colors.red,
                        fontFamily: context.locale.languageCode == 'ar'
                            ? 'IBM Plex Sans Arabic'
                            : null,
                      ),
                    ),
                  ),
                ],
        );
      },
    ),
  );
}
