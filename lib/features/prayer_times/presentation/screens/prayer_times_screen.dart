import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/features/prayer_times/presentation/prayer_countdown.dart';
import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/features/home_widget/services/home_widget_service.dart';
import 'package:furqan/core/services/location_permission_handler.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import '../prayer_day.dart';
import '../prayer_list_item.dart';
import '../widgets/prayer_summary.dart';
import '../widgets/prayer_list.dart';
import '../widgets/search_location_dialog.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:furqan/core/widgets/visible_timer.dart';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:furqan/core/services/place_search_service.dart';

part 'prayer_times_parts/prayer_times_location_logic.dart';
part 'prayer_times_parts/prayer_times_header_location.dart';
part 'prayer_times_parts/prayer_location_cards.dart';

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
  bool _manuallySelected = false;
  String? _selectedCountryCode;
  // String? _error; // Comment out - only used in commented _buildErrorCard method
  PrayerResponseEntity? _prayerTimes;
  PrayerListItem? _nextPrayer;
  DateTime? _nextTarget;
  String? get _todayNextKey => DateUtils.isSameDay(_nextTarget, DateTime.now())
      ? _nextPrayer?.key
      : null;
  late UnifiedPrayerTimesRepository _repository;
  final _countdown = ValueNotifier('');
  late LocationService locationService;
  Position? userPosition;
  Placemark? userPlaceMark;
  List<PrayerListItem> prayers = [];
  late final _timer = VisibleTimer(
    const Duration(seconds: 1),
    _updateNextPrayer,
    onStart: _updateNextPrayer,
  );

  List<String?>? _userAddress;
  late AnimationController _locationSpinController;
  int _lastDisplayedMinute = -1;

  void _updateState(VoidCallback fn) {
    if (mounted) {
      setState(fn);
    }
  }

  String formattedDate() {
    final now = DateTime.now();
    return "${now.day}-${now.month}-${now.year}";
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer.update(context, enabled: prayers.isNotEmpty);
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
      if (mounted && _hasLocationPermission) {
        // Load coordinates first, then use the position for prayer times
        final position = await _loadCoordinates();
        await _loadPrayerTimes(position: position);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _locationSpinController.dispose();
    _timer.dispose();
    _countdown.dispose();
    super.dispose();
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
            child:
                _hasLocationPermission ||
                    _manuallySelected ||
                    _useDefaultLocation
                ? _buildMainContent(isDark, responsive, hasLocation, isArabic)
                : _buildNoPermissionState(isDark, responsive, isArabic),
          ),
        ),
      ],
    );
  }
}
