import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/foundation.dart';
import '../prayer_list_item.dart';
import '../prayer_time_label.dart';

class PrayerSummary extends StatelessWidget {
  const PrayerSummary({
    super.key,
    required this.animation,
    required this.countdown,
    required this.nextPrayer,
    required this.target,
  });
  final Animation<double> animation;
  final ValueListenable<String> countdown;
  final PrayerListItem nextPrayer;
  final DateTime target;
  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape = responsive.isLandscape;

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: animation,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    FurqanColors.emeraldDeep,
                    const Color(0xFF065F46),
                    FurqanColors.emeraldInk,
                  ]
                : [
                    FurqanColors.emerald,
                    FurqanColors.emeraldBright,
                    const Color(0xFF34D399),
                  ],
          ),
          borderRadius: BorderRadius.circular(responsive.radius(24)),
          border: Border.all(
            color: isDark
                ? FurqanColors.gold.withValues(alpha: 0.3)
                : FurqanColors.gold.withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: FurqanColors.emeraldBright.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(responsive.radius(24)),
          child: Stack(
            children: [
              // Decorative backgrounds - Scaled down for landscape
              Positioned(
                top: -30,
                right: -30,
                child: Opacity(
                  opacity: 0.1,
                  child: Container(
                    width: isLandscape ? 80 : responsive.sp(120),
                    height: isLandscape ? 80 : responsive.sp(120),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
              // Positioned(
              //   bottom: -40,
              //   left: -40,
              //   child: Opacity(
              //     opacity: 0.08,
              //     child: Container(
              //       width: isLandscape ? 100 : responsive.sp(140),
              //       height: isLandscape ? 100 : responsive.sp(140),
              //       decoration: BoxDecoration(
              //         shape: BoxShape.circle,
              //         border: Border.all(color: Colors.white, width: 2),
              //       ),
              //     ),
              //   ),
              // ),
              // Stars
              Positioned(
                top: 20,
                left: 20,
                child: Icon(
                  FlutterIslamicIcons.crescentMoon,
                  color: FurqanColors.gold.withValues(alpha: 0.6),
                  size: isLandscape ? 12 : responsive.iconSize(16),
                ),
              ),

              // Main content
              Center(
                child: Padding(
                  padding: EdgeInsets.all(
                    // Much smaller padding in landscape
                    isLandscape ? 16 : responsive.sp(24),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: isLandscape ? 4 : responsive.sp(16)),
                      // Mosque icon
                      Container(
                        padding: EdgeInsets.all(
                          isLandscape ? 10 : responsive.sp(16),
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                          border: Border.all(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                        child: SvgPicture.asset(
                          "assets/svgs/mosque-svgrepo-com.svg",
                          // Smaller icon in landscape
                          height: isLandscape ? 28 : responsive.sp(40),
                          width: isLandscape ? 28 : responsive.sp(40),
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      SizedBox(height: isLandscape ? 8 : responsive.sp(16)),

                      // "Next Prayer" label
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 10 : responsive.sp(16),
                          vertical: isLandscape ? 4 : responsive.sp(6),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            responsive.radius(20),
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'prayer_next'.tr().toUpperCase(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: isLandscape ? 9 : responsive.fontSize(11),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      SizedBox(height: isLandscape ? 8 : responsive.sp(12)),

                      // Prayer name
                      Text(
                        nextPrayer.name,
                        style: TextStyle(
                          color: Colors.white,
                          // Drastically reduced font size for landscape
                          fontSize: isLandscape ? 20 : responsive.fontSize(28),
                          fontWeight: FontWeight.bold,
                          fontFamily: FurqanType.arabicFamily,
                        ),
                      ),
                      SizedBox(height: isLandscape ? 4 : responsive.sp(8)),

                      // Time display
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                prayerTimeLabel(
                                  context,
                                  "${target.hour}:${target.minute.toString().padLeft(2, '0')}",
                                ),
                                style: TextStyle(
                                  color: Colors.white,
                                  // Smaller time font
                                  fontSize: isLandscape
                                      ? 22
                                      : responsive.fontSize(28),
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isLandscape ? 8 : responsive.sp(12)),

                      // Countdown badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 12 : responsive.sp(16),
                          vertical: isLandscape ? 4 : responsive.sp(8),
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              FurqanColors.gold.withValues(alpha: 0.3),
                              FurqanColors.gold.withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            responsive.radius(30),
                          ),
                          border: Border.all(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              FlutterIslamicIcons.ramadan,
                              color: FurqanColors.gold,
                              size: isLandscape ? 12 : responsive.iconSize(16),
                            ),
                            SizedBox(width: responsive.sp(6)),
                            Flexible(
                              child: ValueListenableBuilder<String>(
                                valueListenable: countdown,
                                builder: (context, remaining, _) => Text(
                                  '${'prayer_in'.tr()} $remaining',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isLandscape
                                        ? 10
                                        : responsive.fontSize(12),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Spiritual hadith - only show in portrait
                      if (!isLandscape) ...[
                        SizedBox(height: responsive.sp(16)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.sp(16),
                            vertical: responsive.sp(12),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              responsive.radius(16),
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                FlutterIslamicIcons.quran,
                                color: const Color(
                                  0xFFD4AF37,
                                ).withValues(alpha: 0.8),
                                size: responsive.iconSize(20),
                              ),
                              SizedBox(width: responsive.sp(8)),
                              Expanded(
                                child: Text(
                                  // Show Friday hadith if it's Friday and next prayer is Dhuhr/Jumuah
                                  (DateTime.now().weekday == DateTime.friday &&
                                          (nextPrayer.key == 'prayer_dhuhr' ||
                                              nextPrayer.key ==
                                                  'prayer_jumuah'))
                                      ? 'prayer_friday_hadith'.tr()
                                      : '${nextPrayer.key}_hadith'.tr(),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: responsive.fontSize(12),
                                    fontStyle: FontStyle.italic,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: isLandscape ? 8 : responsive.sp(8)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PrayerLoadingCard extends StatelessWidget {
  const PrayerLoadingCard({super.key});
  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(responsive.sp(24)),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withAlpha(13)
            : Colors.white.withAlpha(179),
        borderRadius: BorderRadius.circular(responsive.radius(16)),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(FurqanColors.emeraldBright),
          ),
          SizedBox(height: responsive.sp(16)),
          Text(
            'prayer_loading'.tr(),
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: responsive.fontSize(14),
            ),
          ),
        ],
      ),
    );
  }
}

class PrayerQuote extends StatelessWidget {
  const PrayerQuote({super.key, required this.animation});
  final Animation<double> animation;
  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape = responsive.isLandscape;
    final primaryGreen = isDark
        ? FurqanColors.emeraldBright
        : FurqanColors.emeraldInk;
    const goldAccent = FurqanColors.gold;

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: animation,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 12 : responsive.sp(24),
          vertical: isLandscape ? 12 : responsive.sp(28),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    primaryGreen.withValues(alpha: 0.15),
                    const Color(0xFF065F46).withValues(alpha: 0.20),
                    primaryGreen.withValues(alpha: 0.10),
                  ]
                : [
                    const Color(0xFFECFDF5),
                    const Color(0xFFD1FAE5),
                    const Color(0xFFECFDF5),
                  ],
          ),
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          border: Border.all(
            color: isDark
                ? goldAccent.withValues(alpha: 0.2)
                : primaryGreen.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  FlutterIslamicIcons.mosque,
                  size: isLandscape ? 20 : responsive.iconSize(28),
                  color: isDark
                      ? goldAccent
                      : goldAccent.withValues(alpha: 0.9),
                ),
              ],
            ),
            SizedBox(height: isLandscape ? 6 : responsive.sp(20)),
            Text(
              'prayer_quote_verse'.tr(),
              style: TextStyle(
                fontSize: isLandscape ? 13 : responsive.fontSize(15),
                fontStyle: FontStyle.italic,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.85)
                    : Colors.black87,
                height: 1.6,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
