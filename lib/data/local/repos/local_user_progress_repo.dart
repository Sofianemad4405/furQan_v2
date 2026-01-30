import 'dart:developer';
import 'package:drift/drift.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/services/achievement_engine.dart';
import 'package:furqan/core/services/streak_service.dart';
import '../databases/app_data_base.dart';
import '../databases/daos/user_progress_dao.dart';
import '../databases/daos/user_daily_progress_dao.dart';
import '../databases/daos/user_daily_challenges_dao.dart';

class LocalUserProgressRepository implements UserProgressRepository {
  final UserProgressDao _userProgressDao;
  final UserDailyProgressDao _dailyProgressDao;
  final UserDailyChallengesDao _challengesDao;
  final AchievementEngine _achievementEngine;
  final StreakService _streakService;
  final String _userId;

  LocalUserProgressRepository(
    this._userProgressDao,
    this._dailyProgressDao,
    this._challengesDao,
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
          await _handleReadAyahs(payload as ReadAyahsPayload);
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

    // 1. Update Cumulative Progress - Track ayahs only
    // NOTE: surahsReadIds is NOT updated here. It's only updated in _handleFinishSurah
    // when the user actually completes the surah (reaches the last ayah).
    // This prevents showing surahs as "completed" after reading just one ayah.
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final currentAyahs = Map<String, List<int>>.from(progress.ayahsRead);
    final surahAyahs = currentAyahs[surahId] ?? [];
    if (!surahAyahs.contains(p.ayahId)) {
      surahAyahs.add(p.ayahId);
      currentAyahs[surahId] = surahAyahs;
    }

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        ayahsRead: Value(currentAyahs),
        totalAyahsRead: Value(progress.totalAyahsRead + 1),
        // surahsReadIds intentionally NOT updated here
        updatedAt: Value(DateTime.now()),
      ),
    );

    // 2. Update Daily Progress - Track ayahs only
    // NOTE: surahsReadIds is NOT updated here either.
    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    final currentDailyAyahs = Map<String, List<int>>.from(daily.ayahsRead);
    final dailySurahAyahs = currentDailyAyahs[surahId] ?? [];
    if (!dailySurahAyahs.contains(p.ayahId)) {
      dailySurahAyahs.add(p.ayahId);
      currentDailyAyahs[surahId] = dailySurahAyahs;
    }

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        ayahsRead: Value(currentDailyAyahs),
        // surahsReadIds intentionally NOT updated here
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Challenges are now independent - no automatic updates from activities
  }

  Future<void> _handleReadAyahs(ReadAyahsPayload p) async {
    if (p.ayahs.isEmpty) return;

    // 1. Update Cumulative Progress - Track ayahs only
    // NOTE: surahsReadIds is NOT updated here. It's only updated in _handleFinishSurah.
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final currentAyahs = Map<String, List<int>>.from(progress.ayahsRead);
    int newAyahsCount = 0;

    for (final ayah in p.ayahs) {
      final surahId = ayah.surahId.toString();
      final surahAyahs = currentAyahs[surahId] ?? [];

      if (!surahAyahs.contains(ayah.ayahId)) {
        surahAyahs.add(ayah.ayahId);
        currentAyahs[surahId] = surahAyahs;
        newAyahsCount++;
      }
      // surahsReadIds intentionally NOT updated here
    }

    if (newAyahsCount > 0) {
      await _userProgressDao.updateProgress(
        _userId,
        UserProgressTableCompanion(
          ayahsRead: Value(currentAyahs),
          totalAyahsRead: Value(progress.totalAyahsRead + newAyahsCount),
          // surahsReadIds intentionally NOT updated here
          updatedAt: Value(DateTime.now()),
        ),
      );
    }

    // 2. Update Daily Progress - Track ayahs only
    // NOTE: surahsReadIds is NOT updated here either.
    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    final currentDailyAyahs = Map<String, List<int>>.from(daily.ayahsRead);
    bool dailyChanged = false;

    for (final ayah in p.ayahs) {
      final surahId = ayah.surahId.toString();
      final dailySurahAyahs = currentDailyAyahs[surahId] ?? [];

      if (!dailySurahAyahs.contains(ayah.ayahId)) {
        dailySurahAyahs.add(ayah.ayahId);
        currentDailyAyahs[surahId] = dailySurahAyahs;
        dailyChanged = true;
      }
      // surahsReadIds intentionally NOT updated here
    }

    if (dailyChanged) {
      await _dailyProgressDao.updateTodayProgress(
        _userId,
        UserDailyProgressTableCompanion(
          ayahsRead: Value(currentDailyAyahs),
          // surahsReadIds intentionally NOT updated here
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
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
        duasAndAzkar: Value(progress.duasAndAzkar + p.count),
        totalDhikr: Value(progress.totalDhikr + p.count),
        totalDuas: Value(progress.totalDuas + p.count),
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

    // Update the count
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

  /// Mark a specific hadith as read by its ID
  /// This stores the hadith ID in the readHadithsMap with a timestamp
  Future<void> markHadithAsRead(String hadithId) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);

    // Get existing map and add the new hadith
    final readHadiths = Map<String, dynamic>.from(progress.readHadithsMap);

    // Only mark if not already read
    if (!readHadiths.containsKey(hadithId)) {
      readHadiths[hadithId] = DateTime.now().toIso8601String();

      await _userProgressDao.updateProgress(
        _userId,
        UserProgressTableCompanion(
          readHadithsMap: Value(readHadiths),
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

      log('✅ Hadith marked as read: $hadithId');
    }
  }

  /// Check if a specific hadith has been read
  Future<bool> isHadithRead(String hadithId) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    return progress.readHadithsMap.containsKey(hadithId);
  }

  /// Get all read hadith IDs
  Future<Set<String>> getReadHadithIds() async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    return progress.readHadithsMap.keys.toSet();
  }

  Future<void> _rewardUser(int challengeId, int reward) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        challengesCompleted: Value(progress.challengesCompleted + 1),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    final completedChallenges = List<int>.from(daily.completedChallengesIds);
    if (!completedChallenges.contains(challengeId)) {
      completedChallenges.add(challengeId);
    }

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        dailyChallengesCompleted: Value(daily.dailyChallengesCompleted + 1),
        completedChallengesIds: Value(completedChallenges),
      ),
    );
  }

  UserProgress _mapEntryToUserProgress(UserProgressEntry entry) {
    return UserProgress(
      userId: entry.userId,
      ayahsRead: entry.ayahsRead,
      surahsReadIds: entry.surahsReadIds,
      surahsListenedIds: entry.surahsListenedIds,
      duasAndAzkar: entry.duasAndAzkar,
      ahadithRead: entry.ahadithRead,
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
