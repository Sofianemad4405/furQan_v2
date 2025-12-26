class UserDailyProgress {
  final int hassanat;
  final int ayahsRead;
  final int surahsRead;
  final int readingMinutes;
  final int listeningMinutes;
  final int duasRecited;
  final int zikrCount;

  const UserDailyProgress({
    required this.hassanat,
    required this.ayahsRead,
    required this.surahsRead,
    required this.readingMinutes,
    required this.listeningMinutes,
    required this.duasRecited,
    required this.zikrCount,
  });

  factory UserDailyProgress.empty() {
    return const UserDailyProgress(
      hassanat: 0,
      ayahsRead: 0,
      surahsRead: 0,
      readingMinutes: 0,
      listeningMinutes: 0,
      duasRecited: 0,
      zikrCount: 0,
    );
  }

  factory UserDailyProgress.fromJson(Map<String, dynamic> json) {
    return UserDailyProgress(
      hassanat: json['hassanat'] ?? 0,
      ayahsRead: json['ayahs_read'] ?? 0,
      surahsRead: json['surahs_read'] ?? 0,
      readingMinutes: json['reading_minutes'] ?? 0,
      listeningMinutes: json['listening_minutes'] ?? 0,
      duasRecited: json['duas_recited'] ?? 0,
      zikrCount: json['zikr_count'] ?? 0,
    );
  }
}
