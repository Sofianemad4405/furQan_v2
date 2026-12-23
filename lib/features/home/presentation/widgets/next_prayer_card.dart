import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/services/location_permission_handler.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/core/entities/prayer_status_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Compact Next Prayer Card that displays the upcoming prayer time
/// Syncs with PrayerTimesCubit and updates the visible countdown every second
/// Shows location permission prompt if not granted
class NextPrayerCard extends StatefulWidget {
  final bool isDark;

  const NextPrayerCard({super.key, required this.isDark});

  @override
  State<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<NextPrayerCard> {
  Timer? _countdownTimer;
  String? _nextPrayerKey;
  String? _nextPrayerTime;
  final _remaining = ValueNotifier(Duration.zero);
  late final _repository = UnifiedPrayerTimesRepository(
    sl<SharedPreferences>(),
  );
  bool _hasLocationPermission = false;
  bool _isCheckingPermission = true;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _remaining.dispose();
    super.dispose();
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

      _syncCountdown();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncCountdown();
  }

  void _syncCountdown() {
    if (!TickerMode.of(context) || !_hasLocationPermission) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
      return;
    }
    if (_countdownTimer != null) return;
    _calculateNextPrayer();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _calculateNextPrayer();
    });
  }

  void _calculateNextPrayer() {
    final state = context.read<PrayerTimesCubit>().state;
    if (state is PrayerTimesLoaded) {
      final status = _repository.determinePrayerStatus(
        state.prayerResponseEntity.timings,
        DateTime.now(),
      );

      _remaining.value = status.remaining;
      final key = status.type == PrayerStatusType.iqama
          ? status.nextPrayerNameKey
          : status.prayerNameKey;
      if (_status?.type == status.type &&
          _status?.targetTime == status.targetTime &&
          _nextPrayerKey == key) {
        return;
      }

      setState(() {
        _status = status;
        _nextPrayerKey = key;
        _nextPrayerTime =
            '${status.targetTime.hour.toString().padLeft(2, '0')}:${status.targetTime.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  PrayerStatusEntity? _status;

  String _formatCountdown(Duration remaining) {
    final h = remaining.inHours;
    final m = remaining.inMinutes % 60;
    final s = remaining.inSeconds % 60;
    final isArabic = context.locale.languageCode == 'ar';

    final hLabel = isArabic ? 'س' : 'h';
    final mLabel = isArabic ? 'د' : 'm';
    final sLabel = isArabic ? 'ث' : 's';

    if (h > 0) {
      return '$h$hLabel $m$mLabel $s$sLabel';
    }
    if (m > 0) {
      return '$m$mLabel $s$sLabel';
    }
    return '$s$sLabel';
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
              ? const Color(0xFF1E293B).withValues(alpha: 0.5)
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
                    ? const Color(0xFFD97706)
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
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      color: !_hasLocationPermission
                          ? const Color(0xFFD97706)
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
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      color: !_hasLocationPermission
                          ? const Color(0xFFD97706)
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
                isArabic
                    ? Icons.arrow_back_ios_rounded
                    : Icons.arrow_forward_ios_rounded,
                size: scaledSp(14),
                color: !_hasLocationPermission
                    ? const Color(0xFFD97706)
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
      return responsive.fontSize(size);
    }

    double scaledRadius(double size) {
      if (isLandscape) {
        return size; // Use fixed radius in landscape
      }
      return responsive.radius(size);
    }

    return BlocListener<PrayerTimesCubit, PrayerTimesState>(
      listener: (context, state) {
        if (state is PrayerTimesLoaded) {
          _calculateNextPrayer();
        }
      },
      child: BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
        // Only rebuild when state type changes (loading -> loaded)
        buildWhen: (previous, current) =>
            previous.runtimeType != current.runtimeType,
        builder: (context, state) {
          // Show placeholder if prayer times aren't loaded
          if (state is! PrayerTimesLoaded || _nextPrayerKey == null) {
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

          final prayerName = _nextPrayerKey!.tr();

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
                          const Color(0xFF0F172A).withValues(alpha: 0.8),
                        ]
                      : [const Color(0xFFF0FDF4), const Color(0xFFECFDF5)],
                ),
                borderRadius: BorderRadius.circular(scaledRadius(8)),
                border: Border.all(
                  color: widget.isDark
                      ? const Color(0xFF10B981).withValues(alpha: 0.2)
                      : const Color(0xFF10B981).withValues(alpha: 0.15),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Prayer Icon
                  Container(
                    width: scaledSp(36),
                    height: scaledSp(36),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF059669), Color(0xFF10B981)],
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
                          _status?.type == PrayerStatusType.iqama
                              ? 'notification_iqama'.tr()
                              : 'home_next_prayer'.tr(),
                          style: TextStyle(
                            fontSize: scaledFontSize(11),
                            fontFamily: isArabic
                                ? 'IBM Plex Sans Arabic'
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
                                ? 'IBM Plex Sans Arabic'
                                : null,
                            color: widget.isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        if (_nextPrayerKey != null)
                          Text(
                            '${_nextPrayerKey}_benefit'.tr(),
                            style: TextStyle(
                              fontSize: scaledFontSize(10),
                              fontStyle: FontStyle.italic,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
                              color: widget.isDark
                                  ? Colors.white38
                                  : Colors.grey.shade500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),

                  // Time & Countdown
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_nextPrayerTime != null)
                        Text(
                          _nextPrayerTime!,
                          style: TextStyle(
                            fontSize: scaledFontSize(14),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      SizedBox(height: scaledSp(2)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: scaledSp(8),
                          vertical: scaledSp(2),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(scaledRadius(4)),
                        ),
                        child: ValueListenableBuilder<Duration>(
                          valueListenable: _remaining,
                          builder: (context, remaining, _) => Text(
                            '${'prayer_in'.tr()} ${_formatCountdown(remaining)}',
                            style: TextStyle(
                              fontSize: scaledFontSize(10),
                              fontWeight: FontWeight.w500,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
                              color: const Color(0xFF059669),
                            ),
                          ),
                        ),
                      ),
                    ],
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
            ),
          );
        },
      ),
    );
  }
}
