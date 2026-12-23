import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import '../cubit/cubit/user_settings_cubit.dart';
import '../cubit/cubit/user_settings_state.dart';
import 'settings_panel.dart';
import 'settings_divider.dart';
import 'section_title.dart';
import 'switch_row.dart';

class AppearancePreferences extends StatefulWidget {
  const AppearancePreferences({super.key, required this.prefs});
  final Prefs prefs;

  @override
  State<AppearancePreferences> createState() => _AppearancePreferencesState();
}

class _AppearancePreferencesState extends State<AppearancePreferences> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subTextColor = isDark
        ? Colors.blueGrey.shade400
        : Colors.blueGrey.shade500;
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);
    return BlocBuilder<SettingsCubit, SettingsState>(
      // Only rebuild when preferences change
      buildWhen: (previous, current) =>
          previous.preferences != current.preferences,
      builder: (context, settingsState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              title: 'settings_preferences'.tr().toUpperCase(),
              color: subTextColor,
            ),
            settingsPanel(
              isDark: isDark,
              responsive: responsive,
              child: Column(
                children: [
                  _buildLanguageSelector(isDark, isArabic),
                  SettingsDivider(isDark: isDark),
                  _buildThemeModeSelector(isDark, isArabic),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_audio_language_auto_play_next'.tr(),
                    icon: Icons.playlist_play_rounded,
                    iconColor: const Color(0xFF3B82F6),
                    value: settingsState.preferences.autoPlay,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .updatePreferences(autoPlay: v),
                    isDark: isDark,
                  ),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_background_animations'.tr(),
                    icon: Icons.animation_rounded,
                    iconColor: const Color(0xFFEC4899),
                    value: widget.prefs.animationsEnabled,
                    onChanged: (v) {
                      widget.prefs.saveAnimationsEnabled(v);
                      setState(() {});
                    },
                    isDark: isDark,
                  ),
                  SettingsDivider(isDark: isDark),
                  SwitchRow(
                    label: 'settings_background_decorations'.tr(),
                    icon: Icons.auto_awesome_rounded,
                    iconColor: FurqanColors.emeraldBright,
                    value: widget.prefs.decorationsEnabled,
                    onChanged: (v) {
                      widget.prefs.saveDecorationsEnabled(v);
                      setState(() {});
                    },
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildThemeModeSelector(bool isDark, bool isArabic) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        final options = <(String key, String label, IconData icon)>[
          ('light', isArabic ? 'فاتح' : 'Light', Icons.light_mode_rounded),
          ('dark', isArabic ? 'داكن' : 'Dark', Icons.dark_mode_rounded),
          (
            'system',
            isArabic ? 'النظام' : 'System',
            Icons.brightness_auto_rounded,
          ),
        ];

        final activeKey = mode == ThemeMode.dark
            ? 'dark'
            : mode == ThemeMode.system
            ? 'system'
            : 'light';

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(FurqanSpace.sm),
                    decoration: BoxDecoration(
                      color:
                          (isDark
                                  ? const Color(0xFF8B5CF6)
                                  : const Color(0xFFF59E0B))
                              .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      mode == ThemeMode.system
                          ? Icons.brightness_auto_rounded
                          : (isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded),
                      color: isDark
                          ? const Color(0xFF8B5CF6)
                          : const Color(0xFFF59E0B),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: FurqanSpace.md),
                  Expanded(
                    child: Text(
                      isArabic ? 'المظهر' : 'Appearance',
                      style: TextStyle(
                        fontSize: FurqanType.body,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : FurqanColors.night,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FurqanSpace.md),
              Container(
                padding: const EdgeInsets.all(FurqanSpace.xs),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                ),
                child: Row(
                  children: options.map((opt) {
                    final (key, label, icon) = opt;
                    final selected = activeKey == key;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            context.read<ThemeCubit>().changeTheme(key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? (isDark
                                      ? FurqanColors.emerald
                                      : FurqanColors.emeraldInk)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              Icon(
                                icon,
                                size: 16,
                                color: selected
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white70
                                          : FurqanColors.inkMuted),
                              ),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: FurqanType.label,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? Colors.white
                                      : (isDark
                                            ? Colors.white70
                                            : FurqanColors.inkMuted),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageSelector(bool isDark, bool isArabic) {
    const activeColor = Color(0xFFEAB308); // Yellow/Gold for language
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: activeColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.language_rounded,
            color: activeColor,
            size: 20,
          ),
        ),
        title: Text(
          'settings_language'.tr(),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: FurqanType.body,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            color: isDark ? Colors.blueGrey[100] : Colors.blueGrey[800],
          ),
        ),
        trailing: _buildTwoStateLanguageSwitch(isDark, isArabic),
      ),
    );
  }

  Widget _buildTwoStateLanguageSwitch(bool isDark, bool isArabic) {
    const activeColor = FurqanColors.emeraldBright;

    return GestureDetector(
      onTap: () {
        context.read<LocaleCubit>().toggleLocale(context);
      },
      child: Container(
        height: 44,
        width: 140,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.grey.shade300,
          ),
        ),
        child: Stack(
          children: [
            // Sliding Indicator
            AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              alignment: isArabic
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                width: 70, // Half of 140
                height: double.infinity,
                margin: const EdgeInsets.all(FurqanSpace.xxs),
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),

            // Labels
            Row(
              textDirection: ui.TextDirection.ltr,
              children: [
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: FurqanType.label,
                        fontWeight: FontWeight.w600,
                        color: !isArabic
                            ? Colors.white
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                      child: const Text('English'),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: FurqanType.label,
                        fontWeight: FontWeight.w600,
                        fontFamily: FurqanType.arabicFamily,
                        color: isArabic
                            ? Colors.white
                            : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                      child: const Text('العربية'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
