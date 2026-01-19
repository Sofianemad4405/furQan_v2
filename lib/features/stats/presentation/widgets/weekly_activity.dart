import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/dumb/stats/data/enums/stats_enums.dart';
import 'package:furqan/features/home/presentation/widgets/custom_container.dart';
import 'package:furqan/features/stats/data/models/weekly_progress.dart';

class WeeklyActivity extends StatelessWidget {
  const WeeklyActivity({
    super.key,
    required this.isDark,
    required this.weeklyProgress,
    required this.selectedMetric,
    required this.onMetricChanged,
  });
  final bool isDark;
  final List<WeeklyProgress> weeklyProgress;
  final ChartMetric selectedMetric;
  final ValueChanged<ChartMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    // Calculate max value for selected metric
    int maxValue = 0;
    for (final day in weeklyProgress) {
      final value = day.getValueForMetric(selectedMetric);
      if (value > maxValue) maxValue = value;
    }
    if (maxValue == 0) maxValue = 1; // Avoid division by zero

    return CustomContainer(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  size: 20,
                  color: isDark ? Colors.grey[200] : Colors.grey[800],
                ),
                const SizedBox(width: 8),
                Text(
                  'stats_this_week'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.grey[200] : Colors.grey[800],
                  ),
                ),
                const Spacer(),
                // Metric selector dropdown
                _MetricSelector(
                  isDark: isDark,
                  selectedMetric: selectedMetric,
                  onChanged: onMetricChanged,
                ),
              ],
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * .2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: weeklyProgress.map((day) {
                  final value = day.getValueForMetric(selectedMetric);
                  final barHeight = maxValue > 0
                      ? (value / maxValue * 80).clamp(4.0, 80.0)
                      : 4.0;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0,
                              end: barHeight,
                            ),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            builder: (context, animValue, child) {
                              return Container(
                                height: animValue,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: _getGradientColors(selectedMetric),
                                  ),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            day.day,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            value.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _getValueColor(selectedMetric, isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getGradientColors(ChartMetric metric) {
    switch (metric) {
      case ChartMetric.ayahsRead:
        return [const Color(0xFF10B981), const Color(0xFF34D399)];
      case ChartMetric.surahsCompleted:
        return [const Color(0xFF3B82F6), const Color(0xFF60A5FA)];
      case ChartMetric.listeningMinutes:
        return [const Color(0xFF8B5CF6), const Color(0xFFA78BFA)];
    }
  }

  Color _getValueColor(ChartMetric metric, bool isDark) {
    switch (metric) {
      case ChartMetric.ayahsRead:
        return isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
      case ChartMetric.surahsCompleted:
        return isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
      case ChartMetric.listeningMinutes:
        return isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED);
    }
  }
}

class _MetricSelector extends StatelessWidget {
  const _MetricSelector({
    required this.isDark,
    required this.selectedMetric,
    required this.onChanged,
  });

  final bool isDark;
  final ChartMetric selectedMetric;
  final ValueChanged<ChartMetric> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.grey.shade300,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ChartMetric>(
          value: selectedMetric,
          isDense: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: isDark ? Colors.white70 : Colors.grey[700],
          ),
          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.grey[800],
          ),
          items: ChartMetric.values.map((metric) {
            return DropdownMenuItem<ChartMetric>(
              value: metric,
              child: Text(
                metric.labelKey.tr(),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white : Colors.grey[800],
                ),
              ),
            );
          }).toList(),
          onChanged: (metric) {
            if (metric != null) onChanged(metric);
          },
        ),
      ),
    );
  }
}
