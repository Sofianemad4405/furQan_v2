import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class WeekRow extends StatefulWidget {
  const WeekRow({
    super.key,
    required this.isDark,
    required this.days,
    required this.currentWeekday,
    required this.textColor,
    required this.subColor,
  });
  final bool isDark;
  final List<String> days;
  final int currentWeekday;
  final Color textColor;
  final Color subColor;

  @override
  State<WeekRow> createState() => _WeekRowState();
}

class _WeekRowState extends State<WeekRow> {
  /// Get localized day abbreviation
  String _getLocalizedDay(int index) {
    final dayKeys = [
      'home_day_mon',
      'home_day_tue',
      'home_day_wed',
      'home_day_thu',
      'home_day_fri',
      'home_day_sat',
      'home_day_sun',
    ];
    return dayKeys[index].tr();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: widget.days.asMap().entries.map((entry) {
        final index = entry.key;
        final dayNumber = index + 1; // 1-7 for Mon-Sun

        // Calculate the date for this day
        final daysFromMonday = dayNumber - 1; // 0-6
        final currentDaysFromMonday = widget.currentWeekday - 1; // 0-6
        final daysDiff = daysFromMonday - currentDaysFromMonday;
        final date = DateTime.now().add(Duration(days: daysDiff));

        final isToday = dayNumber == widget.currentWeekday;

        return Column(
          children: [
            Text(
              _getLocalizedDay(index),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isToday ? widget.textColor : widget.subColor,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday
                    ? const Color(0xFF10B981)
                    : (widget.isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade200),
                shape: BoxShape.circle,
                boxShadow: isToday
                    ? [
                        const BoxShadow(
                          color: Color(0xFF10B981),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: Text(
                localizeNumber(date.day, context),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isToday
                      ? Colors.white
                      : (widget.isDark ? Colors.white70 : Colors.black87),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
