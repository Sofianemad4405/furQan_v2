import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/home/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/all_completed_card.dart';
import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/challenge_card.dart';
import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/challenges_header.dart';
import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/stat_card.dart';
import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/tips_card.dart';
import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
import 'package:gap/gap.dart';

class DailyChallengesScreen extends StatefulWidget {
  const DailyChallengesScreen({super.key});

  @override
  State<DailyChallengesScreen> createState() => _DailyChallengesScreenState();
}

class _DailyChallengesScreenState extends State<DailyChallengesScreen> {
  @override
  void initState() {
    super.initState();
    log("🟢 DailyChallengesScreen initState called");

    // Don't reload data - use existing cubit state from home screen
    // Only reload if state is not loaded
    final currentState = context.read<UserProgressCubit>().state;
    log("🟢 Current state type: ${currentState.runtimeType}");

    if (currentState is UserProgressLoaded) {
      log(
        "🟢 State is already loaded! today's challenges count: ${currentState.todayUserChallenges?.challenges.length ?? 0}",
      );
    }

    if (currentState is! UserProgressLoaded) {
      log("🟢 State is NOT loaded, calling loadUserData()");
      context.read<UserProgressCubit>().loadUserData();
    }
  }

  // Count of fully completed challenges (not partial progress)
  int _getCompletedCount(List<ChallengeProgress> challenges) {
    return challenges.where((c) => c.completed >= c.challenge.target).length;
  }

  // Completion rate based on total progress across all challenges
  double _getCompletionRate(List<ChallengeProgress> challenges) {
    if (challenges.isEmpty) return 0;

    // Sum of all completed progress
    final totalCompleted = challenges.fold<int>(
      0,
      (sum, c) => sum + c.completed,
    );

    // Sum of all targets
    final totalTarget = challenges.fold<int>(
      0,
      (sum, c) => sum + c.challenge.target,
    );

    if (totalTarget == 0) return 0;
    return (totalCompleted / totalTarget) * 100;
  }

  bool _allChallengesCompleted(List<ChallengeProgress> challenges) {
    if (challenges.isEmpty) return false;
    return challenges.every((c) => c.completed >= c.challenge.target);
  }

  void _showAllCompletedDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [EmeraldColors.emerald, Colors.teal],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'challenges_all_complete_title'.tr(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'challenges_all_complete_message'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'challenges_bonus_hasanat'.tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: EmeraldColors.emerald,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'common_alhamdulillah'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDarkMood();
    final isArabic = context.watch<LocaleCubit>().isArabic;

    return BlocBuilder<UserProgressCubit, UserProgresState>(
      builder: (context, state) {
        log(
          "🔴 DailyChallengesScreen build - State type: ${state.runtimeType}",
        );

        if (state is UserProgressLoading) {
          log("🔴 State is UserProgressLoading - showing loading indicator");
          return const Center(child: CircularProgressIndicator());
        }
        if (state is UserProgressLoaded) {
          final challengeProgresses =
              state.todayUserChallenges?.challenges ?? [];
          final userProgress = state.userProgress;
          final completedCount = _getCompletedCount(challengeProgresses);
          final completionRate = _getCompletionRate(challengeProgresses);

          log("🔴 State is UserProgressLoaded");
          log("🔴 challengeProgresses.length: ${challengeProgresses.length}");
          log(
            "🔴 state.todayChallenges.length: ${state.todayChallenges.length}",
          );

          for (var i = 0; i < challengeProgresses.length; i++) {
            log(
              "🔴 Challenge $i: ${challengeProgresses[i].challenge.title} - completed: ${challengeProgresses[i].completed}/${challengeProgresses[i].challenge.target}",
            );
          }

          return SafeArea(
            child: Column(
              children: [
                ChallengesHeader(
                  completedCount: completedCount,
                  totalCount: challengeProgresses.length,
                  completionRate: completionRate,
                  isDark: isDark,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Stats Cards
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.calendar_today,
                              label: 'challenges_streak'.tr(),
                              value:
                                  '${userProgress.currentStreak} ${'challenges_days'.tr()}',
                              color: EmeraldColors.emerald,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icon: Icons.emoji_events,
                              label: 'stats_completed'.tr(),
                              value: '${userProgress.dailyChallenges.length}',
                              color: Colors.yellow.shade700,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Today's Challenges Header
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: EmeraldColors.emerald,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'challenges_today'.tr(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : Colors.grey.shade900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Challenges List
                      ...challengeProgresses.asMap().entries.map((entry) {
                        // final index = entry.key;
                        final challengeProgress = entry.value;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: ChallengeCard(
                            challengeProgress: challengeProgress,
                            // challengeIndex: index,
                            onComplete: () async {
                              // Mark as fully completed
                              await context
                                  .read<UserProgressCubit>()
                                  .updateChallengeProgress(
                                    challengeProgress.challengeId,
                                    challengeProgress.challenge.target,
                                  );
                            },
                            onAddProgress: (int amount) async {
                              // Add progress
                              final newCompleted =
                                  (challengeProgress.completed + amount).clamp(
                                    0,
                                    challengeProgress.challenge.target,
                                  );
                              await context
                                  .read<UserProgressCubit>()
                                  .updateChallengeProgress(
                                    challengeProgress.challengeId,
                                    newCompleted,
                                  );
                            },
                            isCompleting: false,
                            isDark: isDark,
                          ),
                        );
                      }),

                      // All Completed Card
                      if (_allChallengesCompleted(challengeProgresses) &&
                          challengeProgresses.isNotEmpty)
                        AllCompletedCard(isDark: isDark),

                      const SizedBox(height: 16),

                      // Tips Card
                      TipsCard(isDark: isDark),
                      const Gap(100),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
