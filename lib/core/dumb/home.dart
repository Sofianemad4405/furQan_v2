import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/home/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/home/presentation/screens/home_screen.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/home/presentation/widgets/today_challenges_list_view.dart';
import 'package:furqan/features/user_data/models/daily_challenge_model.dart';
import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  final prefs = sl<Prefs>();
  String? userName;
  String? userPhoto;
  String? userEmail;
  Future<void> getUserData() async {
    final prefs = sl<Prefs>();
    final name = prefs.name;
    final photo = prefs.photo;
    final email = prefs.email;
    log("my name $name");

    setState(() {
      userName = name;
      userPhoto = photo;
      userEmail = email;
    });
  }

  @override
  void initState() {
    super.initState();
    getUserData();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = isDark ? Colors.blueGrey[400] : Colors.blueGrey[600];

    return RefreshIndicator(
      onRefresh: () async {
        context.read<UserProgressCubit>().init();
        await _fetchPrayerTimes();
      },
      child: Scaffold(
        extendBody: true,
        body: BlocConsumer<UserProgressCubit, UserProgresState>(
          listener: (context, state) {
            // TODO: implement listener
          },
          builder: (context, state) {
            if (state is UserProgressLoaded) {
              return Stack(
                children: [
                  // 1. Background
                  const Positioned.fill(child: AnimatedBackground()),

                  // 2. Content
                  SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // --- Greeting Section ---
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Assalamu Alaikum, $userName",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "May your day be filled with peace",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 48,
                                height: 48,
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF10B981),
                                    width: 2,
                                  ),
                                ),
                                child: (userPhoto == null || userPhoto!.isEmpty)
                                    ? _buildHolderImg(userName, context)
                                    : _buildUserRealImg(userPhoto),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // --- Week Days Row ---
                          _buildWeekRow(
                            isDark,
                            textColor,
                            subTextColor ?? Colors.red,
                          ),
                          const SizedBox(height: 32),

                          // --- Stats Cards (With Corner Borders) ---
                          Row(
                            children: [
                              Expanded(
                                child: _buildCornerBorderCard(
                                  "Hasanat",
                                  state.userProgress.totalHassanat.toString(),
                                  Icons.star_rounded,
                                  Colors.amber,
                                  isDark,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildCornerBorderCard(
                                  "Surahs",
                                  "${state.userProgress.surahsRead}",
                                  Icons.menu_book_rounded,
                                  Colors.blue,
                                  isDark,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildCornerBorderCard(
                                  "Minutes",
                                  "${state.userProgress.readingMinutes}",
                                  Icons.access_time_filled_rounded,
                                  const Color(0xFF10B981),
                                  isDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // --- Today's Challenges Preview ---
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Today's Challenges",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              GestureDetector(
                                onTap: widget.onNavigateToChallenges,
                                child: const Text(
                                  "View All",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          TodayChallengesList(
                            userProgress: state.userProgress,
                            dailyChallenges: state.todayChallenges,
                            todayUserChallenges: state.todayUserChallenges,
                          ),

                          const SizedBox(height: 32),

                          // --- Streak Card ---
                          _buildStreakCard(
                            isDark,
                            state.userProgress.currentStreak,
                          ),

                          const SizedBox(height: 32),

                          // --- Quick Access Grid ---
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.2,
                            children: [
                              _buildQuickAccessCard(
                                "Duaas",
                                "Supplications for daily life",
                                Icons.volunteer_activism,
                                Colors.purple,
                                isDark,
                              ),
                              _buildQuickAccessCard(
                                "Adhkar",
                                "Remember Allah always",
                                Icons.wb_sunny_rounded,
                                Colors.amber,
                                isDark,
                              ),
                              _buildQuickAccessCard(
                                "Prayer Times",
                                "Next prayer in 2h 15m",
                                Icons.nightlight_round,
                                Colors.indigo,
                                isDark,
                              ),
                              _buildQuickAccessCard(
                                "Continue",
                                "Pick up where left off",
                                Icons.menu_book_rounded,
                                const Color(0xFF10B981),
                                isDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
        ),
      ),
    );
  }

  // Helper Widgets for Home

  Widget _buildWeekRow(bool isDark, Color textColor, Color subColor) {
    final now = DateTime.now();
    final currentWeekday = now.weekday; // 1 = Monday, 7 = Sunday
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: days.asMap().entries.map((entry) {
        final index = entry.key;
        final dayName = entry.value;
        final dayNumber = index + 1; // 1-7 for Mon-Sun

        // Calculate the date for this day
        final daysFromMonday = dayNumber - 1; // 0-6
        final currentDaysFromMonday = currentWeekday - 1; // 0-6
        final daysDiff = daysFromMonday - currentDaysFromMonday;
        final date = now.add(Duration(days: daysDiff));

        final isToday = dayNumber == currentWeekday;

        return Column(
          children: [
            Text(
              dayName,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isToday ? textColor : subColor,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday
                    ? const Color(0xFF10B981)
                    : (isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey.shade200),
                shape: BoxShape.circle,
                boxShadow: isToday
                    ? [
                        const BoxShadow(
                          color: Color(0xFF10B981),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: Text(
                "${date.day}",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isToday
                      ? Colors.white
                      : (isDark ? Colors.white70 : Colors.black87),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildCornerBorderCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        gradient: isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.15),
                  color.withOpacity(0.05),
                  Colors.white.withOpacity(0.05),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, color.withOpacity(0.05)],
              ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? []
            : [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Stack(
        children: [
          // Top Left Border
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.white30 : Colors.grey.shade400,
                    width: 2,
                  ),
                  left: BorderSide(
                    color: isDark ? Colors.white30 : Colors.grey.shade400,
                    width: 2,
                  ),
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                ),
              ),
            ),
          ),
          // Bottom Right Border
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.white30 : Colors.grey.shade400,
                    width: 2,
                  ),
                  right: BorderSide(
                    color: isDark ? Colors.white30 : Colors.grey.shade400,
                    width: 2,
                  ),
                ),
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(12),
                ),
              ),
            ),
          ),
          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 14, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(bool isDark, int streak) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF7C2D12).withOpacity(0.6),
                  const Color(0xFF451A03).withOpacity(0.6),
                ]
              : [const Color(0xFFFFF7ED), const Color(0xFFFFEDD5)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Stack(
        children: [
          // Large transparent fire icon in top right
          Positioned(
            right: -30,
            top: -10,
            child: Icon(
              Icons.local_fire_department_rounded,
              size: 100,
              color: Colors.orange.withOpacity(0.1),
            ),
          ),
          // Content
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "YOUR STREAK",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "12 Days",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF431407),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "You're on fire! Keep it up.",
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.orange[100] : Colors.orange[800],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.orange, width: 2),
                  color: Colors.white.withOpacity(0.1),
                ),
                alignment: Alignment.center,
                child: const Text(
                  "+50",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard(
    String label,
    String subtitle,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
        ),
        boxShadow: isDark
            ? []
            : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.grey : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHolderImg(String? userName, BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xff00B377),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          (userName != null && userName.isNotEmpty)
              ? userName.substring(0, 1).toUpperCase()
              : 'U',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildUserRealImg(String? userPhoto) {
    return CircleAvatar(radius: 20, backgroundImage: NetworkImage(userPhoto!));
  }
}

/// --------------------------------------------------------------------------
/// 2. DAILY CHALLENGES SCREEN
/// --------------------------------------------------------------------------

class DailyChallengesScreen extends StatefulWidget {
  final VoidCallback onBack;
  final UserProgress userProgress;
  final List<DailyChallengeModel> dailyChallenges;
  final UserDailyChallenge? todayUserChallenges;

  const DailyChallengesScreen({
    super.key,
    required this.onBack,
    required this.dailyChallenges,
    required this.userProgress,
    required this.todayUserChallenges,
  });

  @override
  State<DailyChallengesScreen> createState() => _DailyChallengesScreenState();
}

class _DailyChallengesScreenState extends State<DailyChallengesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Color> _getChallengeGradientColors(int index) {
    switch (index) {
      case 0:
        return [const Color(0xFF667eea), const Color(0xFF764ba2)]; // Purple
      case 1:
        return [const Color(0xFF11998e), const Color(0xFF38ef7d)]; // Green
      case 2:
        return [const Color(0xFFf093fb), const Color(0xFFf5576c)]; // Pink
      default:
        return [const Color(0xFF4facfe), const Color(0xFF00f2fe)]; // Blue
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final challengeProgresses = widget.todayUserChallenges?.challenges ?? [];

    // Calculate real completion data
    final completedCount = challengeProgresses
        .where((cp) => cp.completed >= cp.challenge.target)
        .length;
    final totalCount = widget.dailyChallenges.length;
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;
    final isAllCompleted = completedCount == totalCount && totalCount > 0;

    if (isAllCompleted) {
      _controller.repeat(reverse: true);
    } else {
      _controller.reset();
    }

    return Scaffold(
      extendBody: true,
      body: BlocListener<UserProgressCubit, UserProgresState>(
        listener: (context, state) {
          // TODO: implement listener
        },
        child: Stack(
          children: [
            const Positioned.fill(child: AnimatedBackground()),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                child: Column(
                  children: [
                    // Header
                    Row(
                      children: [
                        GestureDetector(
                          onTap: widget.onBack,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? Colors.white10
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_back,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Daily Challenges",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            Text(
                              "Complete challenges to earn hasanat",
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.grey : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Progress Card (Target/Bullseye)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: isAllCompleted
                            ? const LinearGradient(
                                colors: [Color(0xFF059669), Color(0xFF064E3B)],
                              )
                            : (isDark
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF312E81),
                                        Color(0xFF0F172A),
                                      ],
                                    )
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFF6366F1),
                                        Color(0xFF2563EB),
                                      ],
                                    )),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isAllCompleted
                                        ? "All Goals Achieved!"
                                        : "Daily Progress",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "$completedCount / $totalCount",
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: isAllCompleted
                                    ? ScaleTransition(
                                        scale: _scaleAnimation,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            const Icon(
                                              Icons.track_changes,
                                              color: Colors.white,
                                              size: 36,
                                            ),
                                            Transform.translate(
                                              offset: const Offset(4, -4),
                                              child: const Icon(
                                                Icons.arrow_forward,
                                                color: Colors.white,
                                                size: 16,
                                              ),
                                            ), // Mock arrow hitting
                                          ],
                                        ),
                                      )
                                    : const Icon(
                                        Icons.track_changes,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: Colors.black26,
                              valueColor: const AlwaysStoppedAnimation(
                                Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Challenges List
                    ...challengeProgresses.asMap().entries.map((entry) {
                      final index = entry.key;
                      final challengeProgress = entry.value;
                      final challenge = challengeProgress.challenge;
                      final isCompleted =
                          challengeProgress.completed >= challenge.target;
                      final progress =
                          (challengeProgress.completed / challenge.target)
                              .clamp(0.0, 1.0);

                      // Get gradient colors based on index
                      final gradientColors = _getChallengeGradientColors(index);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? (isDark
                                    ? const Color(0xFF064E3B).withOpacity(0.3)
                                    : const Color(0xFFECFDF5))
                              : (isDark
                                    ? Colors.white.withOpacity(0.05)
                                    : Colors.white),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isCompleted
                                ? const Color(0xFF10B981)
                                : (isDark
                                      ? Colors.white10
                                      : Colors.grey.shade200),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Icon & Text
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: gradientColors,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: gradientColors[0].withOpacity(
                                          0.3,
                                        ),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      challenge.icon,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        challenge.title,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black,
                                          decoration: isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      Text(
                                        challenge.description,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? Colors.grey
                                              : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Progress Bar
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Progress",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.grey
                                        : Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  "${challengeProgress.completed} / ${challenge.target}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor: isDark
                                    ? Colors.black26
                                    : Colors.grey.shade100,
                                valueColor: AlwaysStoppedAnimation(
                                  gradientColors[0],
                                ),
                              ),
                            ),

                            // Actions
                            if (!isCompleted) ...[
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () async {
                                        // Add progress
                                        final newCompleted =
                                            (challengeProgress.completed + 1)
                                                .clamp(
                                                  0,
                                                  challengeProgress
                                                      .challenge
                                                      .target,
                                                );
                                        await context
                                            .read<UserProgressCubit>()
                                            .updateChallengeProgress(
                                              challengeProgress.challengeId,
                                              newCompleted,
                                            );
                                      },
                                      icon: const Icon(Icons.add, size: 16),
                                      label: const Text("Add 1"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isDark
                                            ? Colors.white.withOpacity(0.1)
                                            : Colors.grey.shade100,
                                        foregroundColor: isDark
                                            ? Colors.white
                                            : Colors.black,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    onPressed: () async {
                                      // Mark as fully completed
                                      await context
                                          .read<UserProgressCubit>()
                                          .updateChallengeProgress(
                                            challengeProgress.challengeId,
                                            challengeProgress.challenge.target,
                                          );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(
                                        0xFF10B981,
                                      ).withOpacity(0.2),
                                      foregroundColor: const Color(0xFF10B981),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text("Complete"),
                                  ),
                                ],
                              ),
                            ] else ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      size: 16,
                                      color: Color(0xFF10B981),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "Challenge Completed",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }).toList(),

                    const SizedBox(height: 24),

                    // Tips
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.blue.withOpacity(0.1)
                            : Colors.blue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blue.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Challenge Tips",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.blue[100]
                                        : Colors.blue[900],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "• Reset daily at midnight\n• Complete all for bonus\n• Maintain streak for rewards",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.blue[200]
                                        : Colors.blue[800],
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
