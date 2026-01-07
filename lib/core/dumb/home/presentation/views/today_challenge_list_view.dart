import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/dumb/home/data/models/daily_challenge_view.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class TodayChallengesList extends StatelessWidget {
  const TodayChallengesList({
    super.key,
    required this.dailyChallenges,
    required this.onNavigateToChallenges,
  });
  final List<DailyChallengeView> dailyChallenges;
  final VoidCallback onNavigateToChallenges;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (dailyChallenges.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView.builder(
      itemCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final challengeProgress = dailyChallenges[index];
        final challenge = challengeProgress;

        return _buildHomeChallengeTile(
          context: context,
          challenge: challenge,
          isArabic: context.watch<LocaleCubit>().isArabic,
          onNavigateToChallenges: onNavigateToChallenges,
          isDark: isDark,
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
    required BuildContext context,
    required DailyChallengeView challenge,
    required bool isArabic,
    required VoidCallback onNavigateToChallenges,
    required bool isDark,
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
                gradient: _getChallengeGradient(challenge.meta.id),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  challenge.meta.icon,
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
                            challenge.meta.localizedTitle(isArabic),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black,
                              decoration: challenge.progress.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            challenge.meta.localizedDescription(isArabic),
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 12,
                              color: isDark ? Colors.grey : Colors.black,
                              decoration: challenge.progress.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      if (challenge.progress.isCompleted)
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
                            value:
                                (challenge.progress.progress /
                                        challenge.meta.target)
                                    .clamp(0.0, 1.0),
                            minHeight: 4,
                            backgroundColor: isDark
                                ? Colors.black26
                                : Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation(
                              _getChallengeGradient(
                                challenge.meta.id,
                              ).colors[0],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${localizeNumber(challenge.progress.progress, context)}/${localizeNumber(challenge.meta.target, context)}",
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
