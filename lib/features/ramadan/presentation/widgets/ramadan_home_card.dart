import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/ramadan/data/datasources/ramadan_local_data_source.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_cubit.dart';
import 'package:furqan/features/ramadan/presentation/screens/ramadan_page.dart';

/// A spiritual Ramadan card for the Home screen.
/// Uses the app's emerald palette with a unique Ramadan gold accent.
class RamadanHomeCard extends StatelessWidget {
  final bool isDark;

  const RamadanHomeCard({super.key, required this.isDark});

  // Gold accent consistent with app's AnimatedBackground gold (#D4AF37)
  static const Color _gold = Color(0xFFD4AF37);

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
                ? [const Color(0xFF064E3B), const Color(0xFF0F172A)]
                : [EmeraldColors.emerald600, EmeraldColors.emerald800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : EmeraldColors.emerald400.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: EmeraldColors.emerald700.withValues(alpha: isDark ? 0.25 : 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // ─── Subtle ornamental layer ───
              Positioned(
                right: isArabic ? null : -20,
                left: isArabic ? -20 : null,
                top: -10,
                child: Icon(
                  FlutterIslamicIcons.solidCrescentMoon,
                  size: 90,
                  color: _gold.withValues(alpha: 0.08),
                ),
              ),
              Positioned(
                left: isArabic ? null : 60,
                right: isArabic ? 60 : null,
                top: 12,
                child: Icon(
                  FlutterIslamicIcons.ramadan,
                  size: 14,
                  color: _gold.withValues(alpha: 0.15),
                ),
              ),
              Positioned(
                left: isArabic ? null : 95,
                right: isArabic ? 95 : null,
                top: 4,
                child: Icon(
                  FlutterIslamicIcons.lantern,
                  size: 10,
                  color: _gold.withValues(alpha: 0.1),
                ),
              ),
              Positioned(
                right: isArabic ? 0 : null,
                left: isArabic ? null : 0,
                bottom: -15,
                child: Icon(
                  FlutterIslamicIcons.solidMosque,
                  size: 70,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              Positioned(
                left: isArabic ? 16 : null,
                right: isArabic ? null : 16,
                top: 8,
                child: Icon(
                  FlutterIslamicIcons.lantern,
                  size: 28,
                  color: _gold.withValues(alpha: 0.18),
                ),
              ),

              // ─── Content ───
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Icon container
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _gold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _gold.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        FlutterIslamicIcons.solidCrescentMoon,
                        size: 24,
                        color: _gold.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isArabic ? 'رمضان المبارك' : 'Blessed Ramadan',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'IBM Plex Sans Arabic',
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isArabic
                                ? 'رحلة روحانية في رمضان'
                                : 'A spiritual journey in Ramadan',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.7),
                              fontFamily: 'IBM Plex Sans Arabic',
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Arrow
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isArabic
                            ? Icons.arrow_back_ios_new_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.7),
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
          create: (_) =>
              RamadanCubit(RamadanLocalDataSource())..loadCategories(),
          child: const RamadanPage(),
        ),
      ),
    );
  }
}
