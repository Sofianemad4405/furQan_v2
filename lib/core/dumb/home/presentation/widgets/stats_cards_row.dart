import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/home/presentation/widgets/stat_card.dart';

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
                    animatedValue.toString(),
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
                      "Today's Progress",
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
                  child: const Text(
                    "Awesome! ✨",
                    style: TextStyle(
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
      label: "Hasanat",
      value: values[0],
      icon: Icons.star_rounded,
      color: Colors.amber,
      onTap: () => showDialog(
        context,
        "HASANAT",
        values[0],
        Icons.star_rounded,
        Colors.amber,
        "Every good deed counts! Keep earning rewards through reading, prayers, and remembrance.",
        isDark,
      ),
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: "Surahs",
      value: values[1],
      icon: Icons.menu_book_rounded,
      color: Colors.blue,
      onTap: () => showDialog(
        context,
        "SURAHS READ",
        values[1],
        Icons.menu_book_rounded,
        Colors.blue,
        "Beautiful progress! Each surah brings you closer to completing the Quran.",
        isDark,
      ),
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: "Minutes",
      value: values[2],
      icon: Icons.access_time_filled_rounded,
      color: const Color(0xFF10B981),
      onTap: () => showDialog(
        context,
        "READING TIME",
        values[2],
        Icons.access_time_filled_rounded,
        const Color(0xFF10B981),
        "Time well spent with the Quran! Every minute is a blessing.",
        isDark,
      ),
    ),
  ),
];
