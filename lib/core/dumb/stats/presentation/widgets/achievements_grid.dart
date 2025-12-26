import 'package:flutter/material.dart';

class AchievementsGrid extends StatelessWidget {
  final bool isDark;
  final Function(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
  )
  onAchievementTap;

  const AchievementsGrid({
    super.key,
    required this.isDark,
    required this.onAchievementTap,
  });

  @override
  Widget build(BuildContext context) {
    final achievements = [
      {
        'title': 'First Steps',
        'desc': 'Read first surah',
        'icon': Icons.star,
        'color': Colors.orange,
        'unlocked': true,
      },
      {
        'title': 'Consistent',
        'desc': '7 day streak',
        'icon': Icons.local_fire_department,
        'color': Colors.red,
        'unlocked': true,
      },
      {
        'title': 'Surah Master',
        'desc': '20 Surahs',
        'icon': Icons.menu_book,
        'color': Colors.indigo,
        'unlocked': false,
      },
      {
        'title': 'Night Reader',
        'desc': 'Read after Isha',
        'icon': Icons.dark_mode,
        'color': Colors.deepPurple,
        'unlocked': false,
      },
      {
        'title': 'Champion',
        'desc': '50 Challenges',
        'icon': Icons.emoji_events,
        'color': Colors.amber,
        'unlocked': false,
      },
      {
        'title': 'Duas Master',
        'desc': '100 Duas',
        'icon': Icons.volunteer_activism,
        'color': Colors.teal,
        'unlocked': true,
      },
      {
        'title': 'Dhikr Champ',
        'desc': '1000 Dhikr',
        'icon': Icons.bolt,
        'color': Colors.cyan,
        'unlocked': false,
      },
      {
        'title': 'Devoted',
        'desc': '30 day streak',
        'icon': Icons.diamond,
        'color': Colors.pink,
        'unlocked': false,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final item = achievements[index];
        final bool unlocked = item['unlocked'] as bool;
        final Color color = item['color'] as Color;

        return GestureDetector(
          onTap: () {
            String dialogDescription;
            if (unlocked) {
              // Meaningful descriptions for unlocked achievements
              switch (item['title']) {
                case 'First Steps':
                  dialogDescription =
                      'Congratulations! You\'ve completed your first surah. This is the beginning of a beautiful journey with the Quran. May Allah bless your efforts.';
                  break;
                case 'Consistent':
                  dialogDescription =
                      'Amazing! You\'ve maintained a 7-day reading streak. Your dedication is truly inspiring. Keep up the excellent work!';
                  break;
                case 'Duas Master':
                  dialogDescription =
                      'Masha\'Allah! You\'ve completed 100 Duas. Your commitment to supplication is remarkable. May all your duas be accepted.';
                  break;
                default:
                  dialogDescription =
                      'Achievement unlocked! ${item['desc']}. Keep up the great work on your spiritual journey.';
              }
            } else {
              // Meaningful descriptions for locked achievements
              switch (item['title']) {
                case 'Surah Master':
                  dialogDescription =
                      'Complete 20 different Surahs to unlock this achievement. Continue your journey through the Quran to achieve this milestone.';
                  break;
                case 'Night Reader':
                  dialogDescription =
                      'Read the Quran after Isha prayer to unlock this special achievement. The night hours are blessed for reflection and recitation.';
                  break;
                case 'Champion':
                  dialogDescription =
                      'Complete 50 daily challenges to earn this prestigious achievement. Keep challenging yourself daily to reach this goal.';
                  break;
                case 'Dhikr Champ':
                  dialogDescription =
                      'Perform 1000 Dhikr to unlock this achievement. Remember Allah often to reach this spiritual milestone.';
                  break;
                case 'Devoted':
                  dialogDescription =
                      'Maintain a 30-day reading streak to unlock this achievement. Consistency is the key to spiritual growth. You\'re on the right path!';
                  break;
                default:
                  dialogDescription =
                      'This achievement is locked. ${item['desc']}. Keep working towards unlocking it!';
              }
            }

            onAchievementTap(
              context,
              item['title'] as String,
              dialogDescription,
              unlocked ? item['icon'] as IconData : Icons.lock,
              unlocked ? color : Colors.grey,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: unlocked
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              color.withOpacity(0.3),
                              color.withOpacity(0.15),
                              const Color(0xFF1E293B).withOpacity(0.8),
                            ]
                          : [
                              color.withOpacity(0.2),
                              color.withOpacity(0.1),
                              Colors.white.withOpacity(0.9),
                            ],
                    )
                  : null,
              color: unlocked
                  ? null
                  : isDark
                  ? const Color(0xFF1E293B).withOpacity(0.3)
                  : Colors.grey.shade100.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: unlocked
                    ? isDark
                          ? color.withOpacity(0.3)
                          : color.withOpacity(0.5)
                    : isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade300,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: unlocked
                        ? isDark
                              ? color.withOpacity(0.2)
                              : color.withOpacity(0.15)
                        : isDark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey.shade200,
                    boxShadow: unlocked
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.4),
                              blurRadius: 12,
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    unlocked ? item['icon'] as IconData : Icons.lock_outline,
                    color: unlocked
                        ? color
                        : isDark
                        ? Colors.blueGrey[600]
                        : Colors.grey[500],
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item['title'] as String,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['desc'] as String,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
