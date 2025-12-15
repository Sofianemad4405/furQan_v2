import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/core/widgets/shimmers/current_streak_shimmer.dart';
import 'package:furqan/core/widgets/shimmers/home_stats_shimmer.dart';
import 'package:furqan/core/widgets/shimmers/main_challenges_grid_shimmer.dart';
import 'package:furqan/core/widgets/shimmers/shimmer_container.dart';
import 'package:furqan/core/widgets/shimmers/today_challenges_shimmer.dart';
import 'package:furqan/features/home/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/home/presentation/models/main_challenges.dart';
import 'package:furqan/features/home/presentation/widgets/current_streak.dart';
import 'package:furqan/features/home/presentation/widgets/home_header.dart';
import 'package:furqan/features/home/presentation/widgets/home_stats.dart';
import 'package:furqan/features/home/presentation/widgets/main_challenges_grid_view.dart';
import 'package:furqan/features/home/presentation/widgets/today.dart';
import 'package:furqan/features/home/presentation/widgets/today_challenges_list_view.dart';
import 'package:furqan/features/stats/data/utils/helpers.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gap/gap.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  final prefs = sl<Prefs>();

  @override
  void initState() {
    super.initState();
    context.read<UserProgressCubit>().init();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    // Fetch prayer times based on user location
    _fetchPrayerTimes();
  }

  Future<void> _fetchPrayerTimes() async {
    try {
      // Get location service
      final prefsInstance = await SharedPreferences.getInstance();
      final locationService = LocationService(prefsInstance);

      // Get user position
      final position = await locationService.getCurrentLocation();

      if (position != null) {
        // Fetch prayer times using the PrayerTimesCubit
        final now = DateTime.now();
        final formattedDate = "${now.day}-${now.month}-${now.year}";

        if (mounted) {
          // Fetch prayer times
          await context.read<PrayerTimesCubit>().getPrayerTimings(
            formattedDate,
            position.latitude,
            position.longitude,
            2, // calculation method
          );

          // Listen to the state to get prayer times and calculate next prayer
          final state = context.read<PrayerTimesCubit>().state;
          if (state is PrayerTimesLoaded) {
            _calculateAndSaveNextPrayer(state.prayerResponseEntity);
          }
        }
      }
    } catch (e) {
      // If location fetch fails, just continue with default/cached prayer times
      // The user can still see prayer times from the PrayerTimesScreen
    }
  }

  void _calculateAndSaveNextPrayer(dynamic prayerResponse) async {
    try {
      final timings = prayerResponse.timings;
      final now = DateTime.now();
      final currentMinutes = now.hour * 60 + now.minute;

      // List of prayer times in order
      final prayers = [
        {'key': 'prayer.fajr', 'time': timings.fajr},
        {'key': 'prayer.dhuhr', 'time': timings.dhuhr},
        {'key': 'prayer.asr', 'time': timings.asr},
        {'key': 'prayer.maghrib', 'time': timings.maghrib},
        {'key': 'prayer.isha', 'time': timings.isha},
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

          final prayerName = prayer['key']!.tr();
          final h = 'prayer_h'.tr();
          final m = 'prayer_m'.tr();
          final inStr = 'prayer_in'.tr();

          String remaining = '';
          if (hours > 0) remaining += '$hours$h ';
          remaining += '$minutes$m';

          // Save to SharedPreferences
          await prefs.saveNextPrayer('$prayerName $inStr $remaining');
          if (mounted) setState(() {});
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

      final prayerName = 'prayer_fajr'.tr();
      final h = 'prayer_h'.tr();
      final m = 'prayer_m'.tr();
      final inStr = 'prayer_in'.tr();

      await prefs.saveNextPrayer('$prayerName $inStr $hours$h $minutes$m');
      if (mounted) setState(() {});
    } catch (e) {
      // If calculation fails, just keep the current value
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<PrayerTimesCubit>().state;
    if (state is PrayerTimesLoaded) {
      _calculateAndSaveNextPrayer(state.prayerResponseEntity);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserProgressCubit, UserProgresState>(
      listener: (context, state) {},
      builder: (context, state) {
        if (state is UserProgressLoaded) {
          _controller.forward();
          return RefreshIndicator(
            onRefresh: () async {
              context.read<UserProgressCubit>().init();
              await _fetchPrayerTimes();
            },
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ///Header
                          const HomeHeader(),
                          const Gap(10),

                          ///Today View
                          const Today(),
                          const Gap(40),

                          //// Home Stats
                          HomeStats(
                            userProgress: state.userProgress,
                            today: getTodayKey(),
                          ),
                          const Gap(30),

                          ///Today Challenges List View
                          Text(
                            "challenges_today".tr(),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Gap(10),
                          TodayChallengesList(
                            userProgress: state.userProgress,
                            dailyChallenges: state.todayChallenges,
                            todayUserChallenges: state.todayUserChallenges,
                          ),
                          const Gap(20),

                          ///Current Streak
                          CurrentStreak(userProgress: state.userProgress),
                          const Gap(20),

                          ///Main Challenges Grid View
                          MainChallengesGridView(
                            mainChallenges: [
                              MainChallenge(
                                challengeName: "home_continue_reading".tr(),
                                challengeDesc: "quran_reading".tr(),
                                challengeIcon: "📚",
                              ),

                              MainChallenge(
                                challengeIcon: '🤲',
                                challengeName: 'duaas_title'.tr(),
                                challengeDesc:
                                    '${state.userProgress.duasRecited} ${'common_today'.tr()}',
                              ),
                              // ✨
                              // Adhkar
                              // Daily remembrance
                              MainChallenge(
                                challengeIcon: '✨',
                                challengeName: 'adhkar_title'.tr(),
                                challengeDesc:
                                    '${state.userProgress.zikrCount} ${'common_today'.tr()}',
                              ),
                              // 🕌
                              // Prayer Times
                              // Next: Asr in 1h 38m
                              MainChallenge(
                                challengeIcon: '🕌',
                                challengeName: 'navigation_prayer_times'.tr(),
                                challengeDesc:
                                    '${'home_next_prayer'.tr()}: ${prefs.nextPrayer}',
                              ),
                            ],
                          ),
                          const Gap(100),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        } else if (state is UserProgressLoading) {
          return const HomeShimmer();
        } else if (state is UserProgressError) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<UserProgressCubit>().init();
            },
            child: SingleChildScrollView(
              child: Center(child: Text(state.message)),
            ),
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }
}

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerContainer(height: 60), // Header
              Gap(20),
              HomeStatsShimmer(),
              Gap(30),
              ShimmerContainer(height: 40), // "Today's Challenges"
              Gap(10),
              TodayChallengesShimmer(),
              Gap(20),
              CurrentStreakShimmer(),
              Gap(20),
              MainChallengesGridShimmer(),
            ],
          ),
        ),
      ),
    );
  }
}
