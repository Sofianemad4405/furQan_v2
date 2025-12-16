import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/home/presentation/screens/today_challenges/today_challenges.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';
import 'package:furqan/features/user_data/models/daily_challenge_model.dart';
import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class TodayChallengesList extends StatelessWidget {
  const TodayChallengesList({
    super.key,
    required this.userProgress,
    required this.dailyChallenges,
    required this.todayUserChallenges,
  });
  final UserProgress userProgress;
  final List<DailyChallengeModel> dailyChallenges;
  final UserDailyChallenge? todayUserChallenges;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDarkMood();
    final isArabic = context.watch<LocaleCubit>().isArabic;
    final dynamic colors = isDark ? _DarkMood() : _LightMood();

    // Get challenge progresses from todayUserChallenges
    final challengeProgresses = todayUserChallenges?.challenges ?? [];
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

        return GestureDetector(
          onTap: () {
            Navigator.of(
              context,
            ).push(GetPageRoute(page: () => const DailyChallengesScreen()));
          },
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: CustomContainer(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        // Challenge Emoji Icon
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: _getChallengeGradient(index),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              challenge.icon, // Emoji from database
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                        const Gap(12),
                        // Challenge Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic ? challenge.titleAr : challenge.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Gap(2),
                              Text(
                                isArabic
                                    ? challenge.descriptionAr
                                    : challenge.description,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.subTextColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Gap(4),
                              Row(
                                children: [
                                  Text(
                                    '${challengeProgress.completed}/${challenge.target}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: colors.textColor,
                                    ),
                                  ),
                                  const Gap(8),
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value:
                                          (challengeProgress.completed /
                                                  challenge.target)
                                              .clamp(0.0, 1.0),
                                      backgroundColor: colors.progressBg,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Color(0xFF667eea),
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Completion Check
                        if (challengeProgress.completed >= challenge.target)
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 24,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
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
