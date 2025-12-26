class WeeklyStatPoint {
  final DateTime weekStart;
  final int hassanat;
  final int readingMinutes;
  final int surahsRead;

  const WeeklyStatPoint({
    required this.weekStart,
    required this.hassanat,
    required this.readingMinutes,
    required this.surahsRead,
  });

  factory WeeklyStatPoint.fromJson(Map<String, dynamic> json) {
    return WeeklyStatPoint(
      weekStart: DateTime.parse(json['week_start']),
      hassanat: json['hassanat'] ?? 0,
      readingMinutes: json['reading_minutes'] ?? 0,
      surahsRead: json['surahs_read'] ?? 0,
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
