import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({
    super.key,
    required this.activeIndex,
    required this.onSelect,
  });
  final int activeIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = isDark ? Colors.white : FurqanColors.night;
    final isLandscape = responsive.isLandscape;
    final titleSize = isLandscape ? 20.0 : responsive.fontSize(28);
    final topPadding = isLandscape ? 12.0 : responsive.sp(24);
    final bottomSpacing = isLandscape ? 12.0 : responsive.sp(24);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: topPadding),
        // Title
        Text(
          'settings_title'.tr(),
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w900,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            color: textColor,
            letterSpacing: isArabic ? 0 : 0.5,
          ),
        ),
        SizedBox(height: isLandscape ? 12 : responsive.sp(24)),

        // Glassmorphic Premium Tab Bar
        LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = (constraints.maxWidth - 12) / 3;

            return Container(
              height: isLandscape ? 40 : 54,
              padding: const EdgeInsets.all(6),

              decoration: BoxDecoration(
                color: isDark
                    ? FurqanColors.night.withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.all(
                  Radius.circular(isLandscape ? 20 : 27),
                ),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.05),
                ),
                boxShadow: [
                  if (!isDark)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Stack(
                children: [
                  // Animated sliding background
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.fastOutSlowIn,
                    left: isArabic ? null : activeIndex * tabWidth,
                    right: isArabic ? activeIndex * tabWidth : null,
                    width: tabWidth,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: FurqanColors.emeraldBright,
                        borderRadius: BorderRadius.circular(FurqanRadius.md),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Tab Buttons overlay
                  Row(
                    children: [
                      _buildPremiumTabBtn(
                        'settings_tabs_general'.tr(),
                        0,
                        activeIndex,
                        isArabic,
                        isDark,
                        isLandscape,
                      ),
                      _buildPremiumTabBtn(
                        'settings_tabs_bookmarks'.tr(),
                        1,
                        activeIndex,
                        isArabic,
                        isDark,
                        isLandscape,
                      ),
                      _buildPremiumTabBtn(
                        'settings_tabs_downloaded'.tr(),
                        2,
                        activeIndex,
                        isArabic,
                        isDark,
                        isLandscape,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        SizedBox(height: bottomSpacing),
      ],
    );
  }

  Widget _buildPremiumTabBtn(
    String label,
    int index,
    int activeIndex,
    bool isArabic,
    bool isDark,
    bool isLandscape,
  ) {
    final isActive = index == activeIndex;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(index),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: isLandscape ? 12.0 : 14.0,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              fontFamily: isArabic ? FurqanType.arabicFamily : null,
              color: isActive
                  ? Colors.white
                  : (isDark ? Colors.blueGrey[300] : Colors.blueGrey[600]),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1),
            ),
          ),
        ),
      ),
    );
  }
}
