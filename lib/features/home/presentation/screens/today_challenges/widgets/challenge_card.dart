import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/home/presentation/models/challenge_model.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';

class ChallengeCard extends StatelessWidget {
  final Challenge challenge;
  final VoidCallback onComplete;
  final Function(int) onAddProgress;
  final bool isCompleting;
  final bool isDark;

  const ChallengeCard({
    super.key,
    required this.challenge,
    required this.onComplete,
    required this.onAddProgress,
    required this.isCompleting,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final progressPercentage = (challenge.current / challenge.target) * 100;
    final iconData = _getChallengeIcon(challenge.type);
    final gradientColors = _getChallengeGradient(challenge.type);

    return CustomContainer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: gradientColors),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(iconData, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              challenge.title.tr(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isDark
                                    ? Colors.white
                                    : Colors.grey.shade900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              challenge.description.tr(),
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (challenge.completed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? EmeraldColors.emerald900
                          : EmeraldColors.emerald100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: EmeraldColors.emerald,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'common_completed'.tr(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? EmeraldColors.emerald300
                                : EmeraldColors.emerald800,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${'challenges_progress'.tr()}: ${challenge.current}/${challenge.target}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '${progressPercentage.round()}%',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? EmeraldColors.emerald400
                            : EmeraldColors.emerald600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progressPercentage / 100,
                    minHeight: 12,
                    backgroundColor: challenge.completed
                        ? (isDark
                              ? EmeraldColors.emerald800
                              : EmeraldColors.emerald200)
                        : (isDark
                              ? Colors.grey.shade700
                              : Colors.grey.shade200),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      challenge.completed
                          ? EmeraldColors.emerald
                          : gradientColors[0],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Reward and Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: Colors.yellow.shade700,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${'duaas_reward'.tr()}: +${challenge.reward} ${'stats_hasanat'.tr()}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (challenge.completed)
                  Text(
                    '✓ ${'challenges_earned'.tr()}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? EmeraldColors.emerald400
                          : EmeraldColors.emerald600,
                    ),
                  )
                else
                  _buildActionButtons(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    switch (challenge.type) {
      case ChallengeType.charity:
        return ElevatedButton(
          onPressed: isCompleting ? null : onComplete,
          style: ElevatedButton.styleFrom(
            backgroundColor: EmeraldColors.emerald,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 2,
          ),
          child: Text(
            isCompleting
                ? 'common_completing'.tr()
                : 'challenges_mark_complete'.tr(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        );

      case ChallengeType.dhikr:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: () => onAddProgress(10),
              icon: const Icon(Icons.add, size: 14),
              label: const Text('+10', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: EmeraldColors.emerald,
                side: const BorderSide(color: EmeraldColors.emerald),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: onComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'common_complete'.tr(),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        );

      case ChallengeType.duas:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: () => onAddProgress(1),
              icon: const Icon(Icons.add, size: 14),
              label: const Text('+1', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.green.shade700,
                side: BorderSide(color: Colors.green.shade700),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: onComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'common_complete'.tr(),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        );

      case ChallengeType.reading:
        return ElevatedButton(
          onPressed: onComplete,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'challenges_complete_reading'.tr(),
            style: const TextStyle(fontSize: 12),
          ),
        );

      case ChallengeType.prayer:
        return ElevatedButton(
          onPressed: onComplete,
          style: ElevatedButton.styleFrom(
            backgroundColor: EmeraldColors.emerald,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'challenges_mark_complete'.tr(),
            style: const TextStyle(fontSize: 12),
          ),
        );
    }
  }

  IconData _getChallengeIcon(ChallengeType type) {
    switch (type) {
      case ChallengeType.reading:
        return Icons.menu_book;
      case ChallengeType.duas:
        return Icons.favorite;
      case ChallengeType.dhikr:
        return Icons.auto_awesome;
      case ChallengeType.charity:
        return Icons.volunteer_activism;
      case ChallengeType.prayer:
        return Icons.mosque;
    }
  }

  List<Color> _getChallengeGradient(ChallengeType type) {
    switch (type) {
      case ChallengeType.reading:
        return [Colors.blue.shade500, Colors.blue.shade700];
      case ChallengeType.duas:
        return [Colors.green.shade500, Colors.green.shade700];
      case ChallengeType.dhikr:
        return [Colors.purple.shade500, Colors.purple.shade700];
      case ChallengeType.charity:
        return [Colors.pink.shade500, Colors.pink.shade700];
      case ChallengeType.prayer:
        return [EmeraldColors.emerald500, EmeraldColors.emerald700];
    }
  }
}
