import 'package:easy_localization/easy_localization.dart';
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
        'key': 'first_steps',
        'icon': Icons.star,
        'color': Colors.orange,
        'unlocked': true,
      },
      {
        'key': 'consistent',
        'icon': Icons.local_fire_department,
        'color': Colors.red,
        'unlocked': true,
      },
      {
        'key': 'surah_master',
        'icon': Icons.menu_book,
        'color': Colors.indigo,
        'unlocked': false,
      },
      {
        'key': 'night_reader',
        'icon': Icons.dark_mode,
        'color': Colors.deepPurple,
        'unlocked': false,
      },
      {
        'key': 'champion',
        'icon': Icons.emoji_events,
        'color': Colors.amber,
        'unlocked': false,
      },
      {
        'key': 'duas_master',
        'icon': Icons.volunteer_activism,
        'color': Colors.teal,
        'unlocked': true,
      },
      {
        'key': 'dhikr_champ',
        'icon': Icons.bolt,
        'color': Colors.cyan,
        'unlocked': false,
      },
      {
        'key': 'devoted',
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
        final String key = item['key'] as String;
        final bool unlocked = item['unlocked'] as bool;
        final Color color = item['color'] as Color;

        return GestureDetector(
          onTap: () {
            String dialogDescription;
            final String titleKey = 'achievement_${key}_title';
            final String descKey = 'achievement_${key}_desc';
            final String dialogKey = 'achievement_${key}_dialog';

            if (unlocked) {
              dialogDescription = dialogKey.tr();
              // If the translation key is not found, fallback to generic
              if (dialogDescription == dialogKey) {
                dialogDescription = 'achievement_generic_unlocked_dialog'.tr(
                  namedArgs: {'desc': descKey.tr()},
                );
              }
            } else {
              final String lockedDialogKey = '${dialogKey}_locked';
              dialogDescription = lockedDialogKey.tr();
              if (dialogDescription == lockedDialogKey) {
                dialogDescription = 'achievement_generic_locked_dialog'.tr(
                  namedArgs: {'desc': descKey.tr()},
                );
              }
            }

            onAchievementTap(
              context,
              titleKey.tr(),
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
                  'achievement_${key}_title'.tr(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'achievement_${key}_desc'.tr(),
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
