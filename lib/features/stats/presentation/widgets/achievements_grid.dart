import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/achievement_engine.dart';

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
  late final Stream<List<AchievementSummary>> _achievements;

  @override
  void initState() {
    super.initState();
    _achievements = context
        .read<AchievementEngine>()
        .watchCurrentMonthAchievements();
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
    return StreamBuilder<List<AchievementSummary>>(
      stream: _achievements,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(child: Text('errors_general'.tr()));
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

        // Landscape detection
        final isLandscape =
            MediaQuery.of(context).orientation == Orientation.landscape;
        final crossAxisCount = isLandscape ? 4 : 2;
        final spacing = isLandscape ? 6.0 : 12.0;
        final aspectRatio = isLandscape ? 1.8 : 1.15;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            final unlocked = achievement.unlocked;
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
                      ? FurqanColors.nightRaised.withValues(alpha: 0.2)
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(isLandscape ? 6 : 10),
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
                          style: TextStyle(fontSize: isLandscape ? 16 : 24),
                        ),
                      ),
                      SizedBox(height: isLandscape ? 4 : 8),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 4 : 10,
                        ),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: isLandscape ? 10 : 13,
                            fontFamily: FurqanType.arabicFamily,
                          ),
                        ),
                      ),
                      SizedBox(height: isLandscape ? 2 : 4),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 4 : 10,
                        ),
                        child: Text(
                          description,
                          textAlign: TextAlign.center,
                          maxLines: isLandscape ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.8),
                            fontSize: isLandscape ? 8 : 10,
                            fontFamily: FurqanType.arabicFamily,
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
