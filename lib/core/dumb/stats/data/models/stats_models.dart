class StatsChartPoint {
  final DateTime date;
  final double value; // normalized 0 → 1
  final String label;

  StatsChartPoint({
    required this.date,
    required this.value,
    required this.label,
  });
}

class TodayStats {
  final int hassanat;
  final int ayahsRead;
  final int readingMinutes;

  TodayStats({
    required this.hassanat,
    required this.ayahsRead,
    required this.readingMinutes,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      hassanat: json['hassanat'] ?? 0,
      ayahsRead: json['ayahs_read'] ?? 0,
      readingMinutes: json['reading_minutes'] ?? 0,
    );
  }
}
