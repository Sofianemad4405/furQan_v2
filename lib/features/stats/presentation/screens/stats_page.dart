// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/di/get_it_service.dart';
// import 'package:furqan/core/services/prefs.dart';
// import 'package:furqan/core/themes/cubit/theme_cubit.dart';
// import 'package:furqan/core/dumb/home/presentation/cubit/user_progress_cubit.dart';
// import 'package:furqan/features/stats/data/models/weekly_progress.dart';
// import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
// import 'package:furqan/features/stats/presentation/widgets/achievements_grid.dart';
// import 'package:furqan/features/stats/presentation/widgets/additional_stats.dart';
// import 'package:furqan/features/stats/presentation/widgets/headear.dart';
// import 'package:furqan/features/stats/presentation/widgets/main_stats_grid.dart';
// import 'package:furqan/features/stats/presentation/widgets/quran_progress.dart';
// import 'package:furqan/features/stats/presentation/widgets/weekly_activity.dart';
// import 'package:furqan/core/models/main_models/user_progress.dart';
// import 'package:gap/gap.dart';

// class StatsScreen extends StatefulWidget {
//   const StatsScreen({super.key});

//   @override
//   State<StatsScreen> createState() => _StatsScreenState();
// }

// class _StatsScreenState extends State<StatsScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _controller;
//   late List<Animation<double>> _cardAnimations;
//   final prefs = sl<Prefs>();
//   UserProgress? userProgress;

//   // Provide safe defaults for lists to avoid LateInitializationError
//   // List<Achievement> achievements = [];
//   // List<UserAchievement> userAchievements = [];

//   final List<WeeklyProgress> _weeklyProgress = [];

//   @override
//   void initState() {
//     super.initState();
//     // userProgress = UserProgress(userId: prefs.userId ?? '');
//     _loadUserProgress();
//     context.read<StatsCubit>().init();

//     _controller = AnimationController(
//       duration: const Duration(milliseconds: 1200),
//       vsync: this,
//     );

//     _cardAnimations = List.generate(
//       6,
//       (index) => Tween<double>(begin: 0, end: 1).animate(
//         CurvedAnimation(
//           parent: _controller,
//           curve: Interval(
//             index * 0.1,
//             (0.6 + (index * 0.1)).clamp(0.0, 1.0),
//             curve: Curves.easeOut,
//           ),
//         ),
//       ),
//     );

//     _controller.forward();
//   }

//   Future<void> _loadUserProgress() async {
//     await context.read<UserProgressCubit>().loadUserProgress();
//     final loadedProgress = await context
//         .read<UserProgressCubit>()
//         .getUserProgress();
//     if (mounted) {
//       setState(() {
//         userProgress = loadedProgress;
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeCubit>().isDarkMood();

//     return SafeArea(
//       child: BlocConsumer<UserProgressCubit, UserProgresState>(
//         listener: (context, state) {
//           // TODO: implement listener
//         },
//         builder: (context, state) {
//           return RefreshIndicator(
//             onRefresh: () async {
//               // Refresh both user progress and stats
//               await context.read<UserProgressCubit>().loadUserProgress();
//               await context.read<StatsCubit>().refresh();
//               // Update local userProgress
//               final loadedProgress = await context
//                   .read<UserProgressCubit>()
//                   .getUserProgress();
//               if (mounted) {
//                 setState(() {
//                   userProgress = loadedProgress;
//                 });
//               }
//             },
//             child: SingleChildScrollView(
//               physics: const AlwaysScrollableScrollPhysics(),
//               padding: const EdgeInsets.all(24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Header
//                   _buildAnimatedWidget(
//                     _cardAnimations[0],
//                     Headear(isDark: isDark),
//                   ),
//                   const Gap(32),

//                   /// Main Stats Grid
//                   _buildAnimatedWidget(
//                     _cardAnimations[1],
//                     MainStatsGrid(
//                       isDark: isDark,
//                       userProgress:
//                           userProgress ??
//                           UserProgress(userId: prefs.userId ?? ''),
//                     ),
//                   ),
//                   const Gap(32),
//                   // Quran Progress
//                   _buildAnimatedWidget(
//                     _cardAnimations[2],
//                     QuranProgress(
//                       isDark: isDark,
//                       userProgress:
//                           userProgress ??
//                           UserProgress(userId: prefs.userId ?? ''),
//                     ),
//                   ),
//                   const Gap(32),
//                   // Weekly Activity
//                   BlocConsumer<StatsCubit, StatsState>(
//                     listener: (context, state) {},
//                     builder: (context, state) {
//                       return (state is StatsLoaded)
//                           ? _buildAnimatedWidget(
//                               _cardAnimations[3],
//                               WeeklyActivity(
//                                 isDark: isDark,
//                                 maxHassanat: state.weeklyProgress
//                                     .map((e) => e.hasanat)
//                                     .fold<int>(
//                                       0,
//                                       (prev, element) =>
//                                           element > prev ? element : prev,
//                                     ),
//                                 weeklyProgress: state.weeklyProgress,
//                               ),
//                             )
//                           : (state is StatsLoading)
//                           ? const Center(child: CircularProgressIndicator())
//                           : (state is StatsError)
//                           ? Text(
//                               'Error loading weekly activity: ${state.error}',
//                             )
//                           : const SizedBox(child: Text("No Data"));
//                     },
//                   ),
//                   const Gap(32),

//                   // Achievements
//                   BlocConsumer<StatsCubit, StatsState>(
//                     listener: (context, state) {
//                       // implement listener
//                     },
//                     builder: (context, state) {
//                       return (state is StatsLoaded)
//                           ? _buildAnimatedWidget(
//                               _cardAnimations[4],
//                               AchievementsGrid(
//                                 isDark: isDark,
//                                 achievements: state.achievements,
//                                 userAchievements: state.userAchievements,
//                               ),
//                             )
//                           : (state is StatsLoading)
//                           ? const Center(child: CircularProgressIndicator())
//                           : (state is StatsError)
//                           ? Text('Error loading stats ${state.error}')
//                           : const SizedBox(child: Text("Sifia"));
//                     },
//                   ),
//                   const Gap(32),

//                   // Additional Stats
//                   _buildAnimatedWidget(
//                     _cardAnimations[5],
//                     AdditionalStats(
//                       isDark: isDark,
//                       userProgress:
//                           userProgress ??
//                           UserProgress(userId: prefs.userId ?? ''),
//                     ),
//                   ),
//                   const Gap(100), // Bottom padding for navigation
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildAnimatedWidget(Animation<double> animation, Widget child) {
//     return FadeTransition(
//       opacity: animation,
//       child: SlideTransition(
//         position: Tween<Offset>(
//           begin: const Offset(0, 0.2),
//           end: Offset.zero,
//         ).animate(animation),
//         child: child,
//       ),
//     );
//   }
// }
