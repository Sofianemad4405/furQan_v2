
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/presentation/widgets/reciter_selection_sheet.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;

void showReadingPreferences(
  BuildContext context,
  bool isDark, {
  required Prefs prefs,
  required VoidCallback onReciterChanged,
  required VoidCallback onPreferencesChanged,
}) {
  final responsive = Responsive(context);
  final isLandscape =
      MediaQuery.of(context).orientation == Orientation.landscape;

  // Fixed sizes for landscape to prevent scaling up
  final double padding = isLandscape ? 24.0 : responsive.sp(24);
  final double titleSize = isLandscape ? 18.0 : responsive.fontSize(20);
  final double iconContainerSize = isLandscape ? 40.0 : responsive.sp(40);
  final double iconSize = isLandscape ? 20.0 : responsive.iconSize(20);
  final double fontSizeMain = isLandscape ? 14.0 : responsive.fontSize(14);
  final double fontSizeSub = isLandscape ? 12.0 : responsive.fontSize(12);

  showModalBottomSheet(
    context: context,
    backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    isScrollControlled: true,
    builder: (sheetContext) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isLandscape ? 600 : double.infinity,
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            // 1. Reciter Card Component
            final reciterWidget = BlocBuilder<ReadingCubit, ReadingState>(
              // Only rebuild when reciter changes
              buildWhen: (previous, current) =>
                  previous.currentReciterId != current.currentReciterId,
              builder: (context, state) {
                final currentReciter = state.currentReciter;
                final isArabic = context.locale.languageCode == 'ar';
                return GestureDetector(
                  onTap: () async {
                    final reader = context.read<ReadingCubit>();
                    final navigator = Navigator.of(sheetContext);
                    final reciter = await showReciterSelectionSheet(context);
                    if (reciter != null && context.mounted) {
                      reader.setReciter(reciter.id);
                      navigator.pop();
                      onReciterChanged();
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isLandscape ? 16 : responsive.sp(16),
                      vertical: isLandscape ? 12 : responsive.sp(12),
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: iconContainerSize,
                          height: iconContainerSize,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF059669,
                            ).withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.headphones_outlined,
                            color: const Color(0xFF059669),
                            size: iconSize,
                          ),
                        ),
                        SizedBox(width: isLandscape ? 16 : responsive.sp(16)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'reading_select_reciter'.tr(),
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: fontSizeMain,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isArabic
                                    ? (currentReciter?.nameAr ?? 'Unknown')
                                    : (currentReciter?.nameEn ?? 'Unknown'),
                                style: TextStyle(
                                  fontSize: fontSizeSub,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: isLandscape ? 14 : responsive.iconSize(14),
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );

            // 2. Switches List Component (Translation removed - now on ayah card)
            final switchesList = [
              _buildPreferenceSwitch(
                icon: Icons.abc_rounded,
                title: 'settings_show_transliteration'.tr(),
                value: prefs.showTransliteration,
                isDark: isDark,
                responsive: responsive,
                isLandscape: isLandscape,
                onChanged: (val) {
                  prefs.saveShowTransliteration(val);
                  setSheetState(() {});
                  context.read<SettingsCubit>().updatePreferences(
                    showTransliteration: val,
                  );
                  onPreferencesChanged();
                },
              ),
              SizedBox(height: isLandscape ? 10 : responsive.sp(12)),
              _buildPreferenceSwitch(
                icon: Icons.skip_next_rounded,
                title: 'settings_auto_play'.tr(),
                value: prefs.autoPlay,
                isDark: isDark,
                responsive: responsive,
                isLandscape: isLandscape,
                onChanged: (val) {
                  prefs.saveAutoPlay(val);
                  setSheetState(() {});
                  context.read<SettingsCubit>().updatePreferences(
                    autoPlay: val,
                  );
                },
              ),
            ];

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  padding,
                  isLandscape ? 12 : 8,
                  padding,
                  padding + (isLandscape ? 0 : 16),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag Handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white24 : Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        'common_settings'.tr(),
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      SizedBox(height: isLandscape ? 12 : responsive.sp(20)),

                      if (isLandscape)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: reciterWidget),
                            const SizedBox(width: 16),
                            Expanded(child: Column(children: switchesList)),
                          ],
                        )
                      else
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            reciterWidget,
                            SizedBox(height: responsive.sp(12)),
                            ...switchesList,
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

Widget _buildPreferenceSwitch({
  required IconData icon,
  required String title,
  required bool value,
  required bool isDark,
  required Responsive responsive,
  required ValueChanged<bool> onChanged,
  bool isLandscape = false,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: isLandscape ? 16 : responsive.sp(16),
      vertical: isLandscape ? 8 : responsive.sp(8),
    ),
    decoration: BoxDecoration(
      color: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.grey.shade100,
      borderRadius: BorderRadius.circular(
        isLandscape ? 12 : responsive.radius(12),
      ),
    ),
    child: Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF059669),
          size: isLandscape ? 24 : responsive.iconSize(24),
        ),
        SizedBox(width: isLandscape ? 16 : responsive.sp(16)),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: isLandscape ? 14 : responsive.fontSize(14),
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: const Color(0xFF059669),
        ),
      ],
    ),
  );
}
