import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/home/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/user_data/models/daily_challenge_model.dart';
import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';

class TodayChallengesList extends StatelessWidget {
  const TodayChallengesList({
    super.key,
    required this.userProgress,
    required this.dailyChallenges,
    required this.todayUserChallenges,
    required this.onNavigateToChallenges,
  });
  final UserProgress userProgress;
  final List<DailyChallengeModel> dailyChallenges;
  final UserDailyChallenge? todayUserChallenges;
  final VoidCallback onNavigateToChallenges;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDarkMood();
    final isArabic = context.watch<LocaleCubit>().isArabic;
    final dynamic colors = isDark ? _DarkMood() : _LightMood();

    return BlocBuilder<UserProgressCubit, UserProgresState>(
      builder: (context, state) {
        // Get the latest data from state
        final latestTodayUserChallenges = state is UserProgressLoaded
            ? state.todayUserChallenges
            : todayUserChallenges;

        // Return empty if no challenges
        if (latestTodayUserChallenges == null) {
          return const SizedBox.shrink();
        }

        // Get challenge progresses from todayUserChallenges
        final challengeProgresses = latestTodayUserChallenges.challenges;
        final itemCount = challengeProgresses.length > 3
            ? 3
            : challengeProgresses.length;

        return ListView.builder(
          itemCount: itemCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final challengeProgress = challengeProgresses[index];
            final challenge = challengeProgress.challenge;

            return _buildHomeChallengeTile(
              challenge: challenge,
              isDark: isDark,
              todayUserChallenges: latestTodayUserChallenges,
              challengeProgress: challengeProgress,
              onNavigateToChallenges: onNavigateToChallenges,
              isCompleted: challengeProgress.completed >= challenge.target,
              progress: (challengeProgress.completed / challenge.target).clamp(
                0.0,
                1.0,
              ),
              index: index,
            );
          },
        );
      },
    );
  }

  LinearGradient _getChallengeGradient(int index) {
    switch (index) {
      case 0:
        return const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)], // Purple
        );
      case 1:
        return const LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)], // Green
        );
      case 2:
        return const LinearGradient(
          colors: [Color(0xFFf093fb), Color(0xFFf5576c)], // Pink
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF4facfe), Color(0xFF00f2fe)], // Blue
        );
    }
  }

  Widget _buildHomeChallengeTile({
    required DailyChallengeModel challenge,
    required bool isDark,
    required UserDailyChallenge todayUserChallenges,
    required ChallengeProgress challengeProgress,
    required VoidCallback onNavigateToChallenges,
    required bool isCompleted,
    required double progress,
    required int index,
  }) {
    return GestureDetector(
      onTap: onNavigateToChallenges,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.grey.shade200,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 5,
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: _getChallengeGradient(index),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  challenge.icon,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            challenge.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black,
                              decoration:
                                  challengeProgress.completed >=
                                      challenge.target
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            challenge.description,
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 12,
                              color: isDark ? Colors.grey : Colors.black,
                              decoration:
                                  challengeProgress.completed >=
                                      challenge.target
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      if (isCompleted)
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF10B981),
                          size: 14,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Small Progress Bar in Tile
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4,
                            backgroundColor: isDark
                                ? Colors.black26
                                : Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation(
                              _getChallengeGradient(index).colors[0],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${challengeProgress.completed}/${challenge.target}",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.grey : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkMood {
  Color textColor = Colors.white;
  Color subTextColor = Colors.white70;
  Color progressBg = Colors.white24;
}

class _LightMood {
  Color textColor = Colors.black87;
  Color subTextColor = Colors.black54;
  Color progressBg = Colors.black12;
}
