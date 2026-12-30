import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/features/ramadan_admonition/presentation/cubit/admonition_cubit.dart';
import 'package:furqan/features/ramadan_admonition/presentation/screens/admonition_page.dart';

/// Hero home card that navigates to Ramadan Daily Admonitions.
/// Designed to be large, rich, and draw the user in immediately.
class AdmonitionHomeCard extends StatelessWidget {
  final bool isDark;

  const AdmonitionHomeCard({super.key, required this.isDark});

  // ─── Islamic palette ───
  static const Color _gold = FurqanColors.gold;
  static const Color _goldLight = Color(0xFFF5E6B8);
  static const Color _emerald = FurqanColors.emeraldInk;
  static const Color _emeraldMid = FurqanColors.emerald;
  static const Color _nightBlue = Color(0xFF1E3A5F);
  static const Color _nightDark = Color(0xFF0D1F35);

  // Light-mode warm cream palette
  static const Color _creamBg = Color(0xFFFFFBF2);
  static const Color _creamMid = Color(0xFFFFF5E0);
  static const Color _lightTextMain = Color(0xFF1E3A5F);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    // ── Palette switches by mode ──
    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_nightDark, Color(0xFF16305A), _nightDark],
            stops: [0.0, 0.5, 1.0],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_creamBg, _creamMid, _creamBg],
            stops: [0.0, 0.5, 1.0],
          );

    final borderColor = isDark
        ? _gold.withValues(alpha: 0.35)
        : _gold.withValues(alpha: 0.45);
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.45)
        : _gold.withValues(alpha: 0.2);
    final patternColor = isDark
        ? _gold.withValues(alpha: 0.05)
        : _emerald.withValues(alpha: 0.05);
    final moonColor = isDark
        ? _gold.withValues(alpha: 0.07)
        : _emerald.withValues(alpha: 0.06);
    final mosqueColor = isDark
        ? Colors.white.withValues(alpha: 0.03)
        : _nightBlue.withValues(alpha: 0.04);
    final shimmerColors = isDark
        ? [
            Colors.transparent,
            _gold.withValues(alpha: 0.5),
            _gold.withValues(alpha: 0.7),
            _gold.withValues(alpha: 0.5),
            Colors.transparent,
          ]
        : [
            Colors.transparent,
            _emerald.withValues(alpha: 0.4),
            _emerald.withValues(alpha: 0.6),
            _emerald.withValues(alpha: 0.4),
            Colors.transparent,
          ];

    final titleColor = isDark ? Colors.white : _lightTextMain;
    final subColor = isDark
        ? Colors.white.withValues(alpha: 0.6)
        : _nightBlue.withValues(alpha: 0.55);
    final badgeBg = isDark
        ? _gold.withValues(alpha: 0.15)
        : _emerald.withValues(alpha: 0.1);
    final badgeBorder = isDark
        ? _gold.withValues(alpha: 0.3)
        : _emerald.withValues(alpha: 0.25);
    final badgeTextColor = isDark ? _goldLight : _emerald;
    final iconBoxColors = isDark
        ? [_gold.withValues(alpha: 0.2), _emerald.withValues(alpha: 0.15)]
        : [_emerald.withValues(alpha: 0.15), _gold.withValues(alpha: 0.12)];
    final mainIconColor = isDark ? _goldLight : _emerald;
    final kaabaColor = isDark
        ? _gold.withValues(alpha: 0.4)
        : _emerald.withValues(alpha: 0.35);
    final lanternColor = isDark
        ? _gold.withValues(alpha: 0.14)
        : _emerald.withValues(alpha: 0.12);
    final calendarColor = isDark
        ? Colors.white.withValues(alpha: 0.4)
        : _nightBlue.withValues(alpha: 0.4);
    final daysTextColor = isDark
        ? Colors.white.withValues(alpha: 0.4)
        : _nightBlue.withValues(alpha: 0.4);

    return GestureDetector(
      onTap: () => _navigateToAdmonitions(context),
      child: Container(
        width: double.infinity,
        // No fixed height — let content size it, max ~195
        constraints: const BoxConstraints(minHeight: 160),
        decoration: BoxDecoration(
          gradient: bgGradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 24,
              spreadRadius: 2,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: _gold.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              // ─── Background: Custom geometric Islamic pattern ───
              Positioned.fill(
                child: CustomPaint(
                  painter: _CardPatternPainter(color: patternColor),
                ),
              ),
              // ─── Large crescent moon decoration ───
              Positioned(
                right: isArabic ? null : -22,
                left: isArabic ? -22 : null,
                top: -18,
                child: Icon(
                  FlutterIslamicIcons.solidCrescentMoon,
                  size: 140,
                  color: moonColor,
                ),
              ),
              // ─── Mosque silhouette at bottom ───
              Positioned(
                bottom: -12,
                left: 0,
                right: 0,
                child: Icon(
                  FlutterIslamicIcons.solidMosque,
                  size: 80,
                  color: mosqueColor,
                ),
              ),
              // ─── Lanterns ───
              Positioned(
                top: 14,
                right: isArabic ? null : 72,
                left: isArabic ? 72 : null,
                child: Icon(
                  FlutterIslamicIcons.solidLantern,
                  size: 26,
                  color: lanternColor,
                ),
              ),
              Positioned(
                top: 30,
                right: isArabic ? null : 50,
                left: isArabic ? 50 : null,
                child: Icon(
                  FlutterIslamicIcons.solidLantern,
                  size: 14,
                  color: lanternColor.withValues(alpha: 0.6),
                ),
              ),
              // ─── Shimmer top border ───
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: shimmerColors),
                  ),
                ),
              ),

              // ─── MAIN CONTENT ───
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Top badge row ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: badgeBorder, width: 0.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                FlutterIslamicIcons.ramadan,
                                size: 13,
                                color: isDark ? _gold : _emerald,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isArabic ? 'رمضان المبارك' : 'Blessed Ramadan',
                                style: TextStyle(
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : 'Ubuntu',
                                  fontSize: FurqanType.minimum,
                                  fontWeight: FontWeight.w600,
                                  color: badgeTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          FlutterIslamicIcons.kaaba,
                          size: 18,
                          color: kaabaColor,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // ── Icon + title row ──
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: iconBoxColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark
                                  ? _gold.withValues(alpha: 0.25)
                                  : _emerald.withValues(alpha: 0.25),
                              width: 0.8,
                            ),
                          ),
                          child: Icon(
                            FlutterIslamicIcons.solidQuran,
                            size: 30,
                            color: mainIconColor,
                          ),
                        ),
                        const SizedBox(width: FurqanSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isArabic
                                    ? 'مواعظ رمضان اليومية'
                                    : 'Daily Ramadan Admonitions',
                                style: TextStyle(
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : 'Ubuntu',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: FurqanSpace.xs),
                              Text(
                                isArabic
                                    ? 'آية • حديث صحيح • شرح • دعاء'
                                    : 'Verse • Hadith • Explanation • Duʿā',
                                style: TextStyle(
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : 'Ubuntu',
                                  fontSize: FurqanType.minimum,
                                  color: subColor,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // ── Feature pills ──
                    Row(
                      children: [
                        _pill(
                          FlutterIslamicIcons.solidPrayingPerson,
                          isArabic ? 'تزكية' : 'Tazkiyah',
                          isDark,
                        ),
                        const SizedBox(width: 6),
                        _pill(
                          FlutterIslamicIcons.solidTasbihHand,
                          isArabic ? 'دعاء' : 'Duʿā',
                          isDark,
                        ),
                        const SizedBox(width: 6),
                        _pill(
                          FlutterIslamicIcons.solidAllah,
                          isArabic ? 'إيمان' : 'Iman',
                          isDark,
                        ),
                        const Spacer(),
                        // ── CTA button ──
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [
                                      _emerald.withValues(alpha: 0.85),
                                      _emeraldMid,
                                    ]
                                  : [_emerald, _emeraldMid],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _gold.withValues(alpha: 0.3),
                              width: 0.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _emerald.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isArabic ? 'ابدأ الآن' : 'Read Now',
                                style: TextStyle(
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : 'Ubuntu',
                                  fontSize: FurqanType.minimum,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: FurqanSpace.xs),
                              Icon(
                                isArabic
                                    ? Icons.arrow_back_ios_new_rounded
                                    : Icons.arrow_forward_ios_rounded,
                                color: Colors.white,
                                size: 10,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: FurqanSpace.sm),

                    // ── 30 days label ──
                    Row(
                      children: [
                        Icon(
                          FlutterIslamicIcons.calendar,
                          size: 12,
                          color: calendarColor,
                        ),
                        const SizedBox(width: FurqanSpace.xs),
                        Text(
                          isArabic ? '٣٠ يوماً من الإيمان' : '30 Days of Faith',
                          style: TextStyle(
                            fontFamily: isArabic
                                ? FurqanType.arabicFamily
                                : 'Ubuntu',
                            fontSize: 10,
                            color: daysTextColor,
                          ),
                        ),
                      ],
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

  Widget _pill(IconData icon, String label, bool dark) {
    final pillBg = dark
        ? Colors.white.withValues(alpha: 0.08)
        : _emerald.withValues(alpha: 0.08);
    final pillBorder = dark
        ? Colors.white.withValues(alpha: 0.12)
        : _emerald.withValues(alpha: 0.18);
    final iconColor = dark ? _goldLight.withValues(alpha: 0.8) : _emerald;
    final textColor = dark ? Colors.white.withValues(alpha: 0.7) : _nightBlue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(FurqanRadius.md),
        border: Border.all(color: pillBorder, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: iconColor),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: FurqanType.arabicFamily,
              fontSize: 10,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToAdmonitions(BuildContext context) {
    final today = AdmonitionPage.todaysRamadanDay() ?? 1;

    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) => context.read<AdmonitionCubit Function()>()()
                ..loadAdmonitions(initialDay: today),
          child: AdmonitionPage(initialDay: today),
        ),
      ),
    );
  }
}

/// Subtle Islamic geometric pattern painter for the home card background
class _CardPatternPainter extends CustomPainter {
  final Color color;
  _CardPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    const step = 48.0;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        _drawStar(canvas, Offset(x, y), 10, paint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final a = (i * math.pi / 4) - (math.pi / 8);
      final ox = c.dx + r * math.cos(a);
      final oy = c.dy + r * math.sin(a);
      final ia = a + math.pi / 8;
      final ix = c.dx + r * 0.4 * math.cos(ia);
      final iy = c.dy + r * 0.4 * math.sin(ia);
      if (i == 0) {
        path.moveTo(ox, oy);
      } else {
        path.lineTo(ox, oy);
      }
      path.lineTo(ix, iy);
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
