import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/features/stats/data/models/achievement.dart';
import 'package:furqan/features/stats/data/models/user_achievement.dart';
import 'package:iconsax/iconsax.dart';

class AchievementCard extends StatelessWidget {
  const AchievementCard({
    super.key,
    required this.achievement,
    required this.isDark,
    required this.userAchievement,
  });
  final Achievement achievement;
  final UserAchievement userAchievement;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bool isUnlocked = userAchievement.unlocked;
    final isArabic = context.watch<LocaleCubit>().isArabic;

    return Container(
      decoration: BoxDecoration(
        gradient: isUnlocked
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF064E3B), const Color(0xFF065F46)]
                    : [const Color(0xFFD1FAE5), const Color(0xFFA7F3D0)],
              )
            : null,
        // color: !isUnlocked
        //     ? (isDark
        //           ? const Color.fromARGB(255, 192, 38, 38)
        //           : Colors.grey[100])
        // : null,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? (isDark ? const Color(0xFF10B981) : const Color(0xFF059669))
              : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
          width: isUnlocked ? 2 : 1,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color:
                      (isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFF059669))
                          .withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Achievement Icon
                Opacity(
                  opacity: isUnlocked ? 1.0 : 0.4,
                  child: Text(
                    achievement.icon,
                    style: TextStyle(
                      fontSize: 32,
                      color: isUnlocked
                          ? null
                          : (isDark ? Colors.grey[600] : Colors.grey[400]),
                    ),
                  ),
                ),
                const Spacer(),
                // Tick or Lock Icon
                if (isUnlocked)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF10B981)
                          : const Color(0xFF059669),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Iconsax.tick_circle,
                      color: Colors.white,
                      size: 16,
                    ),
                  )
                else
                  Icon(
                    Iconsax.lock,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                    size: 16,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Achievement Title
            Text(
              isArabic ? achievement.titleAr : achievement.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isUnlocked ? FontWeight.w700 : FontWeight.w600,
                color: isUnlocked
                    ? (isDark ? Colors.white : Colors.grey[900])
                    : (isDark ? Colors.grey[500] : Colors.grey[600]),
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            // Achievement Description
            Text(
              isArabic ? achievement.descriptionAr : achievement.description,
              style: TextStyle(
                fontSize: 12,
                color: isUnlocked
                    ? (isDark ? Colors.grey[300] : Colors.grey[700])
                    : (isDark ? Colors.grey[600] : Colors.grey[500]),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
