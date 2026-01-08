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
  final int listeningMinutes;
  final int duasRecited;
  final int zikrCount;

  TodayStats({
    required this.hassanat,
    required this.ayahsRead,
    required this.readingMinutes,
    required this.listeningMinutes,
    required this.duasRecited,
    required this.zikrCount,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      // Support both 'hassanat' and 'total_hassanat' for backward compatibility
      hassanat: json['total_hassanat'] ?? json['hassanat'] ?? 0,
      ayahsRead: _countAyahsFromJson(json['ayahs_read']),
      readingMinutes: (json['reading_time'] ?? json['reading_minutes'] ?? 0)
          .toInt(),
      listeningMinutes: (json['listening_minutes'] ?? 0).toInt(),
      duasRecited: json['duas_recited'] ?? 0,
      // Support both 'zikr_count' and 'azkar_recited'
      zikrCount: json['azkar_recited'] ?? json['zikr_count'] ?? 0,
    );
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
