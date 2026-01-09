class MonthlyStats {
  final int totalHassanat;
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
  final List<int> surahsCompletedIds;
  final List<int> challengesCompletedIds;

  MonthlyStats({
    required this.totalHassanat,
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
    this.surahsCompletedIds = const [],
    this.challengesCompletedIds = const [],
  });

  factory MonthlyStats.fromJson(Map<String, dynamic> json) {
    return MonthlyStats(
      totalHassanat: json['total_hassanat'] ?? 0,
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
      surahsCompletedIds: List<int>.from(json['surahs_completed_ids'] ?? []),
      challengesCompletedIds: List<int>.from(
        json['challenges_completed_ids'] ?? [],
      ),
    );
  }

  factory MonthlyStats.empty() {
    return MonthlyStats(
      totalHassanat: 0,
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
      surahsCompletedIds: const [],
      challengesCompletedIds: const [],
    );
  }

  String get formattedReadingTime {
    final hours = totalReadingMinutes / 60;
    return '${hours.toStringAsFixed(1)}h';
  }

  String get formattedTotalTime {
    final total = totalReadingMinutes + listeningMinutes;
    final hours = total / 60;
    return '${hours.toStringAsFixed(1)}h';
  }
}

class DailyStatPoint {
  final DateTime date;
  final double value; // normalized 0 → 1
  final String label;
  final int hassanat;

  DailyStatPoint({
    required this.date,
    required this.value,
    required this.label,
    required this.hassanat,
  });

  factory DailyStatPoint.fromJson(Map<String, dynamic> json) {
    // Support both 'hassanat' and 'total_hassanat'
    final hassanatValue = json['total_hassanat'] ?? json['hassanat'] ?? 0;
    return DailyStatPoint(
      date: DateTime.parse(json['date'] ?? json['day']),
      value: hassanatValue.toDouble(),
      label: json['label'] ?? '',
      hassanat: hassanatValue,
    );
  }
}
