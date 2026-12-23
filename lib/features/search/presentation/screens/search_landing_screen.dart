import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/search/presentation/screens/search_screen.dart';
import 'package:furqan/features/discover/presentation/screens/discover_screen.dart';

class SearchLandingScreen extends StatelessWidget {
  const SearchLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;
    final isArabic = context.locale.languageCode == 'ar';

    // Consistent icon sizing
    final iconContainerSize = isLandscape
        ? (MediaQuery.of(context).size.height * 0.35).clamp(80.0, 120.0)
        : responsive.sp(130).clamp(100.0, 150.0);
    final iconSize = iconContainerSize * 0.4;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (isLandscape) {
              return _buildLandscapeLayout(
                context,
                isDark,
                isArabic,
                responsive,
                iconContainerSize,
                iconSize,
              );
            }
            return _buildPortraitLayout(
              context,
              isDark,
              isArabic,
              responsive,
              iconContainerSize,
              iconSize,
            );
          },
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    bool isDark,
    bool isArabic,
    Responsive responsive,
    double iconContainerSize,
    double iconSize,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(24),
        vertical: responsive.sp(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: responsive.sp(24)),
          _buildHeroIcon(isDark, iconContainerSize, iconSize),
          SizedBox(height: responsive.sp(32)),
          _buildTitle(isDark, isArabic, responsive, TextAlign.center),
          SizedBox(height: responsive.sp(12)),
          _buildSubtitle(isDark, isArabic, responsive, TextAlign.center),
          SizedBox(height: responsive.sp(32)),
          Center(child: _buildActionButtons(context, isArabic, responsive)),
          SizedBox(height: responsive.sp(32)),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    bool isDark,
    bool isArabic,
    Responsive responsive,
    double iconContainerSize,
    double iconSize,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left side: Icon
            Expanded(
              flex: 4,
              child: Center(
                child: _buildHeroIcon(isDark, iconContainerSize, iconSize),
              ),
            ),
            const SizedBox(width: FurqanSpace.xxl),
            // Right side: Text and button
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(isDark, isArabic, responsive, TextAlign.center),
                  const SizedBox(height: FurqanSpace.md),
                  _buildSubtitle(
                    isDark,
                    isArabic,
                    responsive,
                    TextAlign.center,
                  ),
                  const SizedBox(height: FurqanSpace.xl),
                  Center(
                    child: _buildActionButtons(context, isArabic, responsive),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroIcon(bool isDark, double containerSize, double iconSize) {
    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  FurqanColors.emerald.withValues(alpha: 0.2),
                  Colors.transparent,
                ]
              : [
                  FurqanColors.emeraldBright.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
        ),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : FurqanColors.emeraldBright.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: FurqanColors.emeraldBright.withValues(alpha: 0.2),
            blurRadius: containerSize * 0.3,
            spreadRadius: containerSize * 0.05,
          ),
        ],
      ),
      child: Icon(
        Icons.search_rounded,
        size: iconSize,
        color: isDark ? const Color(0xFF34D399) : FurqanColors.emerald,
      ),
    );
  }

  Widget _buildTitle(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    TextAlign align,
  ) {
    return Text(
      'search_landing_title'.tr(),
      textAlign: align,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: responsive.fontSize(24),
        height: 1.2,
        fontWeight: FontWeight.bold,
        fontFamily: isArabic ? FurqanType.arabicFamily : null,
        color: isDark ? Colors.white : FurqanColors.nightRaised,
      ),
    );
  }

  Widget _buildSubtitle(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    TextAlign align,
  ) {
    return Text(
      'search_landing_subtitle'.tr(),
      textAlign: align,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: responsive.fontSize(13),
        // height: 1.5,
        fontFamily: isArabic ? FurqanType.arabicFamily : null,
        color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[600],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    bool isArabic,
    Responsive responsive,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildModernButton(
          context: context,
          label: 'search_mode_title'.tr(),
          icon: FlutterIslamicIcons.quran,
          gradientColors: const [FurqanColors.emerald, FurqanColors.emeraldBright],
          isArabic: isArabic,
          onPressed: () {
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (context) => context.read<SearchCubit Function()>()(),
                  child: const SearchScreen(),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: FurqanSpace.lg),
        _buildModernButton(
          context: context,
          label: 'topics_mode_title'.tr(),
          icon: FlutterIslamicIcons.mosque,
          gradientColors: const [Color(0xFF6366F1), Color(0xFF818CF8)],
          isArabic: isArabic,
          onPressed: () {
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(builder: (context) => const DiscoverScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildModernButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onPressed,
    required bool isArabic,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 320),
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(FurqanRadius.lg),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 22),
                const SizedBox(width: FurqanSpace.md),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
