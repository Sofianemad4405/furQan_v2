import 'package:flutter/material.dart';
import 'package:furqan/core/widgets/shimmers/current_streak_shimmer.dart';
import 'package:furqan/core/widgets/shimmers/home_stats_shimmer.dart';
import 'package:furqan/core/widgets/shimmers/main_challenges_grid_shimmer.dart';
import 'package:furqan/core/widgets/shimmers/shimmer_container.dart';
import 'package:furqan/core/widgets/shimmers/today_challenges_shimmer.dart';
import 'package:gap/gap.dart';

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
