class UserProgress {
  final String userId;

  final int totalHassanat;
  final int surahsRead;
  final int readingMinutes;
  final int duasRecited;
  final int zikrCount;
  final int ayahsRead;
  final int listeningMinutes;

  final int currentStreak;
  final int bestStreak;

  final List<int> surahsReadIds;

  final Map<String, dynamic> likedAyahs;

  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserProgress.mock() => UserProgress(
    userId: '1',
    totalHassanat: 0,
    surahsRead: 0,
    readingMinutes: 0,
    duasRecited: 0,
    zikrCount: 0,
    ayahsRead: 0,
    currentStreak: 0,
    bestStreak: 0,
    surahsReadIds: [],
    likedAyahs: {},
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    listeningMinutes: 0,
  );

  UserProgress({
    required this.userId,
    required this.totalHassanat,
    required this.surahsRead,
    required this.readingMinutes,
    required this.duasRecited,
    required this.zikrCount,
    required this.ayahsRead,
    required this.currentStreak,
    required this.bestStreak,
    required this.surahsReadIds,
    required this.likedAyahs,
    required this.createdAt,
    required this.updatedAt,
    required this.listeningMinutes,
  });

  factory UserProgress.fromJson(Map<String, dynamic> json) => UserProgress(
    userId: json['user_id'] as String,
    totalHassanat: json['total_hassanat'] as int,
    surahsRead: json['surahs_read'] as int,
    readingMinutes: json['reading_minutes'] as int,
    duasRecited: json['duas_recited'] as int,
    zikrCount: json['zikr_count'] as int,
    ayahsRead: json['ayahs_read'] as int,
    currentStreak: json['current_streak'] as int,
    bestStreak: json['best_streak'] as int,

    surahsReadIds: json['surahs_read_ids'] == null
        ? []
        : List<int>.from(json['surahs_read_ids']),

    likedAyahs: (json['liked_ayahs'] as Map?)?.cast<String, dynamic>() ?? {},

    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),

    listeningMinutes: json['listening_minutes'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'total_hassanat': totalHassanat,
    'surahs_read': surahsRead,
    'reading_minutes': readingMinutes,
    'duas_recited': duasRecited,
    'zikr_count': zikrCount,
    'ayahs_read': ayahsRead,
    'current_streak': currentStreak,
    'best_streak': bestStreak,
    'surahs_read_ids': surahsReadIds,
    'liked_ayahs': likedAyahs,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'listening_minutes': listeningMinutes,
  };
}
