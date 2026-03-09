import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_state.dart';
import 'package:furqan/features/home/data/models/daily_challenge_view.dart';
import 'package:furqan/features/home/presentation/views/today_challenge_list_view.dart';
import 'package:furqan/features/home/presentation/widgets/greeting_user.dart';
import 'package:furqan/features/home/presentation/widgets/quick_access_grid.dart';
import 'package:furqan/features/home/presentation/widgets/stats_cards_row.dart';
import 'package:furqan/features/home/presentation/widgets/streak_card.dart';
import 'package:furqan/features/home/presentation/widgets/next_prayer_card.dart';
import 'package:furqan/features/home/presentation/widgets/today_challenges_preview.dart';
import 'package:furqan/features/home/presentation/widgets/week_row.dart';
import 'package:furqan/features/khatmah/presentation/widgets/khatmah_home_card.dart';
import 'package:furqan/features/home/presentation/widgets/resume_journey_card.dart';
import 'package:furqan/features/ramadan_admonition/presentation/widgets/admonition_home_card.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/constants.dart' as consts;
import 'package:furqan/core/widgets/shimmers/home_shimmer.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

/// --------------------------------------------------------------------------
/// 1. HOME LANDING SCREEN (Dashboard)
/// --------------------------------------------------------------------------

class HomeLandingScreen extends StatefulWidget {
  final VoidCallback onNavigateToChallenges;

  const HomeLandingScreen({super.key, required this.onNavigateToChallenges});

  @override
  State<HomeLandingScreen> createState() => _HomeLandingScreenState();
}

