import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/discover/presentation/screens/topics_browsing_screen.dart';

class DiscoverLandingScreen extends StatelessWidget {
  const DiscoverLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(responsive.sp(24)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Icon/Illustration
              Container(
                width: responsive.sp(120),
                height: responsive.sp(120),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.explore_rounded,
                  size: responsive.sp(60),
                  color: const Color(0xFF10B981),
                ),
              ),
              SizedBox(height: responsive.sp(40)),
              // Title
              Text(
                'discover_title'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: responsive.fontSize(28),
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              SizedBox(height: responsive.sp(16)),
              // Subtitle
              Text(
                'discover_subtitle'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: responsive.fontSize(16),
                  height: 1.6,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const Spacer(),
              // CTA Button
              SizedBox(
                width: double.infinity,
                height: responsive.sp(56),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TopicsBrowsingScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        responsive.radius(16),
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'discover_cta'.tr(),
                    style: TextStyle(
                      fontSize: responsive.fontSize(18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: responsive.sp(20)),
            ],
          ),
        ),
      ),
    );
  }
}
