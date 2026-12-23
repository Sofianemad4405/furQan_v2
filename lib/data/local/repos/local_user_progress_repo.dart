import 'dart:developer';
import 'package:drift/drift.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/user_progress/domain/user_progress_repo.dart';
import 'package:furqan/core/services/achievement_engine.dart';
import 'package:furqan/core/services/streak_service.dart';
import '../databases/app_data_base.dart';
import '../databases/daos/user_progress_dao.dart';
import '../databases/daos/user_daily_progress_dao.dart';
import '../databases/daos/user_daily_challenges_dao.dart';

class LocalUserProgressRepository implements UserProgressRepository {
  final UserProgressDao _userProgressDao;
  final UserDailyProgressDao _dailyProgressDao;
  // final UserDailyChallengesDao _challengesDao; // Unused
  final AchievementEngine _achievementEngine;
  final StreakService _streakService;
  final String _userId;

  LocalUserProgressRepository(
    this._userProgressDao,
    this._dailyProgressDao,
    UserDailyChallengesDao challengesDao, // Unused but kept for compatibility
    this._achievementEngine,
    this._userId,
  ) : _streakService = const StreakService();

  @override
  Future<UserProgress> getUserProgress() async {
    try {
      final entry = await _userProgressDao.getOrCreateProgress(_userId);
      return _mapEntryToUserProgress(entry);
    } catch (e) {
      log('🔴 Error getting local user progress: $e');
      return UserProgress.empty(_userId);
    }
  }

  @override
  Future<void> applyUserActivity({
    required String activityType,
    required ActivityPayload payload,
  }) async {
    log(
      '🟡 Applying local activity: $activityType with payload: ${payload.toJson()}',
    );
    try {
      // Track if this is a meaningful activity for streak
      bool isMeaningfulActivity = false;

      switch (activityType) {
        case 'read_ayah':
          await _handleReadAyah(payload as ReadAyahPayload);
          isMeaningfulActivity = true;
          break;
        case 'read_ayahs':
          // Batch read ayahs - handle all at once for correct increment
          final ayahsPayload = payload as ReadAyahsPayload;
          await _handleReadAyahsBatch(ayahsPayload.ayahs);
          isMeaningfulActivity = true;
          break;
        case 'finish_surah':
          await _handleFinishSurah(payload as FinishSurahPayload);
          isMeaningfulActivity = true;
          break;
        case 'zikr':
        case 'dhikr':
        case 'dua':
          await _handleDuasAndAzkar(payload as CountPayload);
          isMeaningfulActivity = true;
          break;
        case 'reading_time':
          await _handleReadingTime(payload as ReadingTimePayload);
          isMeaningfulActivity = true;
          break;
        case 'listening_time':
          await _handleListeningTime(payload as ListeningTimePayload);
          isMeaningfulActivity = true;
          break;
        case 'hadith_read':
          await _handleHadithRead(payload as CountPayload);
          isMeaningfulActivity = true;
          break;
        case 'read_quran':
        case 'prayer':
        case 'fasting':
        case 'charity':
        case 'learning':
        case 'memorization':
        case 'social':
        case 'behavior':
          // These are manual activities - challenges are now independent
          // and updated only from the daily challenges page
          isMeaningfulActivity = true;
          break;
        default:
          log('⚠️ Unknown activity type: $activityType');
      }

      // Update streak if this was a meaningful activity
      if (isMeaningfulActivity) {
        await _updateStreakOnActivity();
      }

      // Auto-check achievements whenever progress changes
      await _achievementEngine.autoCheckAchievements();
    } catch (e) {
      log('🔴 Error applying local activity: $e');
      rethrow;
    }
  }

  String _hadithReadKey(String bookName, int hadithId) {
    final normalizedBook = bookName.trim().toLowerCase();
    return '$normalizedBook:$hadithId';
  }

  @override
  Future<bool> markHadithAsRead({
    required String bookName,
    required int hadithId,
  }) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final key = _hadithReadKey(bookName, hadithId);

    final readMap = Map<String, dynamic>.from(progress.readHadithsMap);
    if (readMap.containsKey(key)) {
      return false;
    }

    readMap[key] = DateTime.now().millisecondsSinceEpoch;

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        readHadithsMap: Value(readMap),
        ahadithRead: Value(progress.ahadithRead + 1),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        ahadithRead: Value(daily.ahadithRead + 1),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Keep behavioral parity with other meaningful activities.
    await _updateStreakOnActivity();
    await _achievementEngine.autoCheckAchievements();

