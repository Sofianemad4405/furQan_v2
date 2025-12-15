import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:furqan/core/design/app_design_system.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/utils/constants_imgs.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';

enum TabType { home, reading, noorAi, stats, chat, settings }

class GlassBottomNavigation extends StatelessWidget {
  final TabType activeTab;
  final Function(TabType) onTabChange;
  final int currentIndex;

  const GlassBottomNavigation({
    super.key,
    required this.activeTab,
    required this.onTabChange,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    // Listen to locale changes to rebuild when language is changed
    context.watch<LocaleCubit>();
    final isDark = context.watch<ThemeCubit>().isDarkMood();
    final tabs = [
      {
        'id': TabType.home,
        'iconPath': ConstantsImgs.homeIcon,
        'label': 'navigation_home'.tr(),
      },
      {
        'id': TabType.reading,
        'iconPath': ConstantsImgs.readingIcon,
        'label': 'quran_reading'.tr(),
      },
      {
        'id': TabType.noorAi,
        'iconPath': ConstantsImgs.searchIcon,
        'label': 'Noor AI',
      },
      {
        'id': TabType.stats,
        'iconPath': ConstantsImgs.statsIcon,
        'label': 'navigation_stats'.tr(),
      },
      {
        'id': TabType.chat,
        'iconPath': ConstantsImgs.chatIcon,
        'label': 'navigation_chat'.tr(),
      },
      {
        'id': TabType.settings,
        'iconPath': ConstantsImgs.settingsIcon,
        'label': 'navigation_settings'.tr(),
      },
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: CustomContainer(
        color: isDark ? const Color(0x33000000) : const Color(0xB3FFFFFF),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: tabs.map((tab) {
              final isActive = activeTab == tab['id'];
              final isNoorAi = tab['id'] == TabType.noorAi;

              // Special rendering for Noor AI tab
              if (isNoorAi) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onTabChange(TabType.noorAi),
                    child: Center(
                      child: AvatarGlow(
                        glowColor: const Color(0xFF3B82F6),
                        glowCount: 9,
                        glowRadiusFactor: 0.3,
                        animate: isActive,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF3B82F6,
                                ).withValues(alpha: 0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              // Regular tabs
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTabChange(tab['id'] as TabType),
                  child: AnimatedContainer(
                    height: 65,
                    duration: const Duration(milliseconds: 100),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      color: isActive
                          ? QuranDesignSystem
                                .components
                                .bottomNavigation
                                .activeColor
                                .withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      // gradient: isActive
                      //     ? LinearGradient(
                      //         begin: Alignment.topLeft,
                      //         end: Alignment.bottomRight,
                      //         colors: [
                      //           const Color(
                      //             0xFF10B981,
                      //           ).withValues(alpha: 0.7),
                      //           const Color(
                      //             0xFF14B8A6,
                      //           ).withValues(alpha: 0.7),
                      //         ],
                      //       )
                      //     : null,
                      // boxShadow: isActive
                      //     ? [
                      //         BoxShadow(
                      //           color: const Color(
                      //             0xFF10B981,
                      //           ).withValues(alpha: 0.3),
                      //           blurRadius: 0.4,
                      //           offset: const Offset(0, 2),
                      //         ),
                      //       ]
                      //     : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              child: SvgPicture.asset(
                                height: 20,
                                width: 20,
                                tab['iconPath'] as String,
                                colorFilter: ColorFilter.mode(
                                  isActive
                                      ? QuranDesignSystem
                                            .components
                                            .bottomNavigation
                                            .activeColor
                                      : QuranDesignSystem
                                            .components
                                            .bottomNavigation
                                            .inactiveColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 300),
                              style: TextStyle(
                                fontFamily: context.locale.languageCode == 'ar'
                                    ? "IBM Plex Sans Arabic"
                                    : "Ubuntu",
                                fontSize: 9,
                                fontWeight: isActive
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isActive
                                    ? QuranDesignSystem
                                          .components
                                          .bottomNavigation
                                          .activeColor
                                    : isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              child: Text(tab['label'] as String),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
