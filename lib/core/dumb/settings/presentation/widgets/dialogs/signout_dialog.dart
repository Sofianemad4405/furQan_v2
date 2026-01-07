import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/auth/presentation/screens/auth_screen.dart';

void showSignOutDialog(BuildContext context, bool isDark) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      title: Text(
        "settings_dialog_signout_title".tr(),
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontFamily: context.locale.languageCode == 'ar'
              ? 'IBM Plex Sans Arabic'
              : null,
        ),
      ),
      content: Text(
        "settings_dialog_signout_message".tr(),
        style: TextStyle(
          color: isDark ? Colors.blueGrey[200] : Colors.black87,
          fontFamily: context.locale.languageCode == 'ar'
              ? 'IBM Plex Sans Arabic'
              : null,
        ),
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
            Navigator.pop(ctx); // Close dialog
            await context.read<AuthCubit>().logout();
            if (ctx.mounted) {
              Navigator.of(ctx).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => AuthScreen(onAuthComplete: (_) {}),
                ),
                (route) => false,
              );
            }
          },
          child: Text(
            "settings_sign_out".tr(),
            style: TextStyle(
              color: Colors.red,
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
