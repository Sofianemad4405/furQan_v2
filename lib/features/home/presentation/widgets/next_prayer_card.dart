import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/home/presentation/home_prayer_clock.dart';
import 'package:furqan/features/prayer_times/presentation/prayer_countdown.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/services/location_permission_handler.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:furqan/core/entities/prayer_status_entity.dart';

/// Compact Next Prayer Card that displays the upcoming prayer time
/// Syncs with PrayerTimesCubit and updates the visible countdown every second
/// Shows location permission prompt if not granted
class NextPrayerCard extends StatefulWidget {
  final bool isDark;

  final HomePrayerClock clock;
  const NextPrayerCard({super.key, required this.isDark, required this.clock});

  @override
  State<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<NextPrayerCard> {
  bool _hasLocationPermission = false;
  bool _isCheckingPermission = true;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    final permission = await LocationPermissionHandler.checkPermissionStatus();
    final granted =
        permission.name == 'always' || permission.name == 'whileInUse';

    if (mounted) {
      setState(() {
        _hasLocationPermission = granted;
        _isCheckingPermission = false;
      });
    }
  }

  Widget _buildPlaceholderCard(
    BuildContext context,
    Responsive responsive,
    bool isArabic,
    PrayerTimesState state, {
    required double Function(double) scaledSp,
    required double Function(double) scaledFontSize,
    required double Function(double) scaledRadius,
  }) {
    final warning = widget.isDark
        ? const Color(0xFFFBBF24)
        : const Color(0xFF92400E);
    final isLoading = state is PrayerTimesLoading || _isCheckingPermission;

    return GestureDetector(
      onTap: () {
        // Always navigate to prayer times screen - they can enable location there
        Navigator.of(
          context,
          rootNavigator: true,
        ).push(MaterialPageRoute(builder: (_) => const PrayerTimesScreen()));
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: scaledSp(16),
          vertical: scaledSp(12),
        ),
        decoration: BoxDecoration(
          color: widget.isDark
              ? FurqanColors.nightRaised.withValues(alpha: 0.5)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(scaledRadius(8)),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: scaledSp(36),
              height: scaledSp(36),
              decoration: BoxDecoration(
                color: !_hasLocationPermission
                    ? const Color(0xFFFEF3C7)
                    : (widget.isDark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200),
                borderRadius: BorderRadius.circular(scaledRadius(8)),
              ),
              child: Icon(
                !_hasLocationPermission
                    ? Icons.location_off_rounded
                    : FlutterIslamicIcons.mosque,
                size: scaledSp(18),
                color: !_hasLocationPermission
                    ? const Color(0xFF92400E)
                    : (widget.isDark ? Colors.white38 : Colors.grey.shade500),
              ),
            ),
            SizedBox(width: scaledSp(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    !_hasLocationPermission
                        ? 'prayer_location_not_available'.tr()
                        : 'home_next_prayer'.tr(),
                    style: TextStyle(
                      fontSize: scaledFontSize(11),
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      color: !_hasLocationPermission
                          ? warning
                          : (widget.isDark
                                ? Colors.white38
                                : Colors.grey.shade500),
                    ),
                  ),
                  SizedBox(height: scaledSp(2)),
                  Text(
                    isLoading
                        ? 'common_loading'.tr()
                        : (!_hasLocationPermission
                              ? 'prayer_enable_for_times'.tr()
                              : 'prayer_tap_to_enable'.tr()),
                    style: TextStyle(
                      fontSize: scaledFontSize(13),
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      color: !_hasLocationPermission
                          ? warning
                          : (widget.isDark
                                ? Colors.white60
                                : Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading)
              SizedBox(
                width: scaledSp(16),
                height: scaledSp(16),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: widget.isDark ? Colors.white38 : Colors.grey.shade400,
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: scaledSp(14),
                color: !_hasLocationPermission
                    ? warning
                    : (widget.isDark ? Colors.white38 : Colors.grey.shade400),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isArabic = context.locale.languageCode == 'ar';
    final isLandscape = responsive.isLandscape;

    // Use smaller scaling factors in landscape to prevent card from being too large
    double scaledSp(double size) {
      if (isLandscape) {
        // In landscape, use a more conservative scaling based on height
        final ratio =
            responsive.screenHeight / 393.0; // Use height as reference
        return size * ratio.clamp(0.75, 1.1);
      }
      return responsive.sp(size);
    }

    double scaledFontSize(double size) {
      if (isLandscape) {
        final ratio = responsive.screenHeight / 393.0;
        return size * ratio.clamp(0.85, 1.1);
      }
      return responsive.fontSize(size, allowScaling: false);
    }

    double scaledRadius(double size) {
      if (isLandscape) {
        return size; // Use fixed radius in landscape
      }
      return responsive.radius(size);
    }

    return ValueListenableBuilder<PrayerStatusEntity?>(
      valueListenable: widget.clock,
      builder: (context, status, _) {
        if (status == null) {
          final state = context.watch<PrayerTimesCubit>().state;
          return _buildPlaceholderCard(
            context,
            responsive,
            isArabic,
            state,
            scaledSp: scaledSp,
            scaledFontSize: scaledFontSize,
            scaledRadius: scaledRadius,
          );
        }

        final prayerName = status.prayerNameKey.tr();
        final accent = widget.isDark
            ? FurqanColors.emeraldBright
            : FurqanColors.emeraldInk;
        final time = status.targetTime;
        final prayerTime =
            "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";

        return GestureDetector(
          onTap: () {
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(builder: (_) => const PrayerTimesScreen()),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: scaledSp(16),
              vertical: scaledSp(12),
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.isDark
                    ? [
                        const Color(0xFF1E3A5F).withValues(alpha: 0.6),
                        FurqanColors.night.withValues(alpha: 0.8),
                      ]
                    : [const Color(0xFFF0FDF4), const Color(0xFFECFDF5)],
              ),
              borderRadius: BorderRadius.circular(scaledRadius(8)),
              border: Border.all(
                color: widget.isDark
                    ? FurqanColors.emeraldBright.withValues(alpha: 0.2)
                    : FurqanColors.emeraldBright.withValues(alpha: 0.15),
              ),
              boxShadow: [
                BoxShadow(
                  color: FurqanColors.emeraldBright.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Prayer Icon
                    Container(
                      width: scaledSp(36),
                      height: scaledSp(36),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            FurqanColors.emerald,
                            FurqanColors.emeraldBright,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(scaledRadius(8)),
                      ),
                      child: Icon(
                        Icons.mosque_rounded,
                        size: scaledSp(18),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: scaledSp(12)),

                    // Prayer Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            status.type == PrayerStatusType.iqama
                                ? 'notification_iqama'.tr()
                                : 'home_next_prayer'.tr(),
                            style: TextStyle(
                              fontSize: scaledFontSize(11),
                              fontFamily: isArabic
                                  ? FurqanType.arabicFamily
                                  : null,
                              color: widget.isDark
                                  ? Colors.white60
                                  : Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: scaledSp(2)),
                          Text(
                            prayerName,
                            style: TextStyle(
                              fontSize: scaledFontSize(15),
                              fontWeight: FontWeight.bold,
                              fontFamily: isArabic
                                  ? FurqanType.arabicFamily
                                  : null,
                              color: widget.isDark
                                  ? Colors.white
                                  : FurqanColors.night,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Time & Countdown
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isArabic ? toArabicDigits(prayerTime) : prayerTime,
                            style: TextStyle(
                              fontSize: scaledFontSize(14),
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                          SizedBox(height: scaledSp(2)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: scaledSp(8),
                              vertical: scaledSp(2),
                            ),
                            decoration: BoxDecoration(
                              color: FurqanColors.emeraldBright.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(
                                scaledRadius(4),
                              ),
                            ),
                            child: ValueListenableBuilder<Duration>(
                              valueListenable: widget.clock.remaining,
                              builder: (context, remaining, _) => Text(
                                '${'prayer_in'.tr()} ${formatPrayerCountdown(remaining, isArabic: isArabic)}',
                                style: TextStyle(
                                  fontSize: scaledFontSize(FurqanType.caption),
                                  fontWeight: FontWeight.w500,
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : null,
                                  color: widget.isDark
                                      ? Colors.white
                                      : FurqanColors.emeraldDeep,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: scaledSp(8)),

                    // Arrow indicator
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: scaledSp(14),
                      color: widget.isDark
                          ? Colors.white38
                          : Colors.grey.shade400,
                    ),
                  ],
                ),
                SizedBox(height: scaledSp(6)),
                Text(
                  '${status.prayerNameKey}_benefit'.tr(),
                  style: TextStyle(
                    fontSize: scaledFontSize(FurqanType.caption),
                    fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    color: widget.isDark
                        ? Colors.white70
                        : FurqanColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
