import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/data/models/next_prayer_info.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/data/models/prayer_list_item.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:gap/gap.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isLoading = false;
  String? _error;
  PrayerResponseEntity? _prayerTimes;
  NextPrayerInfo? _nextPrayer;
  late LocationService locationService;
  Position? userPosition;
  Placemark? userPlaceMark;
  List<PrayerListItem> prayers = [];
  Timer? _timer;

  String formattedDate() {
    final now = DateTime.now();
    return "${now.day}-${now.month}-${now.year}";
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationController.forward();
    Future.microtask(() async {
      await _initLocationService();
      _loadPrayerTimes();
      _loadCoordinates();
      _startNextPrayerTimer();
    });
    context.read<PrayerTimesCubit>().getPrayerTimings(
      formattedDate(),
      userPosition?.latitude ?? 30.5727787,
      userPosition?.longitude ?? 31.582086,
      2,
    );
  }

  Future<void> _initLocationService() async {
    final prefs = await SharedPreferences.getInstance();
    locationService = LocationService(prefs);
    await _loadAddress();
  }

  List<String?>? _userAddress;
  Future<void> _loadAddress() async {
    setState(() {
      _isLoading = true;
    });
    final address = await locationService.getUserAddress();
    setState(() {
      _userAddress = address ?? ['prayer_location_unavailable'.tr()];
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadCoordinates() async {
    try {
      final position = await locationService.getCurrentLocation();
      if (position != null) {
        setState(() {
          userPosition = position;
        });
      } else {
        log("kokaaaa");
        setState(() {
          userPosition = null;
        });
      }
    } on Exception catch (e) {
      log(e.toString());
    }
  }

  void _loadPrayerTimes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    context.read<PrayerTimesCubit>().getPrayerTimings(
      formattedDate(),
      userPosition?.latitude ?? 30.5727787,
      userPosition?.longitude ?? 31.582086,
      2,
    );
    _prayerTimes = await context
        .read<PrayerTimesCubit>()
        .getPrayerResponseEntity(userPosition);
    prayers = [
      PrayerListItem(
        'prayer_fajr'.tr(),
        _prayerTimes!.timings.fajr,
        'prayer_dawn_prayer'.tr(),
        Icons.wb_twilight,
      ),
      PrayerListItem(
        'prayer_sunrise'.tr(),
        _prayerTimes!.timings.sunrise,
        'prayer_sunrise_no_prayer'.tr(),
        Icons.wb_sunny,
      ),
      PrayerListItem(
        'prayer_dhuhr'.tr(),
        _prayerTimes!.timings.dhuhr,
        'prayer_midday_prayer'.tr(),
        Icons.wb_sunny,
      ),
      PrayerListItem(
        'prayer_asr'.tr(),
        _prayerTimes!.timings.asr,
        'prayer_afternoon_prayer'.tr(),
        Icons.wb_sunny,
      ),
      PrayerListItem(
        'prayer_maghrib'.tr(),
        _prayerTimes!.timings.maghrib,
        'prayer_sunset_prayer'.tr(),
        Icons.wb_twilight,
      ),
      PrayerListItem(
        'prayer_isha'.tr(),
        _prayerTimes!.timings.isha,
        'prayer_night_prayer'.tr(),
        Icons.nightlight,
      ),
    ];

    // Schedule prayer notifications
    final isArabic = context.locale.languageCode == 'ar';
    await NotificationService().schedulePrayerNotifications(
      fajr: _prayerTimes!.timings.fajr,
      dhuhr: _prayerTimes!.timings.dhuhr,
      asr: _prayerTimes!.timings.asr,
      maghrib: _prayerTimes!.timings.maghrib,
      isha: _prayerTimes!.timings.isha,
      isArabic: isArabic,
    );

    _updateNextPrayer();
  }

  void _startNextPrayerTimer() {
    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        _updateNextPrayer();
      } else {
        timer.cancel();
      }
    });
  }

  void _updateNextPrayer() async {
    if (_prayerTimes == null) return;

    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    for (final prayer in prayers) {
      final timeParts = prayer.time.split(':');
      final prayerMinutes =
          int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);

      if (prayerMinutes > currentMinutes) {
        final remainingMinutes = prayerMinutes - currentMinutes;
        final hours = remainingMinutes ~/ 60;
        final minutes = remainingMinutes % 60;

        // Localize the numbers
        final hoursStr = isArabic
            ? toArabicDigits(hours.toString())
            : hours.toString();
        final minutesStr = isArabic
            ? toArabicDigits(minutes.toString())
            : minutes.toString();

        String remaining = '';
        if (hours > 0) remaining += '$hoursStr${'prayer_hours'.tr()} ';
        remaining += '$minutesStr${'prayer_minutes'.tr()}';

        setState(() {
          _nextPrayer = NextPrayerInfo(
            name: prayer.name,
            time: prayer.time,
            remaining: remaining,
          );
        });

        // Save to SharedPreferences for home screen
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'next_prayer',
          '${prayer.name} ${'prayer_in'.tr()} $remaining',
        );

        return;
      }
    }

    // If no prayer left today, show tomorrow's Fajr
    final tomorrowMinutes = (24 * 60) - currentMinutes + (5 * 60);
    final hours = tomorrowMinutes ~/ 60;
    final minutes = tomorrowMinutes % 60;

    // Localize the numbers
    final hoursStr = isArabic
        ? toArabicDigits(hours.toString())
        : hours.toString();
    final minutesStr = isArabic
        ? toArabicDigits(minutes.toString())
        : minutes.toString();

    setState(() {
      _nextPrayer = NextPrayerInfo(
        name: 'prayer_fajr'.tr(),
        time: _prayerTimes!.timings.fajr,
        remaining:
            '$hoursStr${'prayer_hours'.tr()} $minutesStr${'prayer_minutes'.tr()}',
      );
    });

    // Save to SharedPreferences for home screen
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'next_prayer',
      '${'prayer_fajr'.tr()} ${'prayer_in'.tr()} $hoursStr${'prayer_hours'.tr()} $minutesStr${'prayer_minutes'.tr()}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    log(_userAddress.toString());

    // Check if location is available
    final bool hasLocation =
        _userAddress != null &&
        _userAddress!.length >= 2 &&
        _userAddress![1] != null &&
        _userAddress![1] != 'null' &&
        _userAddress![1] != 'prayer_location_unavailable'.tr() &&
        _userAddress![1]!.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
          builder: (context, state) {
            if (state is PrayerTimesLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PrayerTimesError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.wifi_off_rounded,
                          size: 64,
                          color: Colors.redAccent,
                        ),
                      ),
                      const Gap(24),
                      Text(
                        'errors_network'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const Gap(12),
                      Text(
                        'errors_try_again'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                      const Gap(32),
                      ElevatedButton.icon(
                        onPressed: () {
                          _loadCoordinates();
                          _loadAddress();
                          _loadPrayerTimes();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text('common_retry'.tr()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state is PrayerTimesLoaded) {
              // If location is not available, show only the location card centered
              if (!hasLocation) {
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      _buildHeader(isDark),
                      const Gap(20),
                      _buildLocationCard(
                        isDark,
                        state.prayerResponseEntity.timezone,
                      ),
                    ],
                  ),
                );
              }

              // If location is available, show everything
              return Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    _buildHeader(isDark),
                    const SizedBox(height: 24),
                    Expanded(
                      child: ListView(
                        children: [
                          if (_prayerTimes != null) ...[
                            _buildLocationCard(
                              isDark,
                              state.prayerResponseEntity.timezone,
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (_nextPrayer != null) ...[
                            _buildNextPrayerCard(isDark),
                            const SizedBox(height: 16),
                          ],
                          if (_error != null) ...[
                            _buildErrorCard(isDark),
                            const SizedBox(height: 16),
                          ],
                          if (_isLoading && _prayerTimes == null) ...[
                            _buildLoadingCard(isDark),
                            const SizedBox(height: 16),
                          ],
                          if (_prayerTimes != null) ...[
                            _buildPrayerTimesList(isDark),
                            const SizedBox(height: 24),
                            _buildQuoteCard(isDark),
                          ],
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return FadeTransition(
      opacity: _animationController,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.arrow_back,
              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'navigation_prayer_times'.tr(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFF065F46),
                  ),
                ),
                Text(
                  '${'common_today'.tr()} • ${DateFormat('EEEE, MMMM d', context.locale.toString()).format(DateTime.now())}',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF059669),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () async {
              // Refresh everything - coordinates, address, and prayer times
              await _loadCoordinates();
              await _loadAddress();
              _loadPrayerTimes();
            },
            icon: AnimatedRotation(
              turns: _isLoading ? 1 : 0,
              duration: const Duration(seconds: 1),
              child: Icon(
                Icons.refresh,
                color: isDark
                    ? const Color(0xFF6EE7B7)
                    : const Color(0xFF047857),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(bool isDark, String timezone) {
    // Location is available if we have at least city (index 1) and it's not the error message
    final bool hasLocation =
        _userAddress != null &&
        _userAddress!.length >= 2 &&
        _userAddress![1] != null &&
        _userAddress![1] != 'null' &&
        _userAddress![1] != 'prayer_location_unavailable'.tr() &&
        _userAddress![1]!.trim().isNotEmpty;

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasLocation
                ? (isDark
                      ? const Color(0xFF10B981).withValues(alpha: 0.3)
                      : const Color(0xFF10B981).withValues(alpha: 0.2))
                : (isDark
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.3)
                      : const Color(0xFFF59E0B).withValues(alpha: 0.2)),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: hasLocation
                  ? const Color(0xFF10B981).withValues(alpha: 0.1)
                  : const Color(0xFFF59E0B).withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: hasLocation
            ? Row(
                children: [
                  // Location icon with gradient background
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userAddress![1]!,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: isDark
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFF059669),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              timezone,
                              style: TextStyle(
                                color: isDark ? Colors.white60 : Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                            if ((_userAddress?.length ?? 0) > 2) ...[
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white30
                                      : Colors.black26,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  _userAddress![2] ?? '',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                    fontSize: 13,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Status indicator
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF10B981),
                      size: 20,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Warning icon with gradient background
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_off_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'prayer_location_access_required'.tr(),
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'prayer_enable_location_message'.tr(),
                              style: TextStyle(
                                color: isDark ? Colors.white60 : Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await _loadCoordinates();
                        await _loadAddress();
                        // Reload prayer times with new coordinates
                        if (userPosition != null) {
                          _loadPrayerTimes();
                        }
                      },
                      icon: const Icon(Icons.my_location_rounded, size: 18),
                      label: Text(
                        'prayer_enable_location_button'.tr(),
                        style: const TextStyle(
                          fontFamily: "IBM Plex Sans Arabic",
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildNextPrayerCard(bool isDark) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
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
                    const Color(0xFF064E3B),
                    const Color(0xFF065F46),
                    const Color(0xFF047857),
                  ]
                : [
                    const Color(0xFF059669),
                    const Color(0xFF10B981),
                    const Color(0xFF34D399),
                  ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? const Color(0xFFD4AF37).withValues(alpha: 0.3)
                : const Color(0xFFD4AF37).withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Decorative background patterns
              Positioned(
                top: -30,
                right: -30,
                child: Opacity(
                  opacity: 0.1,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -40,
                left: -40,
                child: Opacity(
                  opacity: 0.08,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
              // Star decorations
              Positioned(
                top: 20,
                left: 20,
                child: Icon(
                  Icons.star,
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                  size: 16,
                ),
              ),
              Positioned(
                top: 40,
                right: 40,
                child: Icon(
                  Icons.star,
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                  size: 12,
                ),
              ),
              Positioned(
                bottom: 30,
                right: 20,
                child: Icon(
                  Icons.star,
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                  size: 14,
                ),
              ),

              // Main content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Top ornament line
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildOrnamentLine(40),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.star,
                          color: const Color(0xFFD4AF37),
                          size: 10,
                        ),
                        const SizedBox(width: 12),
                        _buildOrnamentLine(40, flip: true),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Mosque icon with glow
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.15),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: SvgPicture.asset(
                        "assets/svgs/mosque-svgrepo-com.svg",
                        height: 40,
                        width: 40,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // "Next Prayer" label
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        'prayer_next'.tr().toUpperCase(),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Prayer name
                    Text(
                      _nextPrayer!.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'IBM Plex Sans Arabic',
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Time display with ornament
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 30,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                const Color(0xFFD4AF37).withValues(alpha: 0.8),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _formatTime12Hour(_nextPrayer!.time, localize: true),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          width: 30,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFFD4AF37).withValues(alpha: 0.8),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Countdown badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFD4AF37).withValues(alpha: 0.3),
                            const Color(0xFFD4AF37).withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            color: Color(0xFFD4AF37),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${'prayer_in'.tr()} ${_nextPrayer!.remaining}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Bottom ornament line
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildOrnamentLine(40),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.star,
                          color: Color(0xFFD4AF37),
                          size: 10,
                        ),
                        const SizedBox(width: 12),
                        _buildOrnamentLine(40, flip: true),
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

  Widget _buildOrnamentLine(double width, {bool flip = false}) {
    return Transform.scale(
      scaleX: flip ? -1 : 1,
      child: Container(
        width: width,
        height: 3,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFD4AF37),
              const Color(0xFFD4AF37).withValues(alpha: 0.2),
            ],
          ),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildErrorCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF7F1D1D).withAlpha(51)
            : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF991B1B) : const Color(0xFFFECACA),
        ),
      ),
      child: Column(
        children: [
          Text(
            _error!,
            style: TextStyle(
              color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadPrayerTimes,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark
                  ? const Color(0xFF991B1B)
                  : Colors.red.shade100,
              foregroundColor: isDark
                  ? const Color(0xFFFCA5A5)
                  : const Color(0xFFB91C1C),
            ),
            child: Text('common.retry'.tr()),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withAlpha(13)
            : Colors.white.withAlpha(179),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
          ),
          const SizedBox(height: 16),
          Text(
            'prayer_loading'.tr(),
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesList(bool isDark) {
    return Column(
      children: prayers.asMap().entries.map((entry) {
        final index = entry.key;
        final prayer = entry.value;
        final status = _getPrayerStatus(prayer.name, prayer.time);

        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(-0.2, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(
                    0.3 + (index * 0.1),
                    1.0,
                    curve: Curves.easeOut,
                  ),
                ),
              ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildPrayerCard(prayer, status, isDark),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrayerCard(
    PrayerListItem prayer,
    PrayerStatus status,
    bool isDark,
  ) {
    final isNext = status == PrayerStatus.next;
    final isPassed = status == PrayerStatus.passed;

    // Islamic-styled prayer tile
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: isNext
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF064E3B).withValues(alpha: 0.6),
                        const Color(0xFF065F46).withValues(alpha: 0.4),
                      ]
                    : [const Color(0xFFD1FAE5), const Color(0xFFECFDF5)],
              )
            : null,
        color: isNext
            ? null
            : isPassed
            ? (isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.grey.shade100.withValues(alpha: 0.7))
            : (isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.8)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isNext
              ? (isDark
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.5)
                    : const Color(0xFF10B981))
              : isPassed
              ? (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade300)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200),
          width: isNext ? 2 : 1,
        ),
        boxShadow: isNext
            ? [
                BoxShadow(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Prayer icon with ornament
          Stack(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: isNext
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF059669), Color(0xFF10B981)],
                        )
                      : isPassed
                      ? LinearGradient(
                          colors: isDark
                              ? [Colors.grey.shade800, Colors.grey.shade700]
                              : [Colors.grey.shade300, Colors.grey.shade200],
                        )
                      : LinearGradient(
                          colors: isDark
                              ? [
                                  Colors.white.withValues(alpha: 0.1),
                                  Colors.white.withValues(alpha: 0.05),
                                ]
                              : [Colors.grey.shade200, Colors.grey.shade100],
                        ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isNext
                        ? const Color(0xFFD4AF37).withValues(alpha: 0.5)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                  boxShadow: isNext
                      ? [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  prayer.icon,
                  color: isNext
                      ? Colors.white
                      : isPassed
                      ? (isDark ? Colors.grey.shade500 : Colors.grey.shade500)
                      : (isDark ? Colors.white60 : Colors.grey.shade600),
                  size: 24,
                ),
              ),
              // Passed checkmark
              if (isPassed)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.grey.shade700
                          : Colors.grey.shade400,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 10,
                    ),
                  ),
                ),
              // Next prayer indicator dot
              if (isNext)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF064E3B) : Colors.white,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Prayer name and description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.name,
                  style: TextStyle(
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    fontSize: isNext ? 18 : 16,
                    fontFamily: 'IBM Plex Sans Arabic',
                    color: isNext
                        ? (isDark
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFF065F46))
                        : isPassed
                        ? (isDark ? Colors.grey.shade500 : Colors.grey.shade600)
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  prayer.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: isPassed
                        ? (isDark ? Colors.grey.shade600 : Colors.grey.shade500)
                        : (isDark ? Colors.white54 : Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),

          // Time and status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Time with decorative background for next prayer
              Container(
                padding: isNext
                    ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
                    : EdgeInsets.zero,
                decoration: isNext
                    ? BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFD4AF37).withValues(alpha: 0.2),
                            const Color(0xFFD4AF37).withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                        ),
                      )
                    : null,
                child: Text(
                  _formatTime12Hour(prayer.time, localize: true),
                  style: TextStyle(
                    fontSize: isNext ? 20 : 17,
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    fontFamily: 'monospace',
                    color: isNext
                        ? (isDark
                              ? const Color(0xFFD4AF37)
                              : const Color(0xFF047857))
                        : isPassed
                        ? (isDark ? Colors.grey.shade600 : Colors.grey.shade500)
                        : (isDark ? Colors.white70 : Colors.black87),
                    decoration: isPassed ? TextDecoration.lineThrough : null,
                    decorationColor: isDark
                        ? Colors.grey.shade600
                        : Colors.grey.shade400,
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: isNext
                      ? const LinearGradient(
                          colors: [Color(0xFF059669), Color(0xFF10B981)],
                        )
                      : null,
                  color: isNext
                      ? null
                      : isPassed
                      ? (isDark
                            ? Colors.grey.shade800.withValues(alpha: 0.5)
                            : Colors.grey.shade200)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.grey.shade100),
                  borderRadius: BorderRadius.circular(20),
                  border: isNext
                      ? Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                        )
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isNext) ...[
                      const Icon(
                        Icons.timer_outlined,
                        color: Colors.white,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                    ] else if (isPassed) ...[
                      Icon(
                        Icons.check_circle_outline,
                        color: isDark
                            ? Colors.grey.shade500
                            : Colors.grey.shade600,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      isNext
                          ? 'prayer_next'.tr()
                          : isPassed
                          ? 'prayer_passed'.tr()
                          : 'prayer_upcoming'.tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isNext
                            ? Colors.white
                            : isPassed
                            ? (isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade600)
                            : (isDark ? Colors.white38 : Colors.grey.shade500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard(bool isDark) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    const Color(0xFF581C87).withAlpha(51),
                    const Color(0xFF1E40AF).withAlpha(51),
                  ]
                : [const Color(0xFFF3E8FF), const Color(0xFFDBEAFE)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              "assets/svgs/palms-up-together-svgrepo-com.svg",
              height: 50,
              width: 50,
            ),
            const SizedBox(height: 12),
            Text(
              'prayer_quote_verse'.tr(),
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'prayer_quote_reference'.tr(),
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PrayerStatus _getPrayerStatus(String prayerName, String prayerTime) {
    if (_nextPrayer?.name == prayerName) {
      return PrayerStatus.next;
    }

    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    final timeParts = prayerTime.split(':');
    final prayerMinutes =
        int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);

    if (prayerMinutes < currentMinutes) {
      return PrayerStatus.passed;
    }

    return PrayerStatus.upcoming;
  }

  String _formatTime12Hour(String time24, {bool localize = false}) {
    final parts = time24.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    if (localize) {
      final locale = Localizations.localeOf(context);
      if (locale.languageCode == 'ar') {
        final localizedHour = toArabicDigits(hour12.toString());
        final localizedMinute = toArabicDigits(minute);
        final localizedPeriod = period == 'AM' ? 'ص' : 'م';
        return '$localizedHour:$localizedMinute $localizedPeriod';
      }
    }
    return '$hour12:$minute $period';
  }
}

// Data Models

enum PrayerStatus { next, passed, upcoming }
