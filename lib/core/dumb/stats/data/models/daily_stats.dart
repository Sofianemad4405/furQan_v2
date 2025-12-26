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
  final int surahsRead;
  final int readingMinutes;
  final int listeningMinutes;
  final int duasRecited;
  final int zikrCount;

  TodayStats({
    required this.hassanat,
    required this.ayahsRead,
    required this.readingMinutes,
    required this.surahsRead,
    required this.listeningMinutes,
    required this.duasRecited,
    required this.zikrCount,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      hassanat: json['hassanat'] ?? 0,
      ayahsRead: json['ayahs_read'] ?? 0,
      readingMinutes: json['reading_minutes'] ?? 0,
      surahsRead: json['surahs_read'] ?? 0,
      listeningMinutes: json['listening_minutes'] ?? 0,
      duasRecited: json['duas_recited'] ?? 0,
      zikrCount: json['zikr_count'] ?? 0,
    );
  }
}
