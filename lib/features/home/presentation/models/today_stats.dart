/// Stats model for displaying today's or specific date stats
class TodayStats {
  final int hassanat;
  final double readingTimeMinutes;
  final int ayahsCompleted;
  final int listeningMinutes;
  final int dailyChallengesCompleted;

  final List<int> surahsCompletedIds;
  final List<int> challengesCompletedIds;

  TodayStats({
    required this.hassanat,
    required this.readingTimeMinutes,
    required this.ayahsCompleted,
    required this.listeningMinutes,
    required this.dailyChallengesCompleted,
    this.surahsCompletedIds = const [],
    this.challengesCompletedIds = const [],
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      // Support both 'hassanat' and 'total_hassanat' for backward compatibility
      hassanat: json['total_hassanat'] ?? json['hassanat'] ?? 0,
      readingTimeMinutes: (json['reading_time'] ?? json['reading_minutes'] ?? 0)
          .toDouble(),
      ayahsCompleted: _countAyahsFromJson(json['ayahs_read']),
      dailyChallengesCompleted: json['daily_challenges_completed'] ?? 0,
      listeningMinutes: (json['listening_minutes'] ?? 0).toInt(),
      surahsCompletedIds: List<int>.from(json['surahs_completed_ids'] ?? []),
      challengesCompletedIds: List<int>.from(
        json['challenges_completed_ids'] ?? [],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_hassanat': hassanat,
      'reading_time': readingTimeMinutes,
      'ayahs_read': ayahsCompleted,
      'daily_challenges_completed': dailyChallengesCompleted,
      'listening_minutes': listeningMinutes,
      'surahs_completed_ids': surahsCompletedIds,
      'challenges_completed_ids': challengesCompletedIds,
    };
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
