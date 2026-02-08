import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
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
          Center(child: _buildCTAButton(context, isArabic, responsive)),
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
            const SizedBox(width: 32),
            // Right side: Text and button
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(isDark, isArabic, responsive, TextAlign.center),
                  const SizedBox(height: 12),
                  _buildSubtitle(
                    isDark,
                    isArabic,
                    responsive,
                    TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Center(child: _buildCTAButton(context, isArabic, responsive)),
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
                  const Color(0xFF059669).withValues(alpha: 0.2),
                  Colors.transparent,
                ]
              : [
                  const Color(0xFF10B981).withValues(alpha: 0.2),
                  Colors.transparent,
                ],
        ),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : const Color(0xFF10B981).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.2),
            blurRadius: containerSize * 0.3,
            spreadRadius: containerSize * 0.05,
          ),
        ],
      ),
      child: Icon(
        Icons.search_rounded,
        size: iconSize,
        color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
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
        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
        color: isDark ? Colors.white : const Color(0xFF1E293B),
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
        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
        color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[600],
      ),
    );
  }

  Widget _buildCTAButton(
    BuildContext context,
    bool isArabic,
    Responsive responsive,
  ) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: () => _showSearchModeSelection(context, isArabic),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF059669),
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: const Color(0xFF059669).withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'search_cta'.tr(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
          ),
        ),
      ),
    );
  }

  void _showSearchModeSelection(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1E293B)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'select_browse_mode'.tr(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
              const SizedBox(height: 24),
              _buildModeOption(
                context: context,
                icon: Icons.search_rounded,
                title: 'search_mode_title'.tr(),
                subtitle: 'search_mode_subtitle'.tr(),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (context) => BlocProvider(
                        create: (_) => sl<SearchCubit>(),
                        child: const SearchScreen(),
                      ),
                    ),
                  );
                },
                isArabic: isArabic,
              ),
              const SizedBox(height: 16),
              _buildModeOption(
                context: context,
                icon: Icons.topic_rounded,
                title: 'topics_mode_title'.tr(),
                subtitle: 'topics_mode_subtitle'.tr(),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (context) => const DiscoverScreen(),
                    ),
                  );
                },
                isArabic: isArabic,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isArabic,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF059669).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF059669), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : Colors.grey[600],
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isArabic
                  ? Icons.arrow_back_ios_new_rounded
                  : Icons.arrow_forward_ios_rounded,
              size: 16,
              color: isDark ? Colors.white30 : Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}
