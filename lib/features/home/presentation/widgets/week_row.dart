import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/features/home_widget/services/prayer_widget_schedule.dart';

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

  String _getDualDateHeader(BuildContext context) {
    final now = DateTime.now();
    final isArabic = context.locale.languageCode == 'ar';
    return PrayerWidgetSchedule.formatDualDate(
      now,
      isArabic: isArabic,
    ).combined;
  }

  bool _showHijri = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Hijri Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _showHijri = !_showHijri;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showHijri
                          ? Icons.nightlight_round
                          : Icons.calendar_month_rounded,
                      size: 14,
                      color: widget.textColor,
                    ),
                    const SizedBox(width: FurqanSpace.xs),
                    Text(
                      _showHijri
                          ? 'common_hijri'.tr()
                          : 'common_gregorian'.tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: widget.textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: FurqanSpace.sm),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _getDualDateHeader(context),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: FurqanType.caption,
                    fontWeight: FontWeight.bold,
                    fontFamily: context.locale.languageCode == 'ar'
                        ? FurqanType.arabicFamily
                        : null,
                    color: widget.textColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        Row(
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

            return Expanded(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _getLocalizedDay(index),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isToday ? widget.textColor : widget.subColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isToday
                          ? FurqanColors.emeraldBright
                          : (widget.isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.grey.shade200),
                      shape: BoxShape.circle,
                      boxShadow: isToday
                          ? [
                              const BoxShadow(
                                color: FurqanColors.emeraldBright,
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ]
                          : [],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _showHijri
                            ? localizeNumber(
                                UnifiedPrayerTimesRepository.gregorianToHijri(
                                      date,
                                    )['day'] ??
                                    1,
                                context,
                              )
                            : localizeNumber(date.day, context),
                        style: TextStyle(
                          fontSize: FurqanType.caption,
                          fontWeight: FontWeight.bold,
                          color: isToday
                              ? Colors.white
                              : (widget.isDark
                                    ? Colors.white70
                                    : Colors.black87),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
