import 'package:furqan/features/stats/data/enums/stats_enums.dart';

/// Stats model for displaying today's or specific date stats
class TodayStats {
  final double readingTimeMinutes;
  final int ayahsCompleted;
  final int listeningMinutes;
  final int dailyChallengesCompleted;

  final List<int> surahsCompletedIds;
  final List<int> challengesCompletedIds;

  final List<Map<String, int>>
  ayahsReadDetails; // [{"surah": 1, "verse": 5}, ...]

  TodayStats({
    required this.readingTimeMinutes,
    required this.ayahsCompleted,
    required this.listeningMinutes,
    required this.dailyChallengesCompleted,
    this.surahsCompletedIds = const [],
    this.challengesCompletedIds = const [],
    this.ayahsReadDetails = const [],
  });

  /// Number of surahs completed
  int get surahsCompleted => surahsCompletedIds.length;

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    final ayahsReadRaw = json['ayahs_read'];
    final details = _getAyahDetails(ayahsReadRaw);

    return TodayStats(
      readingTimeMinutes: (json['reading_time'] ?? json['reading_minutes'] ?? 0)
          .toDouble(),
      ayahsCompleted: _countAyahsFromJson(ayahsReadRaw),
      dailyChallengesCompleted: json['daily_challenges_completed'] ?? 0,
      listeningMinutes: (json['listening_minutes'] ?? 0).toInt(),
      surahsCompletedIds: List<int>.from(
        json['surahs_completed_ids'] ?? json['surahs_read_ids'] ?? [],
      ),
      challengesCompletedIds: List<int>.from(
        json['challenges_completed_ids'] ?? [],
      ),
      ayahsReadDetails: details,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reading_time': readingTimeMinutes,
      'ayahs_read': ayahsCompleted,
      'daily_challenges_completed': dailyChallengesCompleted,
      'listening_minutes': listeningMinutes,
      'surahs_completed_ids': surahsCompletedIds,
      'challenges_completed_ids': challengesCompletedIds,
    };
  }

  /// Get value based on selected metric
  int getValueForMetric(ChartMetric metric) {
    switch (metric) {
      case ChartMetric.ayahsRead:
        return ayahsCompleted;
      case ChartMetric.surahsCompleted:
        return surahsCompleted;
      case ChartMetric.listeningMinutes:
        return listeningMinutes;
      case ChartMetric.readingMinutes:
        return readingTimeMinutes.toInt();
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

List<Map<String, int>> _getAyahDetails(dynamic ayahsRead) {
  final List<Map<String, int>> details = [];
  if (ayahsRead is Map) {
    try {
      final surahIndices =
          ayahsRead.keys
              .map((k) => int.tryParse(k.toString()))
              .whereType<int>()
              .toList()
            ..sort();

      for (final surahIdx in surahIndices) {
        final verseList = ayahsRead[surahIdx.toString()];
        if (verseList is List) {
          final sortedVerses = List<int>.from(verseList)..sort();
          for (final verseIdx in sortedVerses) {
            details.add({'surah': surahIdx, 'verse': verseIdx});
          }
        }
      }
    } catch (e) {
      // Silently fail
    }
  }
  return details;
}
