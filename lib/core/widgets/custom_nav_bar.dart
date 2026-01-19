import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:furqan/core/design/app_design_system.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/utils/constants_imgs.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';

enum TabType { home, reading, search, stats, settings }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isSmallScreen = responsive.screenWidth < 360;
    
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
        'id': TabType.search,
        'iconPath': ConstantsImgs.searchIcon,
        'label': 'common_search'.tr(),
      },
      {
        'id': TabType.stats,
        'iconPath': ConstantsImgs.statsIcon,
        'label': 'navigation_stats'.tr(),
      },
      {
        'id': TabType.settings,
        'iconPath': ConstantsImgs.settingsIcon,
        'label': 'navigation_settings'.tr(),
      },
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(responsive.radius(20)),
      child: CustomContainer(
        color: isDark ? const Color(0x33000000) : const Color(0xB3FFFFFF),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.sp(isSmallScreen ? 8 : 16),
            vertical: responsive.sp(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: tabs.map((tab) {
              final isActive = activeTab == tab['id'];

              // Regular tabs
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTabChange(tab['id'] as TabType),
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: responsive.sp(55),
                      maxHeight: responsive.sp(70),
                    ),
                    color: Colors.transparent,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: responsive.sp(6),
                        horizontal: responsive.sp(2),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              child: SvgPicture.asset(
                                height: responsive.iconSize(isSmallScreen ? 18 : 20),
                                width: responsive.iconSize(isSmallScreen ? 18 : 20),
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
                            SizedBox(height: responsive.sp(4)),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 300),
                              style: TextStyle(
                                fontFamily: context.locale.languageCode == 'ar'
                                    ? "IBM Plex Sans Arabic"
                                    : "Ubuntu",
                                fontSize: responsive.fontSize(isSmallScreen ? 8 : 9),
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
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tab['label'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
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
