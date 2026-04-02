import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_svg/svg.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/features/home_widget/services/home_widget_service.dart';
import 'package:furqan/core/services/location_permission_handler.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';
import 'package:furqan/features/prayer_times/data/models/next_prayer_info.dart';
import 'package:furqan/features/prayer_times/data/models/prayer_list_item.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:furqan/core/services/place_search_service.dart';
import 'package:furqan/core/di/get_it_service.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen>
    with TickerProviderStateMixin {
  static const String _keyUseDefaultLocation = 'use_default_location';
  late AnimationController _animationController;
  bool _isLoading = false;
  bool _hasLocationPermission = true; // Track permission state
  bool _useDefaultLocation = false;
  // String? _error; // Comment out - only used in commented _buildErrorCard method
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
    _locationSpinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    Future.microtask(() async {
      await _initLocationService();
      await _checkLocationPermission();
      if (_hasLocationPermission) {
        // Load coordinates first, then use the position for prayer times
        final position = await _loadCoordinates();
        await _loadPrayerTimes(position: position);
        _startNextPrayerTimer();
      }
    });
  }

  /// Check if location permission is granted
  Future<void> _checkLocationPermission() async {
    if (_useDefaultLocation) {
      if (mounted) {
        setState(() {
          _hasLocationPermission = true;
        });
      }
      return;
    }

    final granted = await locationService.isLocationPermissionGranted();
    if (mounted) {
      setState(() {
        _hasLocationPermission = granted;
      });

      if (granted && userPosition != null) {
        // Load prayer times with current location only
        context.read<PrayerTimesCubit>().getPrayerTimings(
          formattedDate(),
          userPosition!.latitude,
          userPosition!.longitude,
          2,
        );
      }
      // If not granted, the UI will show _buildNoPermissionState
    }
  }

  /// Request location permission and fetch prayer times if granted
  Future<void> _requestLocationPermission() async {
    final position =
        await LocationPermissionHandler.requestPermissionWithExplanation(
          context,
        );

    if (mounted) {
      setState(() {
        _hasLocationPermission = position != null;
        if (position != null) {
          userPosition = position;
        }
      });

      if (position != null) {
        // Save position to cache
        await locationService.saveCachedPosition(position);
        // Load prayer times with actual location
        await _loadPrayerTimes(position: position);
        _startNextPrayerTimer();
      }
    }
  }

  Future<void> _initLocationService() async {
    final prefs = await SharedPreferences.getInstance();
    locationService = LocationService(prefs);
    _useDefaultLocation = prefs.getBool(_keyUseDefaultLocation) ?? false;

    if (_useDefaultLocation) {
      await _loadDefaultLocationData(prefs);
    } else {
      // CACHE-FIRST: Load cached address immediately to prevent UI flicker
      // This ensures the screen shows something meaningful right away
      await _loadCachedAddress(prefs);

      // THEN: Silently refresh location in the background
      _refreshAddressInBackground();
    }
  }

  Future<void> _loadDefaultLocationData(SharedPreferences prefs) async {
    final defaultLat = prefs.getDouble('default_latitude');
    final defaultLon = prefs.getDouble('default_longitude');
    final defaultCity = prefs.getString('default_city') ?? '';
    final defaultCountry = prefs.getString('default_country') ?? '';

    if (defaultLat == null || defaultLon == null) {
      _useDefaultLocation = false;
      await prefs.setBool(_keyUseDefaultLocation, false);
      await _loadCachedAddress(prefs);
      _refreshAddressInBackground();
      return;
    }

    final defaultPosition = Position(
      longitude: defaultLon,
      latitude: defaultLat,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );

    if (mounted) {
      setState(() {
        userPosition = defaultPosition;
        _userAddress = [defaultCity, defaultCountry];
      });
    } else {
      userPosition = defaultPosition;
      _userAddress = [defaultCity, defaultCountry];
    }
  }

  /// Load cached address from SharedPreferences for instant display
  Future<void> _loadCachedAddress(SharedPreferences prefs) async {
    final cachedCity = prefs.getString('cached_user_city');
    final cachedCountry = prefs.getString('cached_user_country');
    final cachedTimezone = prefs.getString('cached_user_timezone');

    if (cachedCity != null && cachedCity.isNotEmpty) {
      // Use cached data - no flicker!
      setState(() {
        _userAddress = [cachedTimezone ?? '', cachedCity, cachedCountry ?? ''];
      });
    }
    // If no cache, _userAddress stays null but we don't show error yet
    // because we're about to fetch fresh location
  }

  /// Silently refresh the address in the background without showing loading state
  Future<void> _refreshAddressInBackground() async {
    try {
      final address = await locationService.getUserAddress(context);
      if (mounted && address != null && address.length >= 2) {
        // Save to cache for next time
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_user_city', address[1] ?? '');
        if (address.length > 2) {
          await prefs.setString('cached_user_country', address[2] ?? '');
        }
        if (address.isNotEmpty) {
          await prefs.setString('cached_user_timezone', address[0] ?? '');
        }

        setState(() {
          _userAddress = address;
        });
      } else if (mounted && _userAddress == null) {
        // Keep it null - don't set to translated string
        // The UI will handle null properly
      }
    } catch (e) {
      log('Background location refresh failed: $e');
      // Don't show error if we have cached data - keep null
    }
  }

  List<String?>? _userAddress;

  /// Manual refresh triggered by user action (e.g., retry button)
  /// This DOES show loading state since user explicitly requested refresh
  Future<void> _loadAddress() async {
    if (_useDefaultLocation) {
      final prefs = await SharedPreferences.getInstance();
      final defaultCity = prefs.getString('default_city') ?? '';
      final defaultCountry = prefs.getString('default_country') ?? '';
      if (mounted) {
        setState(() {
          _userAddress = [defaultCity, defaultCountry];
        });
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });
    final address = await locationService.getUserAddress(context);
    if (mounted) {
      setState(() {
        _userAddress = address; // Can be null
        _isLoading = false;
      });

      // Cache the result
      if (address != null && address.length >= 2) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_user_city', address[1] ?? '');
        if (address.length > 2) {
          await prefs.setString('cached_user_country', address[2] ?? '');
        }
        if (address.isNotEmpty) {
          await prefs.setString('cached_user_timezone', address[0] ?? '');
        }
      }
    }
  }

  late AnimationController _locationSpinController;

  @override
  void dispose() {
    _animationController.dispose();
    _locationSpinController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  /// Loads the user's current coordinates.
  /// Returns the Position if successful, null otherwise.
  Future<Position?> _loadCoordinates({bool forceRefresh = false}) async {
    if (_useDefaultLocation) {
      final prefs = await SharedPreferences.getInstance();
      final defaultLat = prefs.getDouble('default_latitude');
      final defaultLon = prefs.getDouble('default_longitude');

      if (defaultLat != null && defaultLon != null) {
        final defaultPosition = Position(
          longitude: defaultLon,
          latitude: defaultLat,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
        if (mounted) {
          setState(() {
            userPosition = defaultPosition;
          });
        } else {
          userPosition = defaultPosition;
        }
        return defaultPosition;
      }

      _useDefaultLocation = false;
      await prefs.setBool(_keyUseDefaultLocation, false);
    }

    try {
      // Check if location permission is already granted
      final permissionGranted = await locationService
          .isLocationPermissionGranted();

      // If permission not granted, check if we should show the dialog
      if (!permissionGranted && mounted) {
        // Check if we've already asked before (don't spam user)
        final hasAsked = await LocationPermissionHandler.hasAskedPermission();

        if (!hasAsked) {
          // First time - show the explanation dialog and get position
          // ignore: use_build_context_synchronously
          final position =
              await LocationPermissionHandler.requestPermissionWithExplanation(
                context,
              );
          if (position != null) {
            setState(() {
              userPosition = position;
            });
            await locationService.saveCachedPosition(position);
            return position;
          }
          return null;
        }
      }

      final position = await locationService.getCurrentLocation(
        forceRefresh: forceRefresh,
      );
      if (position != null) {
        setState(() {
          userPosition = position;
        });
        return position;
      } else {
        log("Could not get location - position is null");
        setState(() {
          userPosition = null;
        });
        return null;
      }
    } on Exception catch (e) {
      log("Error loading coordinates: $e");
      return null;
    }
  }

  /// Loads prayer times using the provided position or falls back to userPosition.
  /// If no position is available at all, the cubit will use default coordinates.
  Future<void> _loadPrayerTimes({Position? position}) async {
    try {
      setState(() {
        _isLoading = true;
        // _error = null; // Commented out
      });

      // Use provided position, or fall back to userPosition state
      final effectivePosition = position ?? userPosition;

      final response = await context
          .read<PrayerTimesCubit>()
          .getPrayerResponseEntity(effectivePosition);

      if (!mounted) return;

      _prayerTimes = response;

      final prefs = await SharedPreferences.getInstance();
      String getCustom(String key, String def) =>
          prefs.getString('custom_time_$key') ?? def;
      bool isCust(String key) => prefs.containsKey('custom_time_$key');

      final fajrTime = getCustom('prayer_fajr', response.timings.fajr);
      final sunriseTime = getCustom('prayer_sunrise', response.timings.sunrise);
      final dhuhrKey = DateTime.now().weekday == DateTime.friday
          ? 'prayer_jumuah'
          : 'prayer_dhuhr';
      final dhuhrTime = getCustom(dhuhrKey, response.timings.dhuhr);
      final asrTime = getCustom('prayer_asr', response.timings.asr);
      final maghribTime = getCustom('prayer_maghrib', response.timings.maghrib);
      final ishaTime = getCustom('prayer_isha', response.timings.isha);
      final lastThirdTime = _calculateLastThird(ishaTime, fajrTime);

      prayers = [
        PrayerListItem(
          'prayer_fajr',
          'prayer_fajr'.tr(),
          fajrTime,
          'prayer_dawn_prayer'.tr(),
          FlutterIslamicIcons.crescentMoon,
          isCustomized: isCust('prayer_fajr'),
        ),
        PrayerListItem(
          'prayer_sunrise',
          'prayer_sunrise'.tr(),
          sunriseTime,
          'prayer_sunrise_no_prayer'.tr(),
          FlutterIslamicIcons.ramadan,
          isCustomized: isCust('prayer_sunrise'),
        ),
        // Show Jumu'ah on Fridays, Dhuhr on other days
        PrayerListItem(
          dhuhrKey,
          dhuhrKey.tr(),
          dhuhrTime,
          DateTime.now().weekday == DateTime.friday
              ? 'prayer_friday_prayer'.tr()
              : 'prayer_midday_prayer'.tr(),
          FlutterIslamicIcons.mosque,
          isCustomized: isCust(dhuhrKey),
        ),
        PrayerListItem(
          'prayer_asr',
          'prayer_asr'.tr(),
          asrTime,
          'prayer_afternoon_prayer'.tr(),
          FlutterIslamicIcons.prayer,
          isCustomized: isCust('prayer_asr'),
        ),
        PrayerListItem(
          'prayer_maghrib',
          'prayer_maghrib'.tr(),
          maghribTime,
          'prayer_sunset_prayer'.tr(),
          FlutterIslamicIcons.crescentMoon,
          isCustomized: isCust('prayer_maghrib'),
        ),
        PrayerListItem(
          'prayer_isha',
          'prayer_isha'.tr(),
          ishaTime,
          'prayer_night_prayer'.tr(),
          FlutterIslamicIcons.crescentMoon,
          isCustomized: isCust('prayer_isha'),
        ),
        PrayerListItem(
          'prayer_last_third',
          'prayer_last_third'.tr(),
          lastThirdTime,
          '${'prayer_last_third_benefit'.tr()} — أفضل وقت للدعاء',
          FlutterIslamicIcons.lantern,
          isCustomized: false, // last third is calculated
        ),
      ];

      final isArabic = context.locale.languageCode == 'ar';

      await NotificationService().schedulePrayerNotifications(
        fajr: fajrTime,
        dhuhr: dhuhrTime,
        asr: asrTime,
        maghrib: maghribTime,
        isha: ishaTime,
        isArabic: isArabic,
      );

      _updateNextPrayer();
      setState(() {
        _isLoading = false;
      });
      setState(() {});

      // Update home widget whenever prayer times are loaded
      try {
        HomeWidgetService.updateHomeScreenWidget()
            .then((_) {
              log('✅ Home widget updated after prayer times loaded');
            })
            .catchError((e) {
              log('⚠️ Failed to update home widget: $e');
            });

        // Also refresh the persistent prayer notification
        PrayerNotificationService()
            .refresh()
            .then((_) {
              log(
                '✅ Persistent prayer notification updated after prayer times loaded',
              );
            })
            .catchError((e) {
              log('⚠️ Failed to update persistent prayer notification: $e');
            });
      } catch (e) {
        log('⚠️ Failed to trigger home widget update: $e');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        // _error = e.toString(); // Commented out
      });
    }
  }

  Future<void> _editPrayerTime(PrayerListItem prayer) async {
    if (prayer.key == 'prayer_last_third') return;

    final timeParts = prayer.time.split(':');
    final initialTime = TimeOfDay(
      hour: int.tryParse(timeParts[0]) ?? 12,
      minute: int.tryParse(timeParts[1]) ?? 0,
    );

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).brightness == Brightness.dark
                ? const ColorScheme.dark(primary: Color(0xFF10B981))
                : const ColorScheme.light(primary: Color(0xFF059669)),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final prefs = await SharedPreferences.getInstance();
      final formattedTime =
          '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
      await prefs.setString('custom_time_${prayer.key}', formattedTime);
      await _loadPrayerTimes(); // Re-trigger load to refresh schedule and UI
    }
  }

  Future<void> _resetPrayerTime(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('custom_time_$key');
    await _loadPrayerTimes();
  }

  void _startNextPrayerTimer() {
    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateNextPrayer();
      } else {
        timer.cancel();
      }
    });
  }

  int _lastSavedMinute = -1;

  void _updateNextPrayer() async {
    if (_prayerTimes == null) return;

    final now = DateTime.now();
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    NextPrayerInfo? nextPrayerInfo;

    for (final prayer in prayers) {
      // Skip Sunrise
      if (prayer.key == 'prayer_sunrise') continue;

      final timeParts = prayer.time.split(':');
      final prayerTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      if (prayerTime.isAfter(now)) {
        final difference = prayerTime.difference(now);
        final hours = difference.inHours;
        final minutes = difference.inMinutes % 60;
        final seconds = difference.inSeconds % 60;

        // Localize the numbers
        final hoursStr = isArabic
            ? toArabicDigits(hours.toString())
            : hours.toString();
        final minutesStr = isArabic
            ? toArabicDigits(minutes.toString())
            : minutes.toString();
        final secondsStr = isArabic
            ? toArabicDigits(seconds.toString())
            : seconds.toString();

        String remaining = '';
        if (hours > 0) remaining += '$hoursStr${'prayer_hours'.tr()} ';
        if (minutes > 0 || hours > 0) {
          remaining += '$minutesStr${'prayer_minutes'.tr()} ';
        }
        remaining += '$secondsStr${'prayer_seconds'.tr()}';

        nextPrayerInfo = NextPrayerInfo(
          name: prayer.name,
          time: prayer.time,
          remaining: remaining,
          key: prayer.key,
        );
        break;
      }
    }

    // If no prayer left today, show tomorrow's Fajr
    if (nextPrayerInfo == null) {
      final String fajrTime = prayers
          .firstWhere(
            (p) => p.key == 'prayer_fajr',
            orElse: () => prayers.first,
          )
          .time;
      final fajrParts = fajrTime.split(':');
      final tomorrowFajr = DateTime(
        now.year,
        now.month,
        now.day + 1,
        int.parse(fajrParts[0]),
        int.parse(fajrParts[1]),
      );

      final difference = tomorrowFajr.difference(now);
      final hours = difference.inHours;
      final minutes = difference.inMinutes % 60;
      final seconds = difference.inSeconds % 60;

      final hoursStr = isArabic
          ? toArabicDigits(hours.toString())
          : hours.toString();
      final minutesStr = isArabic
          ? toArabicDigits(minutes.toString())
          : minutes.toString();
      final secondsStr = isArabic
          ? toArabicDigits(seconds.toString())
          : seconds.toString();

      String remaining = '';
      if (hours > 0) remaining += '$hoursStr${'prayer_hours'.tr()} ';
      if (minutes > 0 || hours > 0) {
        remaining += '$minutesStr${'prayer_minutes'.tr()} ';
      }
      remaining += '$secondsStr${'prayer_seconds'.tr()}';

      nextPrayerInfo = NextPrayerInfo(
        name: 'prayer_fajr'.tr(),
        time: fajrTime,
        remaining: remaining,
        key: 'prayer_fajr',
      );
    }

    setState(() {
      _nextPrayer = nextPrayerInfo;
    });

    // Save to SharedPreferences only if minute changed to avoid disk spam
    if (now.minute != _lastSavedMinute) {
      _lastSavedMinute = now.minute;
      final prefs = await SharedPreferences.getInstance();

      // For home screen, we might want to keep it simple without seconds or with 00 seconds
      // But keeping it consistent is fine if usage allows.
      // However, if home screen doesn't update every second, the seconds will be static "45s".
      // Better to save without seconds for Home Screen if it's static?
      // Or just save it.
      await prefs.setString(
        'next_prayer',
        '${nextPrayerInfo.name} ${'prayer_in'.tr()} ${nextPrayerInfo.remaining}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isArabic = context.locale.languageCode == 'ar';
    log(_userAddress.toString());

    // Check if location is available
    final bool hasLocation =
        _userAddress != null &&
        _userAddress!.isNotEmpty &&
        _userAddress!.first != null &&
        _userAddress!.first!.trim().isNotEmpty;

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: _hasLocationPermission
                ? _buildMainContent(isDark, responsive, hasLocation, isArabic)
                : _buildNoPermissionState(isDark, responsive, isArabic),
          ),
        ),
      ],
    );
  }

  /// Build the empty state when location permission is not granted
  Widget _buildNoPermissionState(
    bool isDark,
    Responsive responsive,
    bool isArabic,
  ) {
    return Column(
      children: [
        // Fixed header at top
        Padding(
          padding: EdgeInsets.all(responsive.sp(24)),
          child: _buildHeader(isDark, responsive),
        ),
        // Centered empty state card
        Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(32)),
              child: Container(
                padding: EdgeInsets.all(responsive.sp(32)),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E293B).withValues(alpha: 0.8)
                      : Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(responsive.radius(24)),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Location icon with decorative background
                    Container(
                      width: responsive.sp(80),
                      height: responsive.sp(80),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF3C7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        FlutterIslamicIcons.locationMosque,
                        size: responsive.iconSize(40),
                        color: const Color(0xFFD97706),
                      ),
                    ),
                    VGap(responsive.sp(24)),
                    // Title
                    Text(
                      'prayer_location_required'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(20),
                        fontWeight: FontWeight.bold,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    VGap(responsive.sp(12)),
                    // Description
                    Text(
                      'prayer_location_required_desc'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(14),
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        color: isDark ? Colors.white60 : Colors.black54,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    VGap(responsive.sp(32)),
                    // Enable Location button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _requestLocationPermission,
                        icon: Icon(
                          FlutterIslamicIcons.mosque,
                          size: responsive.iconSize(20),
                        ),
                        label: Text(
                          'prayer_enable_location'.tr(),
                          style: TextStyle(
                            fontFamily: isArabic
                                ? 'IBM Plex Sans Arabic'
                                : null,
                            fontSize: responsive.fontSize(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.sp(24),
                            vertical: responsive.sp(16),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.radius(16),
                            ),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Build the main content when location permission is granted
  Widget _buildMainContent(
    bool isDark,
    Responsive responsive,
    bool hasLocation,
    bool isArabic,
  ) {
    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      // Only rebuild when state type changes
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType,
      builder: (context, state) {
        if (state is PrayerTimesLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is PrayerTimesError) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(responsive.sp(32)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(responsive.sp(24)),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      size: responsive.iconSize(64),
                      color: Colors.redAccent,
                    ),
                  ),
                  VGap(responsive.sp(24)),
                  Text(
                    'errors_network'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsive.fontSize(18),
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  VGap(responsive.sp(12)),
                  Text(
                    'errors_try_again'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsive.fontSize(14),
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  VGap(responsive.sp(32)),
                  ElevatedButton.icon(
                    onPressed: () {
                      _loadCoordinates();
                      _loadAddress();
                      _loadPrayerTimes();
                    },
                    icon: Icon(
                      FlutterIslamicIcons.quran,
                      size: responsive.iconSize(20),
                    ),
                    label: Text(
                      'common_retry'.tr(),
                      style: TextStyle(
                        fontFamily: "IBM Plex Sans Arabic",
                        fontSize: responsive.fontSize(14),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.sp(32),
                        vertical: responsive.sp(16),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          responsive.radius(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (state is PrayerTimesLoaded) {
          // If location is not available, show header at top and big unavailable card
          if (!hasLocation) {
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(responsive.sp(24)),
                  child: _buildHeader(isDark, responsive),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(responsive.sp(24)),
                      child: _buildLocationUnavailableCard(isDark, responsive),
                    ),
                  ),
                ),
              ],
            );
          }

          // If location is available, show everything
          final isLandscape = responsive.isLandscape;

          if (isLandscape) {
            // LANDSCAPE LAYOUT - Compact & Fixed
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 8.0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column - Summary
                  Expanded(
                    flex: 5, // Slightly less width for summary
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeader(isDark, responsive),
                          const SizedBox(height: 12),
                          if (_prayerTimes != null) ...[
                            _buildLocationCard(
                              isDark,
                              state.prayerResponseEntity.timezone,
                              responsive,
                            ),
                            const SizedBox(height: 10),
                            _buildQiblaButton(isDark, responsive),
                            const SizedBox(height: 10),
                            //  _buildMosqueFinderButton(isDark, responsive),
                          ],
                          const SizedBox(height: 12),
                          if (_nextPrayer != null)
                            _buildNextPrayerCard(isDark, responsive),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Right column - Prayer Times List & Quote
                  Expanded(
                    flex: 6, // Slightly more width for list
                    child: _prayerTimes != null
                        ? Column(
                            children: [
                              Expanded(
                                child: ListView(
                                  padding: EdgeInsets.zero,
                                  children: [
                                    _buildPrayerTimesList(isDark, responsive),
                                    const SizedBox(height: 12),
                                    _buildQuoteCard(isDark, responsive),
                                    const SizedBox(height: 12),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            );
          }

          // PORTRAIT LAYOUT
          return Padding(
            padding: EdgeInsets.all(responsive.sp(24)),
            child: Column(
              children: [
                _buildHeader(isDark, responsive),
                VGap(responsive.sp(24)),
                Expanded(
                  child: ListView(
                    children: [
                      if (_prayerTimes != null) ...[
                        _buildLocationCard(
                          isDark,
                          state.prayerResponseEntity.timezone,
                          responsive,
                        ),
                        VGap(responsive.sp(12)),
                        _buildQiblaButton(isDark, responsive),
                        VGap(responsive.sp(12)),
                        // _buildMosqueFinderButton(isDark, responsive),
                        VGap(responsive.sp(16)),
                      ],
                      if (_nextPrayer != null) ...[
                        _buildNextPrayerCard(isDark, responsive),
                        VGap(responsive.sp(16)),
                      ],
                      if (_isLoading && _prayerTimes == null) ...[
                        _buildLoadingCard(isDark, responsive),
                        VGap(responsive.sp(16)),
                      ],
                      if (_prayerTimes != null) ...[
                        _buildPrayerTimesList(isDark, responsive),
                        VGap(responsive.sp(24)),
                        _buildQuoteCard(isDark, responsive),
                      ],
                      VGap(responsive.sp(100)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive) {
    final isLandscape = responsive.isLandscape;
    final isArabic = context.locale.languageCode == 'ar';

    // Get Hijri date from prayer times if available
    String hijriDateStr = '';
    if (_prayerTimes != null && _prayerTimes!.date.hijriDay != null) {
      hijriDateStr = _prayerTimes!.date.getFormattedHijriDate(
        isArabic: isArabic,
      );
    }

    return FadeTransition(
      opacity: _animationController,
      child: Row(
        children: [
          AppBackButton(
            onPressed: () => Navigator.of(context).pop(),
            size: isLandscape ? 20 : responsive.iconSize(22),
            color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'navigation_prayer_times'.tr(),
                    style: TextStyle(
                      // Landscape: Fixed small size
                      fontSize: isLandscape ? 18 : responsive.fontSize(24),
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF065F46),
                    ),
                  ),
                ),
                Text(
                  '${'common_today'.tr()} • ${DateFormat('EEEE, MMMM d', context.locale.toString()).format(DateTime.now())}',
                  style: TextStyle(
                    fontSize: isLandscape ? 12 : responsive.fontSize(14),
                    color: isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF059669),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hijriDateStr.isNotEmpty)
                  Text(
                    hijriDateStr,
                    style: TextStyle(
                      fontSize: isLandscape ? 11 : responsive.fontSize(13),
                      color: isDark
                          // ignore: deprecated_member_use
                          ? const Color(0xFF34D399).withOpacity(0.8)
                          // ignore: deprecated_member_use
                          : const Color(0xFF059669).withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: _isLoading ? null : _backToCurrentLocation,
            icon: RotationTransition(
              turns: _locationSpinController,
              child: Icon(
                Icons.my_location_rounded,
                size: isLandscape ? 22 : responsive.iconSize(24),
                color: _isLoading
                    ? (isDark
                          ? const Color(0xFF6EE7B7).withValues(alpha: 0.5)
                          : const Color(0xFF047857).withValues(alpha: 0.5))
                    : (isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF047857)),
              ),
            ),
            tooltip: 'prayer_tooltip_use_current_location'.tr(),
          ),
          IconButton(
            onPressed: _showSearchDialog,
            icon: Icon(
              Icons.search_rounded,
              size: isLandscape ? 22 : responsive.iconSize(24),
              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
            ),
            tooltip: 'prayer_tooltip_search_location'.tr(),
          ),
          IconButton(
            onPressed: _setCurrentLocationAsDefault,
            icon: Icon(
              Icons.push_pin,
              size: isLandscape ? 22 : responsive.iconSize(24),
              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
            ),
            tooltip: 'prayer_tooltip_set_default_location'.tr(),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => _SearchLocationDialog(
        isDark: Theme.of(context).brightness == Brightness.dark,
        onPlaceSelected: (place) async {
          setState(() {
            _isLoading = true;
          });

          // Update user position
          final newPosition = Position(
            longitude: place.lon,
            latitude: place.lat,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          );

          userPosition = newPosition;

          // Parse address components
          final parts = place.displayName.split(',');
          final city = parts.isNotEmpty
              ? parts.first.trim()
              : place.displayName;
          final country = parts.length > 1 ? parts.last.trim() : '';

          _userAddress = [city, country];

          // Load prayer times for new location
          await _loadPrayerTimes(position: newPosition);

          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        },
      ),
    );
  }

  Future<void> _backToCurrentLocation() async {
    // Prevent multiple taps while loading
    if (_isLoading) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyUseDefaultLocation, false);

      if (mounted) {
        setState(() {
          _useDefaultLocation = false;
          _isLoading = true;
        });
        _locationSpinController.repeat();
      } else {
        _useDefaultLocation = false;
      }

      // Step 1: Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Prompt user to enable GPS
        await Geolocator.openLocationSettings();
        // Wait a moment and re-check
        await Future.delayed(const Duration(seconds: 2));
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          // User did not enable, abort
          return;
        }
      }

      // Step 2: Check permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        // Open app settings so user can grant from there
        await Geolocator.openAppSettings();
        return;
      }

      if (permission == LocationPermission.denied) {
        // User declined permission again
        if (mounted) {
          setState(() => _hasLocationPermission = false);
        }
        return;
      }

      // Step 3: Permission granted — update state
      if (mounted) {
        setState(() => _hasLocationPermission = true);
      }

      // Step 4: Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 15));

      if (mounted) {
        setState(() => userPosition = position);
      }
      await locationService.saveCachedPosition(position);

      // Step 5: Refresh prayer times immediately
      await _loadPrayerTimes(position: position);
      _startNextPrayerTimer();

      // Step 6: Reverse-geocode address in background
      unawaited(() async {
        final resolved = await _loadAddressForPosition(position);
        if (!resolved) {
          await _loadAddress();
        }
      }());
    } catch (e) {
      log('Error switching to current location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _locationSpinController.stop();
        _locationSpinController.reset();
      }
    }
  }

  Future<bool> _loadAddressForPosition(Position position) async {
    try {
      final locale = context.locale;
      final isArabic = locale.languageCode == 'ar';
      await setLocaleIdentifier(locale.toString());
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 10));

      if (placemarks.isEmpty) return false;

      final place = placemarks.first;
      final separator = isArabic ? ' ، ' : ', ';

      final line1 = [
        place.locality,
        place.subAdministrativeArea,
      ].where((e) => e != null && e.trim().isNotEmpty).join(separator);

      final line2 = [
        place.administrativeArea,
        place.country,
      ].where((e) => e != null && e.trim().isNotEmpty).join(separator);

      if (mounted) {
        setState(() {
          _userAddress = [line1, line2];
        });
      } else {
        _userAddress = [line1, line2];
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_user_city', line1);
      await prefs.setString('cached_user_country', line2);
      if (_prayerTimes != null) {
        await prefs.setString('cached_user_timezone', _prayerTimes!.timezone);
      }

      return true;
    } catch (e) {
      log('Error loading address for position: $e');
      return false;
    }
  }

  Future<void> _setCurrentLocationAsDefault() async {
    if (userPosition == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // Save current location as default
      await prefs.setDouble('default_latitude', userPosition!.latitude);
      await prefs.setDouble('default_longitude', userPosition!.longitude);
      await prefs.setBool(_keyUseDefaultLocation, true);

      // ALSO save to cached location that the widget reads
      await prefs.setDouble('cached_latitude', userPosition!.latitude);
      await prefs.setDouble('cached_longitude', userPosition!.longitude);

      if (mounted) {
        setState(() {
          _useDefaultLocation = true;
        });
      } else {
        _useDefaultLocation = true;
      }

      // Save address if available
      if (_userAddress != null && _userAddress!.isNotEmpty) {
        if (_userAddress!.isNotEmpty) {
          await prefs.setString('default_city', _userAddress![0] ?? '');
        }
        if (_userAddress!.length > 1) {
          await prefs.setString('default_country', _userAddress![1] ?? '');
        }
        // ALSO save to user_address that the widget reads
        await prefs.setStringList(
          'user_address',
          _userAddress!.map((e) => e ?? '').toList(),
        );
      }

      // Schedule prayer notifications for this location
      if (_prayerTimes != null) {
        final isArabic = context.locale.languageCode == 'ar';
        final notificationService = NotificationService();
        await notificationService.schedulePrayerNotifications(
          fajr: _prayerTimes!.timings.fajr,
          dhuhr: _prayerTimes!.timings.dhuhr,
          asr: _prayerTimes!.timings.asr,
          maghrib: _prayerTimes!.timings.maghrib,
          isha: _prayerTimes!.timings.isha,
          isArabic: isArabic,
        );
      }

      // Update home widget with new location
      try {
        await HomeWidgetService.updateHomeScreenWidget();
        log('✅ Home widget updated with new default location');
      } catch (e) {
        log('⚠️ Failed to update home widget: $e');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'common_location_saved'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      log('Error saving default location: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'common_error'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Widget _buildLocationCard(
    bool isDark,
    String timezone,
    Responsive responsive,
  ) {
    final isLandscape = responsive.isLandscape;
    final bool hasLocation =
        _userAddress != null &&
        _userAddress!.isNotEmpty &&
        _userAddress!.first != null &&
        _userAddress!.first!.trim().isNotEmpty;

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
              curve: const Interval(0, 1.0, curve: Curves.easeOut),
            ),
          ),
      child: Container(
        // Compact padding in landscape
        padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 12 : responsive.sp(20),
          vertical: isLandscape ? 8 : responsive.sp(16),
        ),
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
        ),
        child: hasLocation
            ? Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(
                      isLandscape ? 8 : responsive.sp(12),
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(14),
                      ),
                    ),
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      color: Colors.white,
                      // Smaller icon in landscape
                      size: isLandscape ? 18 : responsive.iconSize(24),
                    ),
                  ),
                  SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${_userAddress![0]!}${'common_comma'.tr()}${_userAddress![1]!}",
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            // Smaller font in landscape
                            fontSize: isLandscape
                                ? 15
                                : responsive.fontSize(18),
                          ),
                        ),
                        SizedBox(height: responsive.sp(4)),
                        Row(
                          children: [
                            Icon(
                              FlutterIslamicIcons.ramadan,
                              size: isLandscape ? 12 : responsive.iconSize(14),
                              color: isDark
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFF059669),
                            ),
                            SizedBox(width: responsive.sp(4)),
                            Flexible(
                              child: Text(
                                timezone,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                  fontSize: isLandscape
                                      ? 11
                                      : responsive.fontSize(13),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if ((_userAddress?.length ?? 0) > 2) ...[
                              Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: responsive.sp(8),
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
                              Flexible(
                                child: Text(
                                  _userAddress![2] ?? '',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                    fontSize: isLandscape
                                        ? 11
                                        : responsive.fontSize(13),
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
                  Container(
                    padding: EdgeInsets.all(isLandscape ? 4 : responsive.sp(8)),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      color: const Color(0xFF10B981),
                      size: isLandscape ? 16 : responsive.iconSize(20),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(
                      isLandscape ? 8 : responsive.sp(12),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      FlutterIslamicIcons.locationMosque,
                      color: const Color(0xFFF59E0B),
                      size: isLandscape ? 18 : responsive.iconSize(24),
                    ),
                  ),
                  SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
                  Expanded(
                    child: Text(
                      'prayer_location_unavailable'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontSize: isLandscape ? 14 : responsive.fontSize(16),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await _loadCoordinates();
                      await _loadAddress();
                      _loadPrayerTimes();
                    },
                    child: Text(
                      'common_retry'.tr(),
                      style: TextStyle(
                        color: const Color(0xFFF59E0B),
                        fontWeight: FontWeight.bold,
                        fontSize: isLandscape ? 12 : responsive.fontSize(14),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Build big informative card when location is unavailable
  Widget _buildLocationUnavailableCard(bool isDark, Responsive responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.sp(32)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF92400E).withValues(alpha: 0.2),
                  const Color(0xFFF59E0B).withValues(alpha: 0.1),
                ]
              : [const Color(0xFFFEF3C7), const Color(0xFFFDE68A)],
        ),
        borderRadius: BorderRadius.circular(responsive.radius(24)),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon
          Container(
            padding: EdgeInsets.all(responsive.sp(20)),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              FlutterIslamicIcons.locationMosque,
              size: responsive.iconSize(64),
              color: const Color(0xFFF59E0B),
            ),
          ),
          VGap(responsive.sp(24)),
          // Title
          Text(
            'prayer_location_unavailable'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(24),
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF92400E),
            ),
          ),
          VGap(responsive.sp(12)),
          // Description
          Text(
            'prayer_turn_on_location'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(16),
              color: isDark ? Colors.white70 : const Color(0xFF78350F),
              height: 1.5,
            ),
          ),
          VGap(responsive.sp(32)),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await _loadCoordinates();
                    await _loadAddress();
                    _loadPrayerTimes();
                  },
                  icon: Icon(Icons.refresh, size: responsive.iconSize(20)),
                  label: Text(
                    'common_retry'.tr(),
                    style: TextStyle(
                      fontFamily: "IBM Plex Sans Arabic",
                      fontSize: responsive.fontSize(16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: responsive.sp(16)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        responsive.radius(16),
                      ),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          VGap(responsive.sp(16)),
          // Info text
          Container(
            padding: EdgeInsets.all(responsive.sp(16)),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(responsive.radius(12)),
            ),
            child: Row(
              children: [
                Icon(
                  FlutterIslamicIcons.mosque,
                  size: responsive.iconSize(20),
                  color: const Color(0xFFF59E0B),
                ),
                SizedBox(width: responsive.sp(12)),
                Expanded(
                  child: Text(
                    'prayer_location_help'.tr(),
                    style: TextStyle(
                      fontSize: responsive.fontSize(14),
                      color: isDark ? Colors.white60 : const Color(0xFF78350F),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQiblaButton(bool isDark, Responsive responsive) {
    final isLandscape = responsive.isLandscape;
    final isArabic = context.locale.languageCode == 'ar';

    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const QiblaScreen()));
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 16 : responsive.sp(20),
          vertical: isLandscape ? 14 : responsive.sp(16),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF064E3B), const Color(0xFF065F46)]
                : [const Color(0xFF059669), const Color(0xFF10B981)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isLandscape ? 10 : responsive.sp(12)),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(responsive.radius(12)),
              ),
              child: Icon(
                FlutterIslamicIcons.qibla,
                color: Colors.white,
                size: isLandscape ? 22 : responsive.iconSize(26),
              ),
            ),
            SizedBox(width: isLandscape ? 14 : responsive.sp(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'qibla_title'.tr(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      fontSize: isLandscape ? 15 : responsive.fontSize(17),
                    ),
                  ),
                  SizedBox(height: responsive.sp(2)),
                  Text(
                    'qibla_subtitle'.tr(),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      fontSize: isLandscape ? 12 : responsive.fontSize(13),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              FlutterIslamicIcons.crescentMoon,
              color: Colors.white.withValues(alpha: 0.8),
              size: isLandscape ? 16 : responsive.iconSize(18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextPrayerCard(bool isDark, Responsive responsive) {
    // Add null check to prevent platform exception
    if (_nextPrayer == null) {
      return const SizedBox.shrink();
    }

    final isLandscape = responsive.isLandscape;
    final nextPrayer = _nextPrayer!; // Safe to use after null check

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
          borderRadius: BorderRadius.circular(responsive.radius(24)),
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
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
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
                          fontFamily: 'IBM Plex Sans Arabic',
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
                                _formatTime12Hour(
                                  nextPrayer.time,
                                  localize: true,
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
                        constraints: BoxConstraints(
                          maxWidth: responsive.sp(200),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 12 : responsive.sp(16),
                          vertical: isLandscape ? 4 : responsive.sp(8),
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFD4AF37).withValues(alpha: 0.3),
                              const Color(0xFFD4AF37).withValues(alpha: 0.1),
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
                              color: const Color(0xFFD4AF37),
                              size: isLandscape ? 12 : responsive.iconSize(16),
                            ),
                            SizedBox(width: responsive.sp(6)),
                            Flexible(
                              child: Text(
                                '${'prayer_in'.tr()} ${nextPrayer.remaining}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isLandscape
                                      ? 10
                                      : responsive.fontSize(12),
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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

  // Commented out unused method - keeping for future use
  // Widget _buildErrorCard(bool isDark, Responsive responsive) {
  //   // Add null check to prevent platform exception
  //   if (_error == null) {
  //     return const SizedBox.shrink();
  //   }

  //   return Container(
  //     padding: EdgeInsets.all(responsive.sp(16)),
  //     decoration: BoxDecoration(
  //       color: isDark
  //           ? const Color(0xFF7F1D1D).withAlpha(51)
  //           : const Color(0xFFFEF2F2),
  //       borderRadius: BorderRadius.circular(responsive.radius(16)),
  //       border: Border.all(
  //         color: isDark ? const Color(0xFF991B1B) : const Color(0xFFFECACA),
  //       ),
  //     ),
  //     child: Column(
  //       children: [
  //         Text(
  //           _error!,
  //           style: TextStyle(
  //             color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
  //             fontSize: responsive.fontSize(14),
  //           ),
  //           textAlign: TextAlign.center,
  //         ),
  //         SizedBox(height: responsive.sp(12)),
  //         ElevatedButton(
  //           onPressed: _loadPrayerTimes,
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: isDark
  //                 ? const Color(0xFF991B1B)
  //                 : Colors.red.shade100,
  //             foregroundColor: isDark
  //                 ? const Color(0xFFFCA5A5)
  //                 : const Color(0xFFB91C1C),
  //           ),
  //           child: Text('common.retry'.tr()),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildLoadingCard(bool isDark, Responsive responsive) {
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
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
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

  Widget _buildPrayerTimesList(bool isDark, Responsive responsive) {
    return Column(
      children: prayers.asMap().entries.map((entry) {
        final index = entry.key;
        final prayer = entry.value;
        final status = _getPrayerStatus(prayer.name, prayer.time);
        final isLandscape = responsive.isLandscape;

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
            // Reduced spacing in landscape
            padding: EdgeInsets.only(
              bottom: isLandscape ? 8 : responsive.sp(12),
            ),
            child: GestureDetector(
              onTap: () =>
                  _showPrayerBenefitDialog(prayer, status, isDark, responsive),
              child: _buildPrayerCard(prayer, status, isDark, responsive),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrayerCard(
    PrayerListItem prayer,
    PrayerStatus status,
    bool isDark,
    Responsive responsive,
  ) {
    final isNext = status == PrayerStatus.next;
    final isPassed = status == PrayerStatus.passed;
    final isLandscape = responsive.isLandscape;

    // Islamic-styled prayer tile
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 12 : responsive.sp(16),
        vertical: isLandscape ? 8 : responsive.sp(14),
      ),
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
        borderRadius: BorderRadius.circular(responsive.radius(16)),
        border: Border.all(
          color: isNext
              ? (isDark
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.5)
                    : const Color(0xFF10B981))
              : isPassed
              ? (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade300)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200),
          width: isNext ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Prayer icon with ornament
          Stack(
            children: [
              Container(
                width: isLandscape ? 36 : responsive.sp(50),
                height: isLandscape ? 36 : responsive.sp(50),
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
                  borderRadius: BorderRadius.circular(responsive.radius(14)),
                  border: Border.all(
                    color: isNext
                        ? const Color(0xFFD4AF37).withValues(alpha: 0.5)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  prayer.icon,
                  color: isNext
                      ? Colors.white
                      : isPassed
                      ? (isDark ? Colors.grey.shade500 : Colors.grey.shade500)
                      : (isDark ? Colors.white60 : Colors.grey.shade600),
                  size: isLandscape ? 20 : responsive.iconSize(24),
                ),
              ),
              if (isPassed)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: EdgeInsets.all(isLandscape ? 2 : responsive.sp(3)),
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
                    child: Icon(
                      FlutterIslamicIcons.mosque,
                      color: Colors.white,
                      size: isLandscape ? 8 : responsive.iconSize(10),
                    ),
                  ),
                ),
              if (isNext)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    width: isLandscape ? 10 : responsive.sp(14),
                    height: isLandscape ? 10 : responsive.sp(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF064E3B) : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: isLandscape ? 12 : responsive.sp(16)),

          // Prayer name and description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.name,
                  style: TextStyle(
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    // Smaller font in landscape
                    fontSize: isNext
                        ? (isLandscape ? 16 : responsive.fontSize(18))
                        : (isLandscape ? 14 : responsive.fontSize(16)),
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
                SizedBox(height: responsive.sp(2)),
                Text(
                  prayer.description,
                  style: TextStyle(
                    fontSize: isLandscape ? 10 : responsive.fontSize(12),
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
              Container(
                padding: isNext
                    ? EdgeInsets.symmetric(
                        horizontal: isLandscape ? 8 : responsive.sp(12),
                        vertical: isLandscape ? 4 : responsive.sp(6),
                      )
                    : EdgeInsets.zero,
                decoration: isNext
                    ? BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFD4AF37).withValues(alpha: 0.2),
                            const Color(0xFFD4AF37).withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          responsive.radius(12),
                        ),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                        ),
                      )
                    : null,
                child: Text(
                  _formatTime12Hour(prayer.time, localize: true),
                  style: TextStyle(
                    // Smaller font in landscape
                    fontSize: isNext
                        ? (isLandscape ? 16 : responsive.fontSize(20))
                        : (isLandscape ? 14 : responsive.fontSize(17)),
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                    fontFamily: 'monospace',
                    color: isNext
                        ? (isDark
                              ? const Color(0xFFD4AF37)
                              : const Color(0xFF047857))
                        : isPassed
                        ? (isDark ? Colors.grey.shade600 : Colors.grey.shade500)
                        : (isDark ? Colors.white70 : Colors.black87),
                    // decoration: isPassed ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              SizedBox(height: isLandscape ? 4 : responsive.sp(6)),

              // Status badge
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isLandscape ? 8 : responsive.sp(10),
                  vertical: isLandscape ? 2 : responsive.sp(4),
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
                  borderRadius: BorderRadius.circular(responsive.radius(20)),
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
                      Icon(
                        FlutterIslamicIcons.ramadan,
                        color: Colors.white,
                        size: isLandscape ? 10 : responsive.iconSize(12),
                      ),
                      SizedBox(width: responsive.sp(4)),
                    ] else if (isPassed) ...[
                      Icon(
                        FlutterIslamicIcons.mosque,
                        color: isDark
                            ? Colors.grey.shade500
                            : Colors.grey.shade600,
                        size: isLandscape ? 10 : responsive.iconSize(12),
                      ),
                      SizedBox(width: responsive.sp(4)),
                    ],
                    Text(
                      isNext
                          ? 'prayer_next'.tr()
                          : isPassed
                          ? 'prayer_passed'.tr()
                          : 'prayer_upcoming'.tr(),
                      style: TextStyle(
                        fontSize: isLandscape ? 9 : responsive.fontSize(10),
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
          if (prayer.key != 'prayer_last_third') ...[
            SizedBox(width: isLandscape ? 8 : responsive.sp(12)),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editPrayerTime(prayer),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.edit_rounded,
                      size: isLandscape ? 16 : responsive.iconSize(18),
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ),
                if (prayer.isCustomized) ...[
                  SizedBox(height: responsive.sp(4)),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _resetPrayerTime(prayer.key),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.restore_rounded,
                        size: isLandscape ? 16 : responsive.iconSize(18),
                        color: Colors.redAccent.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showPrayerBenefitDialog(
    PrayerListItem prayer,
    PrayerStatus status,
    bool isDark,
    Responsive responsive,
  ) {
    // Skip if it's sunrise (not technically a prayer in this context)
    if (prayer.key == 'prayer_sunrise') return;

    const goldAccent = Color(0xFFD4AF37);
    const primaryGreen = Color(0xFF10B981);

    String stateMessage = '';
    switch (status) {
      case PrayerStatus.passed:
        stateMessage = 'prayer_state_missed'.tr();
        break;
      case PrayerStatus.next:
        stateMessage = 'prayer_state_next'.tr();
        break;
      case PrayerStatus.upcoming:
        stateMessage = 'prayer_state_future'.tr();
        break;
    }

    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        final isDialogLandscape = size.width > size.height;

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isDialogLandscape ? 500 : 400,
              maxHeight: isDialogLandscape
                  ? size.height * 0.85
                  : size.height * 0.7,
            ),
            padding: EdgeInsets.all(isDialogLandscape ? 16 : responsive.sp(24)),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              borderRadius: BorderRadius.circular(responsive.radius(24)),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : primaryGreen.withValues(alpha: 0.1),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prayer.name,
                              style: TextStyle(
                                fontSize: isDialogLandscape
                                    ? 18
                                    : responsive.fontSize(22),
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : primaryGreen,
                              ),
                            ),
                            Text(
                              _formatTime12Hour(prayer.time, localize: true),
                              style: TextStyle(
                                fontSize: isDialogLandscape
                                    ? 12
                                    : responsive.fontSize(14),
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          size: isDialogLandscape
                              ? 18
                              : responsive.iconSize(20),
                        ),
                        color: isDark ? Colors.white30 : Colors.black26,
                      ),
                    ],
                  ),
                  Divider(
                    height: isDialogLandscape ? 20 : responsive.sp(32),
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.05),
                  ),

                  // Benefit
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(
                      isDialogLandscape ? 12 : responsive.sp(16),
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${prayer.key}_benefit'.tr(),
                          style: TextStyle(
                            fontSize: isDialogLandscape
                                ? 12
                                : responsive.fontSize(14),
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white70 : Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isDialogLandscape ? 12 : responsive.sp(20)),

                  // Hadith
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FlutterIslamicIcons.quran,
                            color: goldAccent,
                            size: isDialogLandscape ? 16 : 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'prayer_hadith'.tr(),
                            style: TextStyle(
                              fontSize: isDialogLandscape
                                  ? 10
                                  : responsive.fontSize(12),
                              fontWeight: FontWeight.bold,
                              color: goldAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        // Show Friday hadith if it's Friday and prayer is Dhuhr/Jumuah
                        (DateTime.now().weekday == DateTime.friday &&
                                (prayer.key == 'prayer_dhuhr' ||
                                    prayer.key == 'prayer_jumuah'))
                            ? 'prayer_friday_hadith'.tr()
                            : '${prayer.key}_hadith'.tr(),
                        style: TextStyle(
                          fontSize: isDialogLandscape
                              ? 12
                              : responsive.fontSize(14),
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white60 : Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        // Show Friday hadith source if it's Friday and prayer is Dhuhr/Jumuah
                        (DateTime.now().weekday == DateTime.friday &&
                                (prayer.key == 'prayer_dhuhr' ||
                                    prayer.key == 'prayer_jumuah'))
                            ? '${'prayer_hadith_source'.tr()}: ${'prayer_friday_hadith_source'.tr()}'
                            : '${'prayer_hadith_source'.tr()}: ${'${prayer.key}_source'.tr()}',
                        style: TextStyle(
                          fontSize: isDialogLandscape
                              ? 9
                              : responsive.fontSize(10),
                          color: isDark ? Colors.white24 : Colors.black26,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isDialogLandscape ? 12 : responsive.sp(20)),

                  // State Message
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDialogLandscape ? 10 : responsive.sp(12),
                      vertical: isDialogLandscape ? 6 : responsive.sp(8),
                    ),
                    decoration: BoxDecoration(
                      color: goldAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(responsive.radius(8)),
                      border: Border.all(
                        color: goldAccent.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      stateMessage,
                      style: TextStyle(
                        fontSize: isDialogLandscape
                            ? 10
                            : responsive.fontSize(12),
                        color: isDark
                            ? goldAccent.withValues(alpha: 0.8)
                            : Colors.brown,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuoteCard(bool isDark, Responsive responsive) {
    final isLandscape = responsive.isLandscape;
    final primaryGreen = isDark
        ? const Color(0xFF10B981)
        : const Color(0xFF047857);
    const goldAccent = Color(0xFFD4AF37);

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animationController,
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

  PrayerStatus _getPrayerStatus(String prayerName, String prayerTime) {
    if (_nextPrayer?.name == prayerName) {
      return PrayerStatus.next;
    }

    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    final timeParts = prayerTime.split(':');
    final prayerMinutes =
        int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);

    // Special handling for last third of night:
    // Night spans from Isha → Fajr (next day), so we must NOT mark it
    // as "passed" simply because midnight has passed.
    // Find the prayer that triggered this call
    final matchingPrayer = prayers.where((p) => p.name == prayerName);
    if (matchingPrayer.isNotEmpty && matchingPrayer.first.key == 'prayer_last_third') {
      return _getLastThirdStatus();
    }

    if (prayerMinutes < currentMinutes) {
      return PrayerStatus.passed;
    }

    return PrayerStatus.upcoming;
  }

  /// Determine the status of the last third of the night.
  /// Night = Isha → Fajr(next day). Last third = Isha + 2/3 * nightDuration.
  /// We must NOT rely on midnight as a day boundary.
  PrayerStatus _getLastThirdStatus() {
    try {
      final now = DateTime.now();

      // Get Isha and Fajr times
      final ishaPrayer = prayers.firstWhere((p) => p.key == 'prayer_isha');
      final fajrPrayer = prayers.firstWhere((p) => p.key == 'prayer_fajr');
      final lastThirdPrayer = prayers.firstWhere((p) => p.key == 'prayer_last_third');

      final ishaParts = ishaPrayer.time.split(':');
      final fajrParts = fajrPrayer.time.split(':');
      final lastThirdParts = lastThirdPrayer.time.split(':');

      final ishaMinutes = int.parse(ishaParts[0]) * 60 + int.parse(ishaParts[1]);
      final fajrMinutes = int.parse(fajrParts[0]) * 60 + int.parse(fajrParts[1]);
      final lastThirdMinutes = int.parse(lastThirdParts[0]) * 60 + int.parse(lastThirdParts[1]);
      final currentMinutes = now.hour * 60 + now.minute;

      // Normalize everything relative to Isha as "start of night".
      // Fajr is always < Isha in clock terms (e.g., Isha 20:00, Fajr 05:00).
      // Add 24h (1440 min) to values that wrapped past midnight.
      int normalizeFajr = fajrMinutes < ishaMinutes
          ? fajrMinutes + 1440
          : fajrMinutes;
      int normalizeLastThird = lastThirdMinutes < ishaMinutes
          ? lastThirdMinutes + 1440
          : lastThirdMinutes;
      int normalizeCurrent = currentMinutes < ishaMinutes
          ? currentMinutes + 1440
          : currentMinutes;

      // Before Isha in real clock AND also before Fajr?
      // This means daytime — after Fajr but before Isha.
      if (currentMinutes >= fajrMinutes && currentMinutes < ishaMinutes) {
        // Daytime: last third has passed (it ended at Fajr)
        return PrayerStatus.passed;
      }

      // Now we are in the night period (after Isha or before Fajr).
      if (normalizeCurrent >= ishaMinutes && normalizeCurrent < normalizeLastThird) {
        // Between Isha and last third start → upcoming
        return PrayerStatus.upcoming;
      }

      if (normalizeCurrent >= normalizeLastThird && normalizeCurrent < normalizeFajr) {
        // Inside last third → next/active
        return PrayerStatus.next;
      }

      // After Fajr (normalized) → passed
      return PrayerStatus.passed;
    } catch (e) {
      // Fallback to default behavior
      return PrayerStatus.upcoming;
    }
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

  // Commented out unused method - keeping for future use
  // Widget _buildMosqueFinderButton(bool isDark, Responsive responsive) {
  //   final isLandscape = responsive.isLandscape;
  //   final isArabic = context.locale.languageCode == 'ar';
  //   return Container(
  //     margin: EdgeInsets.zero,
  //     decoration: BoxDecoration(
  //       color: isDark ? const Color(0xFF1E293B) : Colors.white,
  //       borderRadius: BorderRadius.circular(
  //         responsive.radius(isLandscape ? 12 : 16),
  //       ),
  //       border: Border.all(
  //         color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.1),
  //       ),
  //     ),
  //     child: Material(
  //       color: Colors.transparent,
  //       child: InkWell(
  //         borderRadius: BorderRadius.circular(
  //           responsive.radius(isLandscape ? 12 : 16),
  //         ),
  //         onTap: () {
  //           Navigator.push(
  //             context,
  //             MaterialPageRoute(
  //               builder: (context) => const NearestMosqueScreen(),
  //             ),
  //           );
  //         },
  //         child: Padding(
  //           padding: EdgeInsets.all(isLandscape ? 12 : responsive.sp(16)),
  //           child: Row(
  //             children: [
  //               Container(
  //                 padding: EdgeInsets.all(isLandscape ? 8 : responsive.sp(10)),
  //                 decoration: BoxDecoration(
  //                   color: const Color(0xFF10B981).withValues(alpha: 0.1),
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: Icon(
  //                   FlutterIslamicIcons.mosque,
  //                   color: const Color(0xFF10B981),
  //                   size: isLandscape ? 20 : responsive.iconSize(24),
  //                 ),
  //             ),
  //             SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     'mosque_finder_title'.tr(),
  //                     style: TextStyle(
  //                       fontSize: isLandscape ? 14 : responsive.fontSize(16),
  //                       fontWeight: FontWeight.bold,
  //                       color: isDark ? Colors.white : Colors.black87,
  //                       fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
  //                     ),
  //                   ),
  //                   if (!isLandscape) SizedBox(height: responsive.sp(4)),
  //                   if (!isLandscape)
  //                     Text(
  //                       'find_nearest_mosque'.tr(),
  //                       style: TextStyle(
  //                         fontSize: responsive.fontSize(12),
  //                         color: isDark ? Colors.white60 : Colors.black54,
  //                         fontFamily: isArabic
  //                             ? 'IBM Plex Sans Arabic'
  //                             : null,
  //                       ),
  //                     ),
  //                 ],
  //               ),
  //             ),
  //             Icon(
  //               FlutterIslamicIcons.crescentMoon,
  //               color: isDark ? Colors.white30 : Colors.black26,
  //               size: isLandscape ? 14 : responsive.iconSize(16),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  /// Calculate the start time of the last third of the night.
  /// Night = Isha → Fajr (next day). Last third starts at Isha + 2/3 * nightDuration.
  String _calculateLastThird(String ishaTime, String fajrTime) {
    try {
      final now = DateTime.now();

      final ishaParts = ishaTime.split(':');
      final isha = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(ishaParts[0]),
        int.parse(ishaParts[1]),
      );

      final fajrParts = fajrTime.split(':');
      var fajr = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(fajrParts[0]),
        int.parse(fajrParts[1]),
      );

      // Fajr is always the next day relative to Isha
      // e.g. Isha 20:00, Fajr 05:00 — Fajr must be tomorrow
      if (fajr.isBefore(isha) || fajr.isAtSameMomentAs(isha)) {
        fajr = fajr.add(const Duration(days: 1));
      }

      final nightDuration = fajr.difference(isha);
      final twoThirds = Duration(seconds: (nightDuration.inSeconds * 2) ~/ 3);

      final lastThirdStart = isha.add(twoThirds);

      final hour = lastThirdStart.hour.toString().padLeft(2, '0');
      final minute = lastThirdStart.minute.toString().padLeft(2, '0');

      return "$hour:$minute";
    } catch (e) {
      return "00:00";
    }
  }
}

// Data Models

enum PrayerStatus { next, passed, upcoming }

class _SearchLocationDialog extends StatefulWidget {
  final bool isDark;
  final Function(PlaceResult) onPlaceSelected;

  const _SearchLocationDialog({
    required this.isDark,
    required this.onPlaceSelected,
  });

  @override
  State<_SearchLocationDialog> createState() => _SearchLocationDialogState();
}

class _SearchLocationDialogState extends State<_SearchLocationDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<PlaceResult> _results = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await sl<PlaceSearchService>().searchPlace(query);
      if (mounted) {
        setState(() {
          _results = results;
          if (results.isEmpty) {
            _error = 'prayer_no_results_found'.tr();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'prayer_search_failed'.tr();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = widget.isDark ? Colors.white : Colors.black87;
    final hintColor = widget.isDark ? Colors.white38 : Colors.black38;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isLandscape ? 12 : 4),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: isLandscape
              ? MediaQuery.of(context).size.height * 0.8
              : MediaQuery.of(context).size.height * 0.6,
          maxWidth: isLandscape
              ? MediaQuery.of(context).size.width * 0.5
              : double.infinity,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final resultsHeight =
                  (constraints.maxHeight * (isLandscape ? 0.42 : 0.5)).clamp(
                    120.0,
                    300.0,
                  );

              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'prayer_search_location_title'.tr(),
                      style: TextStyle(
                        fontSize: isLandscape ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: isLandscape ? 10 : 16),
                    TextField(
                      controller: _searchController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'prayer_search_city_hint'.tr(),
                        hintStyle: TextStyle(color: hintColor),
                        filled: true,
                        fillColor: widget.isDark
                            ? Colors.black.withValues(alpha: 0.2)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.search,
                            color: widget.isDark
                                ? const Color(0xFF10B981)
                                : const Color(0xFF059669),
                          ),
                          onPressed: _search,
                        ),
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                    SizedBox(height: isLandscape ? 8 : 12),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    if (_results.isNotEmpty)
                      SizedBox(
                        height: resultsHeight,
                        child: ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (context, index) => Divider(
                            color: widget.isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          itemBuilder: (context, index) {
                            final place = _results[index];
                            return ListTile(
                              title: Text(
                                place.displayName,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () {
                                widget.onPlaceSelected(place);
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
