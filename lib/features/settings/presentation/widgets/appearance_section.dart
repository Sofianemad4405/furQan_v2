import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/settings/presentation/widgets/glass_card.dart';
import 'package:furqan/features/settings/presentation/widgets/section_header.dart';
import 'package:furqan/features/settings/presentation/widgets/select_setting.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';

class AppearanceSection extends StatelessWidget {
  const AppearanceSection({
    super.key,
    required this.isDark,
    required this.theme,
    required this.fontSize,
    required this.arabicFont,
  });
  final bool isDark;
  final String theme;
  final String fontSize;
  final String arabicFont;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            isDark: isDark,
            icon: isDark ? Iconsax.moon5 : Iconsax.sun_15,
            title: 'settings_appearance_title'.tr(),
          ),
          const Gap(16),
          SelectSetting(
            isDark: isDark,
            label: 'settings_appearance_theme'.tr(),
            value: theme,
            options: {
              'light': 'settings_appearance_light_mode'.tr(),
              'dark': 'settings_appearance_dark_mode'.tr(),
              'auto': 'settings_appearance_auto_mode'.tr(),
            },
            onChanged: (value) {
              context.read<ThemeCubit>().changeTheme(value);
            },
          ),
          const Divider(height: 24),
          SelectSetting(
            isDark: isDark,
            label: 'settings_appearance_font_size'.tr(),
            value: fontSize,
            options: {
              'small': 'settings_small'.tr(),
              'medium': 'settings_medium'.tr(),
              'large': 'settings_large'.tr(),
            },
            onChanged: (value) {},
          ),
          const Divider(height: 24),
          SelectSetting(
            isDark: isDark,
            label: 'settings_appearance_arabic_font'.tr(),
            value: arabicFont,
            options: {
              'amiri': 'settings_amiri'.tr(),
              'scheherazade': 'settings_appearance_scheherazade'.tr(),
            },
            onChanged: (value) {},
          ),
        ],
      ),
    );
  }
}