class _HomeLandingScreenState extends State<HomeLandingScreen>
    with SingleTickerProviderStateMixin {
  final prefs = sl<Prefs>();
  String? userName;
  String? userPhoto;
  String? userEmail;
  String? nextPrayerDisplay;

  // Track location to detect changes
  double? _lastLatitude;
  double? _lastLongitude;

  void _updateUserName() {
    final prefs = sl<Prefs>();
    final nameEn = prefs.nameEn;
    final nameAr = prefs.nameAr;
    final photo = prefs.photo;
    final email = prefs.email;

    // Use context locale directly - more reliable
    final isArabic = context.locale.languageCode == 'ar';

    // Use Arabic name if in Arabic locale and it exists, otherwise use English name
    String? displayName;
    if (isArabic) {
      // Arabic locale priority
      if (nameAr != null && nameAr.isNotEmpty) {
        displayName = nameAr;
      } else if (nameEn != null && nameEn.isNotEmpty) {
        displayName = nameEn;
      } else {
        displayName = prefs.name;
      }
    } else {
      // English locale priority
      if (nameEn != null && nameEn.isNotEmpty) {
        displayName = nameEn;
      } else if (nameAr != null && nameAr.isNotEmpty) {
        displayName = nameAr;
      } else {
        displayName = prefs.name;
      }
    }

    log("Locale: ${context.locale.languageCode}, Display name: $displayName");

    if (mounted) {
      setState(() {
        userName = displayName;
        userPhoto = photo;
        userEmail = email;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Load cached prayer data
    _nextPrayerKey = prefs.nextPrayerKey;
    _nextPrayerHours = prefs.nextPrayerHours;
    _nextPrayerMinutes = prefs.nextPrayerMinutes;

    // Defer getUserData to after first frame when context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateUserName();
      _updatePrayerDisplay(); // Format with current locale
    });
    log("koko");
    _fetchPrayerTimes();
  }

  Future<void> _fetchPrayerTimes() async {
    try {
      // Get location service
      final prefsInstance = await SharedPreferences.getInstance();
      final locationService = LocationService(prefsInstance);

      // Determine coordinates to use
      double? latitude;
      double? longitude;

      // FIRST: Check if user has set a default location
      final useDefaultLocation =
          prefsInstance.getBool('use_default_location') ?? false;

      if (useDefaultLocation) {
        // Use the default location set by user
        latitude = prefsInstance.getDouble('cached_latitude');
        longitude = prefsInstance.getDouble('cached_longitude');

        if (latitude != null && longitude != null) {
          log('📍 Using default location: $latitude, $longitude');
        } else {
          // Fallback to old default location keys if cached not available
          latitude = prefsInstance.getDouble('default_latitude');
          longitude = prefsInstance.getDouble('default_longitude');

          if (latitude != null && longitude != null) {
            log('📍 Using default location (fallback): $latitude, $longitude');
          }
        }
      }

      // SECOND: If no default location, check permission and get current location
      if (latitude == null || longitude == null) {
        final permissionGranted = await locationService
            .isLocationPermissionGranted();

        if (!permissionGranted) {
          log(
            '📍 Location permission not granted - skipping prayer times fetch',
          );
          return;
        }

        final position = await locationService.getCurrentLocation();

        if (position != null) {
          latitude = position.latitude;
          longitude = position.longitude;
          log('📍 Using current location: $latitude, $longitude');
        } else {
          // Last resort: try any cached location
          latitude =
              prefsInstance.getDouble('cached_latitude') ?? prefs.userLatitude;
          longitude =
              prefsInstance.getDouble('cached_longitude') ??
              prefs.userLongitude;

          if (latitude != null && longitude != null) {
            log('📍 Using last cached location: $latitude, $longitude');
          }
        }
      }

      // Only fetch if we have valid coordinates
      if (latitude == null || longitude == null) {
        log('📍 No location available - skipping prayer times fetch');
        return;
      }

      // Store current coordinates for change detection
      _lastLatitude = latitude;
      _lastLongitude = longitude;

      // Fetch prayer times using the PrayerTimesCubit
      final now = DateTime.now();
      final formattedDate = "${now.day}-${now.month}-${now.year}";

      if (mounted) {
        // Fetch prayer times
        await context.read<PrayerTimesCubit>().getPrayerTimings(
          formattedDate,
          latitude,
          longitude,
          2, // calculation method
        );

        // Listen to the state to get prayer times and calculate next prayer
        // ignore: use_build_context_synchronously
        final state = context.read<PrayerTimesCubit>().state;
        if (state is PrayerTimesLoaded) {
          _calculateAndSaveNextPrayer(state.prayerResponseEntity);

          // Schedule prayer notifications
          await _schedulePrayerNotifications(state.prayerResponseEntity);
        }
      }
    } catch (e) {
      // Log the error but don't fallback to default location
      log('⚠️ Error fetching prayer times: $e');
    }
  }

  /// Schedule prayer time notifications
  Future<void> _schedulePrayerNotifications(dynamic prayerResponse) async {
    try {
      final timings = prayerResponse.timings;
      final isArabic = context.locale.languageCode == 'ar';

      final notificationService = NotificationService();
      // await notificationService.initialize();

      await notificationService.schedulePrayerNotifications(
        fajr: timings.fajr,
        dhuhr: timings.dhuhr,
        asr: timings.asr,
        maghrib: timings.maghrib,
        isha: timings.isha,
        isArabic: isArabic,
      );

      log('✅ Prayer notifications scheduled from home');

      // 🧪 TEST MODE: Send test notifications every minute for debugging
      // Remove this block after testing is complete
      // await notificationService.scheduleTestPrayerNotificationsEveryMinute(
      //   isArabic: isArabic,
      // );
      // log('🧪 TEST: Prayer notifications scheduled every minute for testing');
    } catch (e) {
      log('⚠️ Error scheduling prayer notifications: $e');
    }
  }

  // Store prayer data for dynamic formatting based on locale
  String? _nextPrayerKey; // e.g., 'prayer_fajr'
  int? _nextPrayerHours;
  int? _nextPrayerMinutes;

  void _calculateAndSaveNextPrayer(dynamic prayerResponse) async {
    try {
      final timings = prayerResponse.timings;
      final now = DateTime.now();
      final currentMinutes = now.hour * 60 + now.minute;

      // List of prayer times in order (keys match localization files)
      final prayers = [
        {'key': 'prayer_fajr', 'time': timings.fajr},
        {'key': 'prayer_dhuhr', 'time': timings.dhuhr},
        {'key': 'prayer_asr', 'time': timings.asr},
        {'key': 'prayer_maghrib', 'time': timings.maghrib},
        {'key': 'prayer_isha', 'time': timings.isha},
      ];

      // Find the next prayer
      for (final prayer in prayers) {
        final timeParts = prayer['time']!.split(':');
        final prayerMinutes =
            int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);

        if (prayerMinutes > currentMinutes) {
          final remainingMinutes = prayerMinutes - currentMinutes;
          final hours = remainingMinutes ~/ 60;
          final minutes = remainingMinutes % 60;

          // Store raw data for locale-aware formatting
          _nextPrayerKey = prayer['key']!;
          _nextPrayerHours = hours;
          _nextPrayerMinutes = minutes;

          // Save raw data to prefs for persistence
          await prefs.saveNextPrayerData(
            prayerKey: _nextPrayerKey!,
            hours: _nextPrayerHours!,
            minutes: _nextPrayerMinutes!,
          );

          _updatePrayerDisplay();
          return;
        }
      }

      // If no prayer left today, show tomorrow's Fajr
      final tomorrowMinutes =
          (24 * 60) -
          currentMinutes +
          (int.parse(timings.fajr.split(':')[0]) * 60 +
              int.parse(timings.fajr.split(':')[1]));
      final hours = tomorrowMinutes ~/ 60;
      final minutes = tomorrowMinutes % 60;

      _nextPrayerKey = 'prayer_fajr';
      _nextPrayerHours = hours;
      _nextPrayerMinutes = minutes;

      // Save raw data to prefs for persistence
      await prefs.saveNextPrayerData(
        prayerKey: _nextPrayerKey!,
        hours: _nextPrayerHours!,
        minutes: _nextPrayerMinutes!,
      );

      _updatePrayerDisplay();
    } catch (e) {
      // If calculation fails, just keep the current value
    }
  }

  /// Updates the prayer display string using current locale
  void _updatePrayerDisplay() {
    if (_nextPrayerKey == null) return;

    final prayerName = _nextPrayerKey!.tr();
    final h = 'prayer_h'.tr();
    final m = 'prayer_m'.tr();
    final inStr = 'prayer_in'.tr();

    String remaining = '';
    if (_nextPrayerHours != null && _nextPrayerHours! > 0) {
      remaining += '${_nextPrayerHours}$h ';
    }
    if (_nextPrayerMinutes != null) {
      remaining += '${_nextPrayerMinutes}$m';
    }

    final display = '$prayerName $inStr $remaining'.trim();

    if (mounted) {
      setState(() {
        nextPrayerDisplay = display;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Refresh user name when locale changes
    _updateUserName();

    // Refresh prayer display with new locale translations
    _updatePrayerDisplay();

    final state = context.read<PrayerTimesCubit>().state;
    if (state is PrayerTimesLoaded) {
      _calculateAndSaveNextPrayer(state.prayerResponseEntity);
    }

    // Check if location has changed and refetch prayer times
    _checkAndRefreshIfLocationChanged();
  }

  /// Check if cached location has changed and refresh prayer times if needed
  Future<void> _checkAndRefreshIfLocationChanged() async {
    try {
      final prefsInstance = await SharedPreferences.getInstance();
      final currentLat = prefsInstance.getDouble('cached_latitude');
      final currentLng = prefsInstance.getDouble('cached_longitude');

      // Check if location has changed
      if (currentLat != null && currentLng != null) {
        if (_lastLatitude != currentLat || _lastLongitude != currentLng) {
          log('📍 Location changed detected - refreshing prayer times');
          await _fetchPrayerTimes();
        }
      }
    } catch (e) {
      log('⚠️ Error checking location change: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = isDark ? Colors.blueGrey[400] : Colors.blueGrey[600];

    return RefreshIndicator(
      onRefresh: () async {
        context.read<HomeCubit>().loadHome();

        await _fetchPrayerTimes();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: BlocConsumer<HomeCubit, HomeState>(
          listener: (context, state) {
            if (state.error != null && state.userDailyProgress != null) {
              SnackBarHelper.showSnackBarOnce(
                context,
                state.error!.tr(),
                backgroundColor: Colors.redAccent,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.radius(10)),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: HomeShimmer());
            }
            if (state.error != null && state.userDailyProgress == null) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(responsive.sp(32)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(responsive.sp(24)),
                        decoration: BoxDecoration(
                          // ignore: deprecated_member_use
                          color: Colors.red.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.error_outline_rounded,
                          size: responsive.iconSize(64),
                          color: Colors.redAccent,
                        ),
                      ),
                      Gap(responsive.sp(24)),
                      Text(
                        state.error!.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: responsive.fontSize(18),
                          fontWeight: FontWeight.w600,
                          // ignore: deprecated_member_use
                          color: textColor.withValues(alpha: 0.9),
                        ),
                      ),
                      Gap(responsive.sp(12)),
                      Text(
                        'errors_try_again'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: responsive.fontSize(14),
                          color: subTextColor,
                        ),
                      ),
                      Gap(responsive.sp(32)),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<HomeCubit>().loadHome();
                          _fetchPrayerTimes();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text('common_retry'.tr()),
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
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            final progress = state.userDailyProgress;
            final streak =
                context
                    .watch<UserProgressCubit>()
                    .state
                    .progress
                    ?.currentStreak ??
                0;

            final challenges = state.dailyChallenges;
            if (progress == null) {
              return const SizedBox.shrink();
            }

            // Landscape-aware layout
            final isLandscape = responsive.isLandscape;

            return SafeArea(
              child: isLandscape
                  ? _buildLandscapeLayout(
                      responsive: responsive,
                      isDark: isDark,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      progress: progress,
                      streak: streak,
                      challenges: challenges,
                      isArabic: isArabic,
                    )
                  : _buildPortraitLayout(
                      responsive: responsive,
                      isDark: isDark,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      progress: progress,
                      streak: streak,
                      challenges: challenges,
                    ),
            );
          },
        ),
      ),
    );
  }

  /// Portrait layout - vertical scroll with all content stacked
  Widget _buildPortraitLayout({
    required Responsive responsive,
    required bool isDark,
    required Color textColor,
    required Color? subTextColor,
    required dynamic progress,
    required int streak,
    required List<DailyChallengeView> challenges,
  }) {
    return SingleChildScrollView(
      // physics: const BouncingScrollPhysics(
      //   parent: AlwaysScrollableScrollPhysics(),
      // ),
      padding: EdgeInsets.fromLTRB(
        responsive.sp(24),
        responsive.sp(24),
        responsive.sp(24),
        responsive.sp(120),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Greeting Section ---
          GreetingUser(
            userPhoto: userPhoto,
            userName: userName,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          SizedBox(height: responsive.sp(24)),

          // --- Week Days Row ---
          WeekRow(
            isDark: isDark,
            days: consts.days,
            currentWeekday: DateTime.now().weekday,
            textColor: textColor,
            subColor: subTextColor ?? Colors.red,
          ),
          SizedBox(height: responsive.sp(32)),

          // --- Resume Journey Card ---

          // --- Stats Cards ---
          StatsCardsRow(
            isDark: isDark,
            context: context,
            values: [
              progress.totalAyahsRead.toString(),
              progress.totalSurahsRead.toString(),
              _formatDuration(progress.readingTime + progress.listeningMinutes),
            ],
          ),
          SizedBox(height: responsive.sp(16)),

          ResumeJourneyCard(isDark: isDark),
          SizedBox(height: responsive.sp(12)),

          // --- Spiritual Daily Card ---
          AdmonitionHomeCard(isDark: isDark),
          SizedBox(height: responsive.sp(16)),

          // --- Next Prayer Card ---
          NextPrayerCard(isDark: isDark),
          SizedBox(height: responsive.sp(32)),

          // --- Today's Challenges Preview ---
          TodayChallengesPreview(
            textColor: textColor,
            onNavigateToChallenges: widget.onNavigateToChallenges,
          ),
          SizedBox(height: responsive.sp(16)),

          // --- Today's Challenges List ---
          if (challenges.isEmpty)
            Center(
              child: Column(
                children: [
                  Text(
                    'errors_network'.tr(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: subTextColor),
                  ),
                  Gap(responsive.sp(8)),
                  TextButton.icon(
                    onPressed: () => context.read<HomeCubit>().loadHome(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text('common_retry'.tr()),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF059669),
                    ),
                  ),
                ],
              ),
            )
          else
            TodayChallengesList(
              onNavigateToChallenges: widget.onNavigateToChallenges,
              dailyChallenges: challenges,
            ),
          SizedBox(height: responsive.sp(32)),

          // --- Streak Card ---
          StreakCard(
            isDark: isDark,
            streak: streak,
            maxStreak:
                context.watch<UserProgressCubit>().state.progress?.bestStreak ??
                0,
            lastActivityDate: context
                .watch<UserProgressCubit>()
                .state
                .progress
                ?.lastActivityDate,
          ),
          SizedBox(height: responsive.sp(16)),

          // --- Khatmah Journey Card ---
          KhatmahHomeCard(isDark: isDark),
          SizedBox(height: responsive.sp(32)),

          // --- Quick Access Section ---
          //Padding(
          //  padding: EdgeInsets.only(bottom: responsive.sp(12)),
          //  child: Text(
          //    'home_quick_access'.tr().toUpperCase(),
          //    style: TextStyle(
          //      fontSize: responsive.fontSize(11),
          //      fontWeight: FontWeight.w600,
          //      color: subTextColor,
          //      letterSpacing: 0.5,
          //    ),
          //  ),
          //),
          QuickAccessGrid(isDark: isDark, nextPrayer: nextPrayerDisplay ?? ''),
          // SizedBox(height: responsive.sp(32)),

          // --- Test Notifications ---
          // _buildTestNotificationsCard(isDark, textColor),
        ],
      ),
    );
  }

  /// Landscape layout - two-column layout to minimize vertical scrolling
  Widget _buildLandscapeLayout({
    required Responsive responsive,
    required bool isDark,
    required Color textColor,
    required Color? subTextColor,
    required dynamic progress,
    required int streak,
    required List<DailyChallengeView> challenges,
    required bool isArabic,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LEFT COLUMN: Greeting, Stats, Streak
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              //physics: const BouncingScrollPhysics(
              //  parent: AlwaysScrollableScrollPhysics(),
              //),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Greeting Section ---
                  GreetingUser(
                    userPhoto: userPhoto,
                    userName: userName,
                    textColor: textColor,
                    subTextColor: subTextColor,
                  ),
                  SizedBox(height: responsive.sp(16)),

                  // --- Week Days Row (compact) ---
                  WeekRow(
                    isDark: isDark,
                    days: consts.days,
                    currentWeekday: DateTime.now().weekday,
                    textColor: textColor,
                    subColor: subTextColor ?? Colors.red,
                  ),
                  SizedBox(height: responsive.sp(16)),


                  // --- Resume Journey Card ---
                  ResumeJourneyCard(isDark: isDark),

                  SizedBox(height: responsive.sp(16)),
                  // --- Stats Cards ---
                  StatsCardsRow(
                    isDark: isDark,
                    context: context,
                    values: [
                      progress.totalAyahsRead.toString(),
                      progress.totalSurahsRead.toString(),
                      _formatDuration(
                        progress.readingTime + progress.listeningMinutes,
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.sp(12)),

                  // --- Ramadan Card ---
                  // RamadanHomeCard(isDark: isDark),
                  AdmonitionHomeCard(isDark: isDark),
                  SizedBox(height: responsive.sp(12)),

                  // --- Next Prayer Card ---
                  NextPrayerCard(isDark: isDark),
                  SizedBox(height: responsive.sp(16)),

                  // --- Streak Card ---
                  StreakCard(
                    isDark: isDark,
                    streak: streak,
                    maxStreak:
                        context
                            .watch<UserProgressCubit>()
                            .state
                            .progress
                            ?.bestStreak ??
                        0,
                    lastActivityDate: context
                        .watch<UserProgressCubit>()
                        .state
                        .progress
                        ?.lastActivityDate,
                  ),
                  SizedBox(height: responsive.sp(12)),

                  // --- Khatmah Journey Card ---
                  KhatmahHomeCard(isDark: isDark),
                  SizedBox(height: responsive.sp(12)),

                  // --- Quick Access Section ---
                  // Padding(
                  //   padding: EdgeInsets.only(bottom: responsive.sp(12)),
                  //   child: Text(
                  //     'home_quick_access'.tr().toUpperCase(),
                  //     style: TextStyle(
                  //       fontSize: responsive.fontSize(11),
                  //       fontWeight: FontWeight.w600,
                  //       color: subTextColor,
                  //       letterSpacing: 0.5,
                  //     ),
                  //   ),
                  // ),
                  // QuickAccessGrid(
                  //   isDark: isDark,
                  //   nextPrayer: nextPrayerDisplay ?? '',
                  // ),
                ],
              ),
            ),
          ),
          SizedBox(width: responsive.sp(16)),

          // RIGHT COLUMN: Challenges
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              //physics: const BouncingScrollPhysics(
              //  //parent: AlwaysScrollableScrollPhysics(),
              //),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Today's Challenges Preview ---
                  TodayChallengesPreview(
                    textColor: textColor,
                    onNavigateToChallenges: widget.onNavigateToChallenges,
                  ),
                  SizedBox(height: responsive.sp(8)),

                  // --- Today's Challenges List ---
                  if (challenges.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'errors_network'.tr(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: subTextColor),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                context.read<HomeCubit>().loadHome(),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: Text('common_retry'.tr()),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    TodayChallengesList(
                      onNavigateToChallenges: widget.onNavigateToChallenges,
                      dailyChallenges: challenges,
                    ),
                  SizedBox(height: responsive.sp(16)),
                  Text(isArabic ? "الوصول السريع" : "Quick Access"),
                  // --- Quick Access List ---
                  QuickAccessGrid(
                    isDark: isDark,
                    nextPrayer: nextPrayerDisplay ?? '',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Helper to format duration - returns total minutes as string (just the number)
  String _formatDuration(double totalMinutes) {
    final int minutes = totalMinutes.round();
    return minutes.toString();
  }

  // ---------------------------------------------------------------------------
  // Notification test panel
  // ---------------------------------------------------------------------------

  Widget _buildTestNotificationsCard(bool isDark, Color textColor) {
    final isArabic = context.locale.languageCode == 'ar';
    final ns = sl<NotificationService>();
    final bg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.03);
    final borderColor = const Color(0xFF059669).withValues(alpha: 0.3);

    Widget testBtn(String label, IconData icon, VoidCallback onTap) {
      return OutlinedButton.icon(
        onPressed: () async {
          onTap();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isArabic ? 'تم إرسال التنبيه' : 'Notification sent'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF059669),
          side: const BorderSide(color: Color(0xFF059669), width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: Color(0xFF059669),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'اختبار التنبيهات' : 'Test Notifications',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: textColor,
                  fontFamily:
                      isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isArabic
                ? 'اضغط لإطلاق كل تنبيه فوراً للتحقق من الصوت والاهتزاز'
                : 'Fire each notification type instantly to verify sound & vibration.',
            style: TextStyle(
              fontSize: 11,
              color: textColor.withValues(alpha: 0.55),
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              testBtn(
                isArabic ? 'أذكار' : 'Azkar',
                Icons.auto_awesome_rounded,
                () => ns.testAzkarNotification(isArabic: isArabic),
              ),
              testBtn(
                isArabic ? 'ختمة' : 'Khatmah',
                Icons.menu_book_rounded,
                () => ns.testKhatmahNotification(isArabic: isArabic),
              ),
              testBtn(
                isArabic ? 'وِرْد' : 'Wird',
                Icons.bookmark_rounded,
                () => ns.testWirdNotification(isArabic: isArabic),
              ),
              testBtn(
                isArabic ? 'تحدي' : 'Challenge',
                Icons.emoji_events_rounded,
                () => ns.testChallengeNotification(isArabic: isArabic),
              ),
              testBtn(
                isArabic ? 'صلاة (5 دق)' : 'Prayer (5 min)',
                Icons.access_time_rounded,
                () => ns.testPrayerReminderNotification(isArabic: isArabic),
              ),
              testBtn(
                isArabic ? 'أذان' : 'Adhan',
                Icons.volume_up_rounded,
                () => ns.triggerInstantAdhan(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
