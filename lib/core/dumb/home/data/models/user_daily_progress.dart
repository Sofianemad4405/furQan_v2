/// Represents the user's daily progress.
/// Maps to the `user_daily_progress` table in Supabase.
class UserDailyProgress {
  /// Total hassanat earned today
  final int totalHassanat;

  /// Number of daily challenges completed today
  final int dailyChallengesCompleted;

  /// IDs of completed challenges
  final List<int> completedChallengesIds;

  /// Map of surah_id -> list of ayah_ids read today
  final Map<String, List<int>> ayahsRead;

  /// List of surah IDs fully read today
  final List<int> surahsReadIds;

  /// List of surah IDs listened to today
  final List<int> surahsListenedIds;

  /// Duas and Azkar recited today (merged count)
  final int duasAndAzkar;

  /// Ahadith read today
  final int ahadithRead;

  /// Reading time in minutes today
  final double readingTime;

  /// Listening time in minutes today
  final double listeningMinutes;

  const UserDailyProgress({
    required this.totalHassanat,
    required this.dailyChallengesCompleted,
    required this.completedChallengesIds,
    required this.ayahsRead,
    required this.surahsReadIds,
    required this.surahsListenedIds,
    required this.duasAndAzkar,
    required this.ahadithRead,
    required this.readingTime,
    required this.listeningMinutes,
  });

  factory UserDailyProgress.empty() {
    return const UserDailyProgress(
      totalHassanat: 0,
      dailyChallengesCompleted: 0,
      completedChallengesIds: [],
      ayahsRead: {},
      surahsReadIds: [],
      surahsListenedIds: [],
      duasAndAzkar: 0,
      ahadithRead: 0,
      readingTime: 0,
      listeningMinutes: 0,
    );
  }

  factory UserDailyProgress.fromJson(Map<String, dynamic> json) {
    return UserDailyProgress(
      totalHassanat: (json['total_hassanat'] as num?)?.toInt() ?? 0,
      dailyChallengesCompleted:
          (json['daily_challenges_completed'] as num?)?.toInt() ?? 0,
      completedChallengesIds: _parseIntList(json['completed_challenges_ids']),
      ayahsRead: _parseAyahsRead(json['ayahs_read']),
      surahsReadIds: _parseIntList(json['surahs_read_ids']),
      surahsListenedIds: _parseIntList(json['surahs_listened_ids']),
      duasAndAzkar: (json['duas_and_azkar'] as num?)?.toInt() ?? 0,
      ahadithRead: (json['ahadith_read'] as num?)?.toInt() ?? 0,
      readingTime: (json['reading_time'] as num?)?.toDouble() ?? 0,
      listeningMinutes: (json['listening_minutes'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Helper: Returns total count of unique ayahs read today
  int get totalAyahsRead {
    int count = 0;
    for (final ayahList in ayahsRead.values) {
      count += ayahList.toSet().length;
    }
    return count;
  }

  /// Helper: Returns total count of unique surahs read today
  int get totalSurahsRead => surahsReadIds.toSet().length;

  /// Helper: Returns reading time in minutes (rounded)
  int get readingMinutes => readingTime.round();

  /// For backward compatibility - hassanat getter
  int get hassanat => totalHassanat;

  /// For backward compatibility - zikrCount getter
  int get zikrCount => duasAndAzkar;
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

/// Parse integer arrays from Supabase
List<int> _parseIntList(dynamic value) {
  if (value == null) return [];
  if (value is List) {
    return List<int>.from(value.map((e) => (e as num).toInt()));
  }
  return [];
}
