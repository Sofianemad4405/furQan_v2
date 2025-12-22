class TodayStats {
  final int hassanat;
  final double readingTimeMinutes;
  final int surahsCompleted;
  final int listeningMinutes;
  final int dailyChallengesCompleted;
  TodayStats({
    required this.hassanat,
    required this.readingTimeMinutes,
    required this.surahsCompleted,
    required this.listeningMinutes,
    required this.dailyChallengesCompleted,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      hassanat: json['hassanat'] ?? 0,
      readingTimeMinutes: (json['reading_minutes'] ?? 0).toDouble(),
      surahsCompleted: json['surahs_read'] ?? 0,
      dailyChallengesCompleted: json['daily_challenges_completed'] ?? 0,
      listeningMinutes: json['listening_minutes'] ?? 0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'hassanat': hassanat,
      'reading_minutes': readingTimeMinutes,
      'surahs_read': surahsCompleted,
      'daily_challenges_completed': dailyChallengesCompleted,
      'listening_minutes': listeningMinutes,
    };
  }
}
