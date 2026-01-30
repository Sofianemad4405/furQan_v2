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
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final isLandscape = responsive.isLandscape;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.sp(24),
              vertical: responsive.sp(16),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: responsive.sp(isLandscape ? 800 : 400),
              ),
              child: isLandscape
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left Side: Illustration
                        Expanded(
                          flex: 1,
                          child: _buildIllustration(responsive),
                        ),
                        SizedBox(width: responsive.sp(48)),
                        // Right Side: Content
                        Expanded(
                          flex: 1,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: isArabic
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              _buildTitle(
                                responsive,
                                isDark,
                                isArabic,
                                isLandscape,
                              ),
                              SizedBox(height: responsive.sp(12)),
                              _buildSubtitle(
                                responsive,
                                isDark,
                                isArabic,
                                isLandscape,
                              ),
                              SizedBox(height: responsive.sp(32)),
                              _buildCTA(
                                context,
                                responsive,
                                isArabic,
                                isLandscape,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildIllustration(responsive),
                        SizedBox(height: responsive.sp(32)),
                        _buildTitle(responsive, isDark, isArabic, isLandscape),
                        SizedBox(height: responsive.sp(12)),
                        _buildSubtitle(
                          responsive,
                          isDark,
                          isArabic,
                          isLandscape,
                        ),
                        SizedBox(height: responsive.sp(32)),
                        _buildCTA(context, responsive, isArabic, isLandscape),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration(Responsive responsive) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer soft glow circle
        Container(
          width: responsive.sp(200),
          height: responsive.sp(200),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF10B981).withValues(alpha: 0.05),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
        ),
        // Middle border circle
        Container(
          width: responsive.sp(170),
          height: responsive.sp(170),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.15),
              width: 2,
            ),
          ),
        ),
        // Inner background circle with Lottie
        Container(
          width: responsive.sp(140),
          height: responsive.sp(140),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF10B981).withValues(alpha: 0.1),
          ),
          child: Center(
            child: LottieBuilder.asset(
              'assets/lottie/Quran.json',
              width: responsive.sp(100),
              height: responsive.sp(100),
              repeat: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitle(
    Responsive responsive,
    bool isDark,
    bool isArabic,
    bool isLandscape,
  ) {
    return Text(
      'search_landing_title'.tr(),
      textAlign: isLandscape
          ? (isArabic ? TextAlign.right : TextAlign.left)
          : TextAlign.center,
      style: TextStyle(
        fontSize: responsive.fontSize(24),
        fontWeight: FontWeight.bold,
        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
        color: isDark ? Colors.white : const Color(0xFF0F172A),
      ),
    );
  }

  Widget _buildSubtitle(
    Responsive responsive,
    bool isDark,
    bool isArabic,
    bool isLandscape,
  ) {
    return Text(
      'search_landing_subtitle'.tr(),
      textAlign: isLandscape
          ? (isArabic ? TextAlign.right : TextAlign.left)
          : TextAlign.center,
      style: TextStyle(
        fontSize: responsive.fontSize(14),
        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
        color: isDark ? Colors.white70 : Colors.black54,
        height: 1.4,
      ),
    );
  }

  Widget _buildCTA(
    BuildContext context,
    Responsive responsive,
    bool isArabic,
    bool isLandscape,
  ) {
    return SizedBox(
      width: isLandscape ? responsive.sp(200) : double.infinity,
      height: responsive.sp(48),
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
          backgroundColor: const Color(0xFF10B981),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(responsive.radius(12)),
          ),
          elevation: 2,
          shadowColor: const Color(0xFF10B981).withValues(alpha: 0.3),
        ),
        child: Text(
          'search_cta'.tr(),
          style: TextStyle(
            fontSize: responsive.fontSize(16),
            fontWeight: FontWeight.bold,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
          ),
        ),
      ),
    );
  }
}
