import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

import 'package:furqan/features/ramadan/presentation/cubit/ramadan_cubit.dart';
import 'package:furqan/features/ramadan/presentation/screens/ramadan_page.dart';

/// A spiritual Ramadan card for the Home screen.
/// Uses the app's emerald palette with a unique Ramadan gold accent.
class RamadanHomeCard extends StatelessWidget {
  final bool isDark;

  const RamadanHomeCard({super.key, required this.isDark});

  // Gold accent consistent with app's AnimatedBackground gold (#D4AF37)
  static const Color _gold = FurqanColors.gold;
  static const Color _goldAr = Color.fromARGB(255, 255, 231, 150);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return GestureDetector(
      onTap: () => _navigateToRamadan(context),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    const Color(0xFF1E3A5F), // Deep blue
                    const Color(0xFF2D4A6F), // Softer blue
                  ]
                : [
                    const Color(0xFF6366F1), // Indigo 500
                    const Color(0xFF8B5CF6), // Purple 500
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(FurqanRadius.sm),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.3)
                  : const Color(0xFF6366F1).withValues(alpha: 0.25),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // ─── BACKGROUND PATTERN ───
              // Big Crescent
              Positioned(
                right: isArabic ? null : -30,
                left: isArabic ? -30 : null,
                top: -20,
                child: Icon(
                  FlutterIslamicIcons.crescentMoon,
                  size: 140,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              // Mosque Silhouette at bottom
              const Positioned(
                left: 0,
                right: 0,
                bottom: -20,
                child: Opacity(
                  opacity: 0.01,
                  child: Icon(
                    FlutterIslamicIcons.mosque,
                    size: 100,
                    color: Colors.white,
                  ),
                ),
              ),
              // Star/Lantern accents
              Positioned(
                top: 20,
                right: isArabic ? null : 60,
                left: isArabic ? 60 : null,
                child: Icon(
                  FlutterIslamicIcons.lantern,
                  size: 24,
                  color: isArabic
                      ? _goldAr.withValues(alpha: 0.2)
                      : _gold.withValues(alpha: 0.2),
                ),
              ),

              // ─── CONTENT ───
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                FlutterIslamicIcons.lantern,
                                size: 18,
                                color: isArabic ? _goldAr : _gold,
                              ),
                              const SizedBox(width: FurqanSpace.sm),
                              Text(
                                isArabic ? 'رمضان المبارك' : 'Ramadan Kareem',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isArabic ? _goldAr : _gold,
                                  fontFamily: FurqanType.arabicFamily,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: FurqanSpace.sm),
                          Text(
                            isArabic
                                ? 'ابدأ أيام رمضان بالذكر والقرآن'
                                : 'Start Ramadan with Quran and Azkar',
                            style: const TextStyle(
                              fontSize: FurqanType.stat,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: FurqanType.arabicFamily,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.xs),
                          Text(
                            isArabic
                                ? 'محتوى يساعدك على التقرب إلى الله في رمضان'
                                : 'Content to inspire your Ramadan moments',
                            style: TextStyle(
                              fontSize: FurqanType.label,
                              color: Colors.white.withValues(alpha: 0.7),
                              fontFamily: FurqanType.arabicFamily,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Arrow Button
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToRamadan(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) => context.read<RamadanCubit Function()>()()..loadCategories(),
          child: const RamadanPage(),
        ),
      ),
    );
  }
}
