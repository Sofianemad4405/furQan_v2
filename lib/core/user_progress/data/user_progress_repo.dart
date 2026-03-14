import 'package:furqan/core/models/main_models/user_progress.dart';

/// Activity payloads for the new RPC function
abstract class ActivityPayload {
  Map<String, dynamic> toJson();
}

class ReadAyahPayload implements ActivityPayload {
  final int surahId;
  final int ayahId;
  final int lettersCount;

  ReadAyahPayload({
    required this.surahId,
    required this.ayahId,
    required this.lettersCount,
  });

  @override
  Map<String, dynamic> toJson() => {
    'surah_id': surahId,
    'ayah_id': ayahId,
    'letters_count': lettersCount,
  };
}

class ReadAyahsPayload implements ActivityPayload {
  final List<ReadAyahPayload> ayahs;

  ReadAyahsPayload({required this.ayahs});

  @override
  Map<String, dynamic> toJson() => {
    'ayahs': ayahs.map((e) => e.toJson()).toList(),
  };
}

class FinishSurahPayload implements ActivityPayload {
  final int surahId;

  FinishSurahPayload({required this.surahId});

  @override
  Map<String, dynamic> toJson() => {'surah_id': surahId};
}

class CountPayload implements ActivityPayload {
  final int count;

  CountPayload({required this.count});

  @override
  Map<String, dynamic> toJson() => {'count': count};
}

class ReadingTimePayload implements ActivityPayload {
  final double minutes;

  ReadingTimePayload({required this.minutes});

  @override
  Map<String, dynamic> toJson() => {'minutes': minutes};
}

class ListeningTimePayload implements ActivityPayload {
  final double minutes;
  final int surahId;
  final String reciterName;

  ListeningTimePayload({
    required this.minutes,
    required this.surahId,
    required this.reciterName,
  });

  @override
  Map<String, dynamic> toJson() => {
    'minutes': minutes,
    'surah_id': surahId,
    'reciter_name': reciterName,
  };
}

abstract class UserProgressRepository {
  Future<UserProgress> getUserProgress();

  /// Apply user activity using the new RPC function
  /// Activity types: 'read_ayah', 'finish_surah', 'zikr', 'dua', 'reading_time', 'listening_time'
  Future<void> applyUserActivity({
    required String activityType,
    required ActivityPayload payload,
  });

  /// Marks a specific hadith as read using key format: `bookName:hadithId`.
  /// Returns true when this is the first time the hadith is marked read.
  Future<bool> markHadithAsRead({
    required String bookName,
    required int hadithId,
  });

  /// Checks whether a specific hadith has already been marked as read.
  Future<bool> isHadithRead({required String bookName, required int hadithId});

  Stream<UserProgress> watchUserProgress();
}

/// Extension methods for convenience - these don't need to be overridden
extension UserProgressRepositoryExtensions on UserProgressRepository {
  /// Convenience method to increment reading time
  Future<void> incrementReadingTime(double minutes) {
    return applyUserActivity(
      activityType: 'reading_time',
      payload: ReadingTimePayload(minutes: minutes),
    );
  }

  /// Convenience method to increment total ayahs read
  Future<void> incrementTotalAyahsRead(int count) {
    // Use a batch approach - report reading activity
    return applyUserActivity(
      activityType: 'read_quran',
      payload: CountPayload(count: count),
    );
  }

  /// Convenience method to report an ayah was read
  Future<void> reportAyahRead({
    required int surahId,
    required int ayahId,
    int lettersCount = 0,
  }) {
    return applyUserActivity(
      activityType: 'read_ayah',
      payload: ReadAyahPayload(
        surahId: surahId,
        ayahId: ayahId,
        lettersCount: lettersCount,
      ),
    );
  }

  /// Convenience method to report multiple ayahs were read (batch)
  Future<void> reportAyahsRead(List<ReadAyahPayload> ayahs) {
    return applyUserActivity(
      activityType: 'read_ayahs',
      payload: ReadAyahsPayload(ayahs: ayahs),
    );
  }
}
