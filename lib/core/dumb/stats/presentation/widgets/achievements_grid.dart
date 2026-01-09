import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/achievement_engine.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';

class AchievementsGrid extends StatefulWidget {
  final bool isDark;
  final Function(
    BuildContext context,
    String title,
    String description,
    String icon,
    Color color,
  )
  onAchievementTap;

  const AchievementsGrid({
    super.key,
    required this.isDark,
    required this.onAchievementTap,
  });

  @override
  State<AchievementsGrid> createState() => _AchievementsGridState();
}

class _AchievementsGridState extends State<AchievementsGrid> {
  late AchievementEngine _achievementEngine;

  @override
  void initState() {
    super.initState();
    _achievementEngine = sl<AchievementEngine>();
  }

  Color _getColorForDifficulty(int difficulty) {
    switch (difficulty) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.cyan;
      case 4:
        return Colors.blue;
      case 5:
        return Colors.indigo;
      case 6:
        return Colors.deepPurple;
      case 7:
        return Colors.orange;
      case 8:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _achievementEngine.watchCurrentMonthAchievements(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final achievements = snapshot.data ?? [];

        if (achievements.isEmpty) {
          return Center(
            child: Text(
              'No achievements available',
              style: TextStyle(
                color: widget.isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15, // Increased to give more height
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final item = achievements[index];
            final AchievementEntry achievement =
                item['achievement'] as AchievementEntry;
            final bool unlocked = item['unlocked'] as bool;
            final Color color = _getColorForDifficulty(
              achievement.difficultyRank,
            );

            // Use locale to get correct title/description
            final isArabic = context.locale.languageCode == 'ar';
            final title = isArabic ? achievement.titleAr : achievement.titleEn;
            final description = isArabic
                ? achievement.descriptionAr
                : achievement.descriptionEn;

            return GestureDetector(
              onTap: () {
                widget.onAchievementTap(
                  context,
                  title,
                  description,
                  achievement.icon, // Pass emoji string
                  unlocked ? color : Colors.grey,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  gradient: unlocked
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.isDark
                              ? [
                                  color.withValues(alpha: 0.4),
                                  color.withValues(alpha: 0.2),
                                  const Color(
                                    0xFF1E293B,
                                  ).withValues(alpha: 0.9),
                                ]
                              : [
                                  color.withValues(alpha: 0.3),
                                  color.withValues(alpha: 0.15),
                                  Colors.white,
                                ],
                        )
                      : null,
                  color: unlocked
                      ? null
                      : widget.isDark
                      ? const Color(0xFF1E293B).withValues(alpha: 0.2)
                      : Colors.grey.shade100.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: unlocked
                        ? color.withValues(alpha: 0.5)
                        : widget.isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.shade200,
                    width: unlocked ? 1.5 : 1,
                  ),
                  boxShadow: unlocked
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Opacity(
                  opacity: unlocked ? 1.0 : 0.6,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: unlocked
                              ? widget.isDark
                                    ? color.withValues(alpha: 0.2)
                                    : color.withValues(alpha: 0.15)
                              : widget.isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.grey.shade200,
                        ),
                        child: Text(
                          unlocked ? achievement.icon : '🔒',
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          description,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.8),
                            fontSize: 10,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