    return true;
  }

  @override
  Future<bool> isHadithRead({
    required String bookName,
    required int hadithId,
  }) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final key = _hadithReadKey(bookName, hadithId);
    return progress.readHadithsMap.containsKey(key);
  }

  /// Updates the streak when a meaningful activity occurs.
  Future<void> _updateStreakOnActivity() async {
    try {
      final progress = await _userProgressDao.getOrCreateProgress(_userId);

      // Convert lastActivityDate from Unix timestamp to DateTime
      final lastActiveDate = progress.lastActivityDate != null
          ? DateTime.fromMillisecondsSinceEpoch(
              progress.lastActivityDate! * 1000,
            )
          : null;

      final result = _streakService.calculateStreakOnActivity(
        currentStreak: progress.currentStreak,
        bestStreak: progress.bestStreak,
        lastActiveDate: lastActiveDate,
      );

      if (result.wasUpdated) {
        log(
          '🔥 [Streak] Updating streak: ${progress.currentStreak} → ${result.currentStreak}',
        );

        // Update longestStreak if new best
        final newLongestStreak = result.bestStreak > progress.longestStreak
            ? result.bestStreak
            : progress.longestStreak;

        // Convert DateTime to Unix timestamp (seconds)
        final lastActivityTimestamp = result.lastActiveDate != null
            ? result.lastActiveDate!.millisecondsSinceEpoch ~/ 1000
            : null;

        await _userProgressDao.updateProgress(
          _userId,
          UserProgressTableCompanion(
            currentStreak: Value(result.currentStreak),
            bestStreak: Value(result.bestStreak),
            longestStreak: Value(newLongestStreak),
            lastActivityDate: Value(lastActivityTimestamp),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    } catch (e) {
      log('🔴 Error updating streak: $e');
      // Don't rethrow - streak failure shouldn't break activity tracking
    }
  }

  Future<void> _handleReadAyah(ReadAyahPayload p) async {
    final surahId = p.surahId.toString();

    // 1. Update Cumulative Progress
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final currentAyahs = Map<String, List<int>>.from(progress.ayahsRead);
    final surahAyahs = currentAyahs[surahId] ?? [];
    if (!surahAyahs.contains(p.ayahId)) {
      surahAyahs.add(p.ayahId);
      currentAyahs[surahId] = surahAyahs;
    }

    // DO NOT add surah to surahsReadIds here - that should ONLY happen
    // when user completes the entire surah via finishSurah()

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        ayahsRead: Value(currentAyahs),
        totalAyahsRead: Value(progress.totalAyahsRead + 1),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // 2. Update Daily Progress
    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    final currentDailyAyahs = Map<String, List<int>>.from(daily.ayahsRead);
    final dailySurahAyahs = currentDailyAyahs[surahId] ?? [];
    if (!dailySurahAyahs.contains(p.ayahId)) {
      dailySurahAyahs.add(p.ayahId);
      currentDailyAyahs[surahId] = dailySurahAyahs;
    }

    // DO NOT add surah to surahsReadIds here - that should ONLY happen
    // when user completes the entire surah via finishSurah()

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        ayahsRead: Value(currentDailyAyahs),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Challenges are now independent - no automatic updates from activities
  }

  /// Batch handler for multiple ayahs - single DB read+write for correct increment
  Future<void> _handleReadAyahsBatch(List<ReadAyahPayload> ayahs) async {
    if (ayahs.isEmpty) return;

    // 1. Update Cumulative Progress (single read + single write)
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final currentAyahs = progress.ayahsRead.map(
      (k, v) => MapEntry(k, List<int>.from(v)),
    );
    int newAyahsCount = 0;

    for (final p in ayahs) {
      final surahId = p.surahId.toString();
      final surahAyahs = currentAyahs[surahId] ?? <int>[];
      if (!surahAyahs.contains(p.ayahId)) {
        surahAyahs.add(p.ayahId);
        currentAyahs[surahId] = surahAyahs;
      }
      newAyahsCount++;
    }

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        ayahsRead: Value(currentAyahs),
        totalAyahsRead: Value(progress.totalAyahsRead + newAyahsCount),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // 2. Update Daily Progress (single read + single write)
    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    final currentDailyAyahs = daily.ayahsRead.map(
      (k, v) => MapEntry(k, List<int>.from(v)),
    );

    for (final p in ayahs) {
      final surahId = p.surahId.toString();
      final dailySurahAyahs = currentDailyAyahs[surahId] ?? <int>[];
      if (!dailySurahAyahs.contains(p.ayahId)) {
        dailySurahAyahs.add(p.ayahId);
        currentDailyAyahs[surahId] = dailySurahAyahs;
      }
    }

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        ayahsRead: Value(currentDailyAyahs),
        updatedAt: Value(DateTime.now()),
      ),
    );

    log(
      '📊 Batch tracked ${ayahs.length} ayahs (totalAyahsRead: ${progress.totalAyahsRead + newAyahsCount})',
    );
  }

  Future<void> _handleFinishSurah(FinishSurahPayload p) async {
    // Cumulative
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final isNewSurah = !progress.surahsReadIds.contains(p.surahId);
    final currentSurahs = List<int>.from(progress.surahsReadIds);
    if (isNewSurah) {
      currentSurahs.add(p.surahId);
    }

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        surahsReadIds: Value(currentSurahs),
        totalSurahsRead: Value(progress.totalSurahsRead + 1),
        uniqueSurahsRead: Value(
          isNewSurah
              ? progress.uniqueSurahsRead + 1
              : progress.uniqueSurahsRead,
        ),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Daily
    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    final currentDailySurahs = List<int>.from(daily.surahsReadIds);
    if (!currentDailySurahs.contains(p.surahId)) {
      currentDailySurahs.add(p.surahId);
    }

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        surahsReadIds: Value(currentDailySurahs),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Challenges are now independent - no automatic updates from activities
  }

  Future<void> _handleDuasAndAzkar(CountPayload p) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        // duasAndAzkar is the combined metric for both azkar and duas
        duasAndAzkar: Value(progress.duasAndAzkar + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        duasAndAzkar: Value(daily.duasAndAzkar + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Challenges are now independent - no automatic updates from activities
  }

  Future<void> _handleReadingTime(ReadingTimePayload p) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final oldTime = progress.readingTime;
    final newTime = oldTime + p.minutes;

    // Calculate how many full minutes were completed by this increment
    final minutesDiff = newTime.floor() - oldTime.floor();

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        readingTime: Value(newTime),
        totalReadingMinutes: Value(
          progress.totalReadingMinutes + (minutesDiff > 0 ? minutesDiff : 0),
        ),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        readingTime: Value(daily.readingTime + p.minutes),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _handleListeningTime(ListeningTimePayload p) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);

    // Update old surahsListenedIds list (for backward compatibility)
    final listenedSurahs = List<int>.from(progress.surahsListenedIds);
    if (!listenedSurahs.contains(p.surahId)) {
      listenedSurahs.add(p.surahId);
    }

    // Update new surahsListened map (reciterName -> [surahIds])
    final listenedMap = Map<String, List<int>>.from(
      (progress.surahsListened as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, List<int>.from(value as List)),
          ) ??
          {},
    );
    if (!listenedMap.containsKey(p.reciterName)) {
      listenedMap[p.reciterName] = [];
    }
    if (!listenedMap[p.reciterName]!.contains(p.surahId)) {
      listenedMap[p.reciterName]!.add(p.surahId);
    }

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        listeningMinutes: Value(progress.listeningMinutes + p.minutes),
        surahsListenedIds: Value(listenedSurahs),
        surahsListened: Value(listenedMap),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);

    // Update old daily surahsListenedIds list (for backward compatibility)
    final listenedDailySurahs = List<int>.from(daily.surahsListenedIds);
    if (!listenedDailySurahs.contains(p.surahId)) {
      listenedDailySurahs.add(p.surahId);
    }

    // Update new daily surahsListened map
    final dailyListenedMap = Map<String, List<int>>.from(
      (daily.surahsListened as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, List<int>.from(value as List)),
          ) ??
          {},
    );
    if (!dailyListenedMap.containsKey(p.reciterName)) {
      dailyListenedMap[p.reciterName] = [];
    }
    if (!dailyListenedMap[p.reciterName]!.contains(p.surahId)) {
      dailyListenedMap[p.reciterName]!.add(p.surahId);
    }

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        listeningMinutes: Value(daily.listeningMinutes + p.minutes),
        surahsListenedIds: Value(listenedDailySurahs),
        surahsListened: Value(dailyListenedMap),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _handleHadithRead(CountPayload p) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        ahadithRead: Value(progress.ahadithRead + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        ahadithRead: Value(daily.ahadithRead + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // Commented out unused method
  // Future<void> _rewardUser(int challengeId, int reward) async {
  //   final progress = await _userProgressDao.getOrCreateProgress(_userId);
  //   await _userProgressDao.updateProgress(
  //     _userId,
  //     UserProgressTableCompanion(
  //       challengesCompleted: Value(progress.challengesCompleted + 1),
  //     ),
  //   );

  //   final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
  //   final completedChallenges = List<int>.from(daily.completedChallengesIds);
  //   if (!completedChallenges.contains(challengeId)) {
  //     completedChallenges.add(challengeId);
  //   }

  //   await _dailyProgressDao.updateTodayProgress(
  //     _userId,
  //     UserDailyProgressTableCompanion(
  //       dailyChallengesCompleted: Value(daily.dailyChallengesCompleted + 1),
  //       completedChallengesIds: Value(completedChallenges),
  //     ),
  //   );
  // }

  UserProgress _mapEntryToUserProgress(UserProgressEntry entry) {
    return UserProgress(
      userId: entry.userId,
      ayahsRead: entry.ayahsRead,
      surahsReadIds: entry.surahsReadIds,
      surahsListenedIds: entry.surahsListenedIds,
      duasAndAzkar: entry.duasAndAzkar,
      ahadithRead: entry.ahadithRead,
      readHadithsMap: entry.readHadithsMap,
      readingTime: entry.readingTime,
      listeningMinutes: entry.listeningMinutes,
      currentStreak: entry.currentStreak,
      bestStreak: entry.bestStreak,
      likedAyahs: entry.likedAyahs,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
      lastActivityDate: entry.lastActivityDate != null
          ? DateTime.fromMillisecondsSinceEpoch(entry.lastActivityDate! * 1000)
          : null,
    );
  }

  @override
  Stream<UserProgress> watchUserProgress() {
    return _userProgressDao.watchProgress(_userId).map((entry) {
      if (entry != null) {
        return _mapEntryToUserProgress(entry);
      }
      return UserProgress.empty(_userId);
    });
  }
}
