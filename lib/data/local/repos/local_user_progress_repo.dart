import 'dart:developer';
import 'package:drift/drift.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/services/achievement_engine.dart';
import '../databases/app_data_base.dart';
import '../databases/daos/user_progress_dao.dart';
import '../databases/daos/user_daily_progress_dao.dart';
import '../databases/daos/user_daily_challenges_dao.dart';

class LocalUserProgressRepository implements UserProgressRepository {
  final UserProgressDao _userProgressDao;
  final UserDailyProgressDao _dailyProgressDao;
  final UserDailyChallengesDao _challengesDao;
  final AchievementEngine _achievementEngine;
  final String _userId;

  LocalUserProgressRepository(
    this._userProgressDao,
    this._dailyProgressDao,
    this._challengesDao,
    this._achievementEngine,
    this._userId,
  );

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
      switch (activityType) {
        case 'read_ayah':
          await _handleReadAyah(payload as ReadAyahPayload);
          break;
        case 'finish_surah':
          await _handleFinishSurah(payload as FinishSurahPayload);
          break;
        case 'zikr':
        case 'dhikr':
          await _handleZikr(payload as CountPayload);
          break;
        case 'dua':
          await _handleDua(payload as CountPayload);
          break;
        case 'reading_time':
          await _handleReadingTime(payload as ReadingTimePayload);
          break;
        case 'listening_time':
          await _handleListeningTime(payload as ListeningTimePayload);
          break;
        case 'read_quran':
        case 'prayer':
        case 'fasting':
        case 'charity':
        case 'learning':
        case 'memorization':
        case 'social':
        case 'behavior':
          // These are mainly manual activities from challenges
          final count = (payload as CountPayload).count;
          await _updateChallengeProgressByType(activityType, count);
          break;
        default:
          log('⚠️ Unknown activity type: $activityType');
      }
      // Auto-check achievements whenever progress changes
      await _achievementEngine.autoCheckAchievements();
    } catch (e) {
      log('🔴 Error applying local activity: $e');
      rethrow;
    }
  }

  Future<void> _handleReadAyah(ReadAyahPayload p) async {
    final hassanat = p.lettersCount * 10;
    final surahId = p.surahId.toString();

    // 1. Update Cumulative Progress
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    final currentAyahs = Map<String, List<int>>.from(progress.ayahsRead);
    final surahAyahs = currentAyahs[surahId] ?? [];
    if (!surahAyahs.contains(p.ayahId)) {
      surahAyahs.add(p.ayahId);
      currentAyahs[surahId] = surahAyahs;
    }

    // Add surah to read list if not already there (partial interaction)
    final currentSurahs = List<int>.from(progress.surahsReadIds);
    if (!currentSurahs.contains(p.surahId)) {
      currentSurahs.add(p.surahId);
    }

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        totalHassanat: Value(progress.totalHassanat + hassanat),
        ayahsRead: Value(currentAyahs),
        totalAyahsRead: Value(progress.totalAyahsRead + 1),
        surahsReadIds: Value(currentSurahs),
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

    final currentDailySurahs = List<int>.from(daily.surahsReadIds);
    if (!currentDailySurahs.contains(p.surahId)) {
      currentDailySurahs.add(p.surahId);
    }

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        totalHassanat: Value(daily.totalHassanat + hassanat),
        ayahsRead: Value(currentDailyAyahs),
        surahsReadIds: Value(currentDailySurahs),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // 3. Update Challenges (if any relate to reading ayahs/pages)
    // We could check for 'read_quran' type challenges here.
    // For now, let's keep it simple: any Ayah read increments 'read_quran' progress by 1
    // if the challenge seems to be about Ayah counts.
    await _updateChallengeProgressByType('read_quran', 1);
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

    // Update 'read_quran' challenges
    await _updateChallengeProgressByType('read_quran', 1);
  }

  Future<void> _handleZikr(CountPayload p) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        azkarRecited: Value(progress.azkarRecited + p.count),
        totalDhikr: Value(progress.totalDhikr + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        azkarRecited: Value(daily.azkarRecited + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Update 'dhikr' challenges
    await _updateChallengeProgressByType('dhikr', p.count);
  }

  Future<void> _handleDua(CountPayload p) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        duasRecited: Value(progress.duasRecited + p.count),
        totalDuas: Value(progress.totalDuas + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        duasRecited: Value(daily.duasRecited + p.count),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Update 'dua' challenges
    await _updateChallengeProgressByType('dua', p.count);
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
    final listenedSurahs = List<int>.from(progress.surahsListenedIds);
    if (!listenedSurahs.contains(p.surahId)) {
      listenedSurahs.add(p.surahId);
    }

    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        listeningMinutes: Value(progress.listeningMinutes + p.minutes),
        surahsListenedIds: Value(listenedSurahs),
        updatedAt: Value(DateTime.now()),
      ),
    );

    final daily = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
    final listenedDailySurahs = List<int>.from(daily.surahsListenedIds);
    if (!listenedDailySurahs.contains(p.surahId)) {
      listenedDailySurahs.add(p.surahId);
    }

    await _dailyProgressDao.updateTodayProgress(
      _userId,
      UserDailyProgressTableCompanion(
        listeningMinutes: Value(daily.listeningMinutes + p.minutes),
        surahsListenedIds: Value(listenedDailySurahs),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _updateChallengeProgressByType(
    String type,
    int increment,
  ) async {
    try {
      final challenges = await _challengesDao.getTodayChallenges(_userId);
      for (final challenge in challenges) {
        if (challenge.type == type && challenge.progress < challenge.target) {
          final newProgress = (challenge.progress + increment).clamp(
            0,
            challenge.target,
          );
          await _challengesDao.updateChallengeProgress(
            _userId,
            challenge.challengeId,
            newProgress,
          );

          // If just completed, maybe add reward to hassanat
          if (newProgress == challenge.target &&
              challenge.progress < challenge.target) {
            await _rewardUser(challenge.challengeId, challenge.reward);
          }
        }
      }
    } catch (e) {
      log('🔴 Error updating challenge progress from activity: $e');
    }
  }

  Future<void> _rewardUser(int challengeId, int reward) async {
    final progress = await _userProgressDao.getOrCreateProgress(_userId);
    await _userProgressDao.updateProgress(
      _userId,
      UserProgressTableCompanion(
        totalHassanat: Value(progress.totalHassanat + reward),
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
        totalHassanat: Value(daily.totalHassanat + reward),
        dailyChallengesCompleted: Value(daily.dailyChallengesCompleted + 1),
        completedChallengesIds: Value(completedChallenges),
      ),
    );
  }

  UserProgress _mapEntryToUserProgress(UserProgressEntry entry) {
    return UserProgress(
      userId: entry.userId,
      totalHassanat: entry.totalHassanat,
      ayahsRead: entry.ayahsRead,
      surahsReadIds: entry.surahsReadIds,
      surahsListenedIds: entry.surahsListenedIds,
      azkarRecited: entry.azkarRecited,
      duasRecited: entry.duasRecited,
      readingTime: entry.readingTime,
      listeningMinutes: entry.listeningMinutes,
      currentStreak: entry.currentStreak,
      bestStreak: entry.bestStreak,
      likedAyahs: entry.likedAyahs,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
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
