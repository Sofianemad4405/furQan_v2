import 'package:furqan/features/stats/data/enums/stats_enums.dart';

class MonthlyStats {
  final int totalAyahsRead;
  final int totalReadingMinutes;
  final int surahsCompleted;
  final int currentStreak;
  final int longestStreak;
  final int quranProgress; // percentage 0-100
  final int dailyChallengesCompleted;
  final int totalDailyChallenges;
  final int duasRecited;
  final int azkarDone;
  final int listeningMinutes;
  final int ahadithRead;
  final List<int> surahsCompletedIds;
  final List<int> challengesCompletedIds;

  /// Combined duas and azkar count
  int get totalAzkarAndDuas => duasRecited + azkarDone;

  MonthlyStats({
    required this.totalAyahsRead,
    required this.totalReadingMinutes,
    required this.surahsCompleted,
    required this.currentStreak,
    required this.longestStreak,
    required this.quranProgress,
    required this.dailyChallengesCompleted,
    required this.totalDailyChallenges,
    required this.duasRecited,
    required this.azkarDone,
    required this.listeningMinutes,
    required this.ahadithRead,
    this.surahsCompletedIds = const [],
    this.challengesCompletedIds = const [],
  });

  factory MonthlyStats.fromJson(Map<String, dynamic> json) {
    return MonthlyStats(
      totalAyahsRead: json['total_ayahs_read'] ?? 0,
      totalReadingMinutes: json['total_reading_minutes'] ?? 0,
      surahsCompleted: json['surahs_completed'] ?? 0,
      currentStreak: json['current_streak'] ?? 0,
      longestStreak: json['longest_streak'] ?? 0,
      quranProgress: json['quran_progress'] ?? 0,
      dailyChallengesCompleted: json['daily_challenges_completed'] ?? 0,
      totalDailyChallenges: json['total_daily_challenges'] ?? 0,
      duasRecited: json['duas_recited'] ?? 0,
      azkarDone: json['azkar_done'] ?? 0,
      listeningMinutes: json['listening_minutes'] ?? 0,
      ahadithRead: json['ahadith_read'] ?? 0,
      surahsCompletedIds: List<int>.from(json['surahs_completed_ids'] ?? []),
      challengesCompletedIds: List<int>.from(
        json['challenges_completed_ids'] ?? [],
      ),
    );
  }

  factory MonthlyStats.empty() {
    return MonthlyStats(
      totalAyahsRead: 0,
      totalReadingMinutes: 0,
      surahsCompleted: 0,
      currentStreak: 0,
      longestStreak: 0,
      quranProgress: 0,
      dailyChallengesCompleted: 0,
      totalDailyChallenges: 30, // Default target
      duasRecited: 0,
      azkarDone: 0,
      listeningMinutes: 0,
      ahadithRead: 0,
      surahsCompletedIds: const [],
      challengesCompletedIds: const [],
    );
  }

  String get formattedReadingTime {
    final minutes = totalReadingMinutes;
    if (minutes == 0) {
      return '0m';
    }
    if (minutes < 60) {
      return '${minutes}m';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${remainingMinutes}m';
  }

  String get formattedTotalTime {
    final total = totalReadingMinutes + listeningMinutes;
    if (total < 60) {
      // Less than 1 hour: show minutes
      return '${total}m';
    }
    final hours = total ~/ 60;
    final remainingMinutes = total % 60;
    if (remainingMinutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${remainingMinutes}m';
  }

  /// Get value based on selected metric (for charts)
  int getValueForMetric(ChartMetric metric) {
    switch (metric) {
      case ChartMetric.ayahsRead:
        return totalAyahsRead;
      case ChartMetric.surahsCompleted:
        return surahsCompleted;
      case ChartMetric.listeningMinutes:
        return listeningMinutes;
      case ChartMetric.readingMinutes:
        return totalReadingMinutes;
    }
  }
}

class DailyStatPoint {
  final DateTime date;
  final String label;
  final int ayahsRead;
  final int surahsCompleted;
  final int listeningMinutes;
  final int readingMinutes;

  DailyStatPoint({
    required this.date,
    required this.label,
    required this.ayahsRead,
    required this.surahsCompleted,
    required this.listeningMinutes,
    required this.readingMinutes,
  });

  factory DailyStatPoint.fromJson(Map<String, dynamic> json) {
    return DailyStatPoint(
      date: DateTime.parse(json['date'] ?? json['day']),
      label: json['label'] ?? '',
      ayahsRead: json['ayahs_read'] ?? json['total_ayahs_read'] ?? 0,
      surahsCompleted:
          (json['surahs_read_ids'] as List?)?.length ??
          json['surahs_completed'] ??
          0,
      listeningMinutes: (json['listening_minutes'] ?? 0).toInt(),
      readingMinutes: (json['reading_time'] ?? json['reading_minutes'] ?? 0)
          .toInt(),
    );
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
