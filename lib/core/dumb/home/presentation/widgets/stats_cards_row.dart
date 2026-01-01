import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/home/presentation/widgets/stat_card.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class StatsCardsRow extends StatelessWidget {
  const StatsCardsRow({
    super.key,
    required this.isDark,
    required this.context,
    required this.values,
  });
  final bool isDark;
  final BuildContext context;
  final List<String> values;

  void _showStatDialog(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    String description,
    bool isDark,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1E293B),
                      color.withOpacity(0.2),
                      const Color(0xFF0F172A),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, color.withOpacity(0.1)],
                  ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? color.withOpacity(0.3) : color.withOpacity(0.2),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated icon with glow effect
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(icon, size: 32, color: Colors.white),
              ),
              const SizedBox(height: 20),
              // Title
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Colors.grey[600],
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              // Value with animation
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: int.tryParse(value) ?? 0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, child) {
                  return Text(
                    localizeNumber(animatedValue, context),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                      shadows: [
                        Shadow(color: color.withOpacity(0.3), blurRadius: 10),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              // Description
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14, color: color),
                    const SizedBox(width: 8),
                    Text(
                      'home_today_progress'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white60 : Colors.grey[600],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              // Close button
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    'home_stat_dialog_awesome'.tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: statsCards(isDark, context, values, _showStatDialog));
  }
}

List<Widget> statsCards(
  bool isDark,
  BuildContext context,
  List<String> values,
  void Function(BuildContext, String, String, IconData, Color, String, bool)
  showDialog,
) => [
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: 'home_stat_hasanat'.tr(),
      value: values[0],
      icon: Icons.star_rounded,
      color: Colors.amber,
      onTap: () => showDialog(
        context,
        'home_stat_hasanat_title'.tr(),
        values[0],
        Icons.star_rounded,
        Colors.amber,
        'home_stat_hasanat_desc'.tr(),
        isDark,
      ),
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: 'home_stat_surahs'.tr(),
      value: values[1],
      icon: Icons.menu_book_rounded,
      color: Colors.blue,
      onTap: () => showDialog(
        context,
        'home_stat_surahs_title'.tr(),
        values[1],
        Icons.menu_book_rounded,
        Colors.blue,
        'home_stat_surahs_desc'.tr(),
        isDark,
      ),
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: 'home_stat_minutes'.tr(),
      value: values[2],
      icon: Icons.access_time_filled_rounded,
      color: const Color(0xFF10B981),
      onTap: () => showDialog(
        context,
        'home_stat_minutes_title'.tr(),
        values[2],
        Icons.access_time_filled_rounded,
        const Color(0xFF10B981),
        'home_stat_minutes_desc'.tr(),
        isDark,
      ),
    ),
  ),
];
