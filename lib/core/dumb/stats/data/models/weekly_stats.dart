class WeeklyStatPoint {
  final DateTime weekStart;
  final int hassanat;
  final int readingMinutes;
  final int ayahsRead;

  const WeeklyStatPoint({
    required this.weekStart,
    required this.hassanat,
    required this.readingMinutes,
    required this.ayahsRead,
  });

  factory WeeklyStatPoint.fromJson(Map<String, dynamic> json) {
    return WeeklyStatPoint(
      weekStart: DateTime.parse(json['week_start']),
      // Support both 'hassanat' and 'total_hassanat'
      hassanat: json['total_hassanat'] ?? json['hassanat'] ?? 0,
      readingMinutes: (json['reading_time'] ?? json['reading_minutes'] ?? 0)
          .toInt(),
      ayahsRead: _countAyahsFromJson(json['ayahs_read']),
    );
  }

  // For chart compatibility
  double get value => hassanat.toDouble();
  String get label => 'W${_getWeekNumber()}';

  int _getWeekNumber() {
    // Calculate week number in month (1-4)
    final dayOfMonth = weekStart.day;
    return ((dayOfMonth - 1) / 7).floor() + 1;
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
