/// Represents the user's cumulative progress across all time.
/// Maps to the `user_progress` table in Supabase.
class UserProgress {
  final String userId;

  /// Total hassanat earned across all time
  final int totalHassanat;

  /// Map of surah_id -> list of ayah_ids that have been read
  /// Example: {"1": [1, 2, 3], "2": [1, 2]}
  final Map<String, List<int>> ayahsRead;

  /// List of surah IDs that have been fully read
  final List<int> surahsReadIds;

  /// List of surah IDs that have been listened to
  final List<int> surahsListenedIds;

  /// Total duas and azkar recited (merged count)
  final int duasAndAzkar;

  /// Total ahadith read
  final int ahadithRead;

  /// Total reading time in minutes
  final double readingTime;

  /// Total listening time in minutes
  final double listeningMinutes;

  /// Current consecutive day streak
  final int currentStreak;

  /// Best streak ever achieved
  final int bestStreak;

  /// Map of liked ayahs (surah_id -> [ayah_ids])
  final Map<String, dynamic> likedAyahs;

  /// Last date user had a meaningful activity (for streak tracking)
  final DateTime? lastActivityDate;

  final DateTime createdAt;
  final DateTime updatedAt;

  UserProgress({
    required this.userId,
    required this.totalHassanat,
    required this.ayahsRead,
    required this.surahsReadIds,
    required this.surahsListenedIds,
    required this.duasAndAzkar,
    required this.ahadithRead,
    required this.readingTime,
    required this.listeningMinutes,
    required this.currentStreak,
    required this.bestStreak,
    required this.likedAyahs,
    required this.createdAt,
    required this.updatedAt,
    this.lastActivityDate,
  });

  factory UserProgress.empty(String userId) => UserProgress(
    userId: userId,
    totalHassanat: 0,
    ayahsRead: {},
    surahsReadIds: [],
    surahsListenedIds: [],
    duasAndAzkar: 0,
    ahadithRead: 0,
    readingTime: 0,
    listeningMinutes: 0,
    currentStreak: 0,
    bestStreak: 0,
    likedAyahs: {},
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    lastActivityDate: null,
  );

  factory UserProgress.mock() => UserProgress.empty('mock-user-id');

  factory UserProgress.fromJson(Map<String, dynamic> json) => UserProgress(
    userId: json['user_id'] as String,
    totalHassanat: (json['total_hassanat'] as num?)?.toInt() ?? 0,
    ayahsRead: _parseAyahsRead(json['ayahs_read']),
    surahsReadIds: _parseIntList(json['surahs_read_ids']),
    surahsListenedIds: _parseIntList(json['surahs_listened_ids']),
    duasAndAzkar: (json['duas_and_azkar'] as num?)?.toInt() ?? 0,
    ahadithRead: (json['ahadith_read'] as num?)?.toInt() ?? 0,
    readingTime: (json['reading_time'] as num?)?.toDouble() ?? 0,
    listeningMinutes: (json['listening_minutes'] as num?)?.toDouble() ?? 0,
    currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
    bestStreak: (json['best_streak'] as num?)?.toInt() ?? 0,
    likedAyahs: (json['liked_ayahs'] as Map?)?.cast<String, dynamic>() ?? {},
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'total_hassanat': totalHassanat,
    'ayahs_read': ayahsRead,
    'surahs_read_ids': surahsReadIds,
    'surahs_listened_ids': surahsListenedIds,
    'duas_and_azkar': duasAndAzkar,
    'ahadith_read': ahadithRead,
    'reading_time': readingTime,
    'listening_minutes': listeningMinutes,
    'current_streak': currentStreak,
    'best_streak': bestStreak,
    'liked_ayahs': likedAyahs,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  /// Helper: Returns total count of unique ayahs read across all surahs
  int get totalAyahsRead {
    int count = 0;
    for (final ayahList in ayahsRead.values) {
      count += ayahList.toSet().length; // Use Set to count unique ayahs
    }
    return count;
  }

  /// Helper: Returns total count of unique surahs read
  int get totalSurahsRead => surahsReadIds.toSet().length;

  /// Helper: Returns total count of unique surahs listened
  int get totalSurahsListened => surahsListenedIds.toSet().length;

  /// Helper: Returns reading time in minutes (rounded)
  int get readingMinutes => readingTime.round();
}

/// Parse ayahs_read JSONB field which is a map of surah_id -> [ayah_ids]
Map<String, List<int>> _parseAyahsRead(dynamic value) {
  if (value == null) return {};
  if (value is Map) {
    final result = <String, List<int>>{};
    value.forEach((key, val) {
      if (val is List) {
        result[key.toString()] = List<int>.from(
          val.map((e) => (e as num).toInt()),
        );
      }
    });
    return result;
  }
  return {};
}

/// Parse integer arrays from Supabase (which can be null, empty, or actual arrays)
List<int> _parseIntList(dynamic value) {
  if (value == null) return [];
  if (value is List) {
    return List<int>.from(value.map((e) => (e as num).toInt()));
  }
  return [];
}
