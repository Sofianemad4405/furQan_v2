import 'package:furqan/features/stats/data/enums/stats_enums.dart';

class WeeklyStatPoint {
  final DateTime weekStart;
  final int ayahsRead;
  final int surahsCompleted;
  final int listeningMinutes;
  final int readingMinutes;

  const WeeklyStatPoint({
    required this.weekStart,
    required this.ayahsRead,
    required this.surahsCompleted,
    required this.listeningMinutes,
    required this.readingMinutes,
  });

  factory WeeklyStatPoint.fromJson(Map<String, dynamic> json) {
    return WeeklyStatPoint(
      weekStart: DateTime.parse(json['week_start']),
      ayahsRead: _countAyahsFromJson(json['ayahs_read']),
      surahsCompleted:
          (json['surahs_read_ids'] as List?)?.length ??
          json['surahs_completed'] ??
          0,
      listeningMinutes: (json['listening_minutes'] ?? 0).toInt(),
      readingMinutes: (json['reading_time'] ?? json['reading_minutes'] ?? 0)
          .toInt(),
    );
  }

  // For chart compatibility
  String get label => 'W${_getWeekNumber()}';

  int _getWeekNumber() {
    // Calculate week number in month (1-4)
    final dayOfMonth = weekStart.day;
    return ((dayOfMonth - 1) / 7).floor() + 1;
  }

  /// Get value based on selected metric
  int getValueForMetric(ChartMetric metric) {
    switch (metric) {
      case ChartMetric.ayahsRead:
        return ayahsRead;
      case ChartMetric.surahsCompleted:
        return surahsCompleted;
      case ChartMetric.listeningMinutes:
        return listeningMinutes;
      case ChartMetric.readingMinutes:
        return readingMinutes;
    }
  }
}

/// Helper to count ayahs from the JSONB format {"1": [1,2,3], "2": [1,2]}
int _countAyahsFromJson(dynamic ayahsRead) {
  if (ayahsRead == null) return 0;
  if (ayahsRead is int) return ayahsRead;
  if (ayahsRead is Map) {
    int count = 0;
    for (final value in ayahsRead.values) {
      if (value is List) {
        count += value.length;
      }
    }
    return count;
  }
  return 0;
}
