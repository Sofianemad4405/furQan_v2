import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/search/presentation/screens/search_screen.dart';
import 'package:lottie/lottie.dart';

class SearchLandingScreen extends StatelessWidget {
  const SearchLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    // Constrain icon size based on screen height in landscape
    final iconContainerSize = isLandscape
        ? (MediaQuery.of(context).size.height * 0.3).clamp(80.0, 120.0)
        : responsive.sp(140).clamp(100.0, 160.0);
    final iconSize = iconContainerSize * 0.7;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: isLandscape
            ? _buildLandscapeLayout(
                isDark,
                responsive,
                iconContainerSize,
                iconSize,
              )
            : _buildPortraitLayout(
                isDark,
                responsive,
                iconContainerSize,
                iconSize,
              ),
      ),
    );
  }

  Widget _buildPortraitLayout(
    bool isDark,
    Responsive responsive,
    double iconContainerSize,
    double iconSize,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(responsive.sp(24)),
      child: Column(
        children: [
          SizedBox(height: responsive.sp(24)),
          _buildHeroIcon(isDark, responsive, iconContainerSize, iconSize),
          SizedBox(height: responsive.sp(32)),
          _buildTitle(isDark, responsive),
          SizedBox(height: responsive.sp(12)),
          _buildSubtitle(isDark, responsive),
          SizedBox(height: responsive.sp(32)),
          Builder(
            builder: (context) => _buildCTAButton(context, responsive, 45),
          ),
          SizedBox(height: responsive.sp(32)),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(
    bool isDark,
    Responsive responsive,
    double iconContainerSize,
    double iconSize,
  ) {
    return Builder(
      builder: (context) {
        final isArabic = context.locale.languageCode == 'ar';

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.sp(24),
            vertical: responsive.sp(12),
          ),
          child: Row(
            children: [
              // Left side: Icon
              Expanded(
                flex: 1,
                child: Center(
                  child: _buildHeroIcon(
                    isDark,
                    responsive,
                    iconContainerSize,
                    iconSize,
                  ),
                ),
              ),
              SizedBox(width: responsive.sp(48)),
              // Right side: Text and button
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: isArabic
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    _buildTitle(
                      isDark,
                      responsive,
                      align: isArabic ? TextAlign.right : TextAlign.left,
                    ),
                    SizedBox(height: responsive.sp(12)),
                    _buildSubtitle(
                      isDark,
                      responsive,
                      align: isArabic ? TextAlign.right : TextAlign.left,
                    ),
                    SizedBox(height: responsive.sp(32)),
                    _buildCTAButton(context, responsive, 48),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroIcon(
    bool isDark,
    Responsive responsive,
    double containerSize,
    double iconSize,
  ) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer soft glow circle
        Container(
          width: containerSize * 1.4,
          height: containerSize * 1.4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF10B981).withValues(alpha: 0.05),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                blurRadius: containerSize * 0.3,
                spreadRadius: containerSize * 0.05,
              ),
            ],
          ),
        ),
        // Middle border circle
        Container(
          width: containerSize * 1.2,
          height: containerSize * 1.2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.15),
              width: 2,
            ),
          ),
        ),
        // Inner background circle with Icon
        Container(
          width: containerSize,
          height: containerSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF10B981).withValues(alpha: 0.1),
          ),
          child: Center(
            child: Lottie.asset(
              'assets/lottie/Quran.json',
              width: iconSize,
              height: iconSize,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitle(
    bool isDark,
    Responsive responsive, {
    TextAlign align = TextAlign.center,
  }) {
    return Builder(
      builder: (context) {
        final isArabic = context.locale.languageCode == 'ar';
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
      },
    );
  }

  Widget _buildSubtitle(
    bool isDark,
    Responsive responsive, {
    TextAlign align = TextAlign.center,
  }) {
    return Builder(
      builder: (context) {
        final isArabic = context.locale.languageCode == 'ar';
        return Text(
          'search_landing_subtitle'.tr(),
          textAlign: align,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: responsive.fontSize(13),
            height: 1.5,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
            color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[600],
          ),
        );
      },
    );
  }

  Widget _buildCTAButton(
    BuildContext context,
    Responsive responsive,
    double height,
  ) {
    final isArabic = context.locale.languageCode == 'ar';

    return SizedBox(
      height: responsive.sp(height),
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (_) => sl<SearchCubit>(),
                child: const SearchScreen(),
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF059669),
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: const Color(0xFF059669).withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(responsive.radius(8)),
          ),
        ),
        child: Text(
          'search_cta'.tr(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: responsive.fontSize(14),
            fontWeight: FontWeight.bold,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
          ),
        ),
      ),
    );
  }
}
