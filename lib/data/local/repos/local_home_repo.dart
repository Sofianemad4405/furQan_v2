import 'dart:developer';
import 'dart:math' as math;
import 'package:drift/drift.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'package:furqan/features/home/domain/entities/daily_challenge_view.dart';
import 'package:furqan/features/home/data/models/user_daily_progress.dart';
import 'package:furqan/features/home/data/repo/home_repo_abstract.dart';
import '../databases/app_data_base.dart';
import '../databases/daos/user_progress_dao.dart';
import '../databases/daos/user_daily_progress_dao.dart';
import '../databases/daos/user_daily_challenges_dao.dart';

class LocalHomeRepository implements HomeRepository {
  final UserProgressDao _userProgressDao;
  final UserDailyProgressDao _dailyProgressDao;
  final UserDailyChallengesDao _challengesDao;
  final String _userId;

  LocalHomeRepository(
    this._userProgressDao,
    this._dailyProgressDao,
    this._challengesDao,
    this._userId,
  );

  @override
  Future<UserDailyProgress> getTodayDailyProgress() async {
    try {
      final entry = await _dailyProgressDao.getOrCreateTodayProgress(_userId);
      return _mapEntryToUserDailyProgress(entry);
    } catch (e) {
      log('🔴 Error getting local daily progress: $e');
      return UserDailyProgress.empty();
    }
  }

  @override
  Future<List<DailyChallengeView>> getTodayDailyChallenges() async {
    try {
      await _ensureTodayChallenges();
      final entries = await _challengesDao.getTodayChallenges(_userId);
      return entries.map(_mapEntryToDailyChallengeView).toList();
    } catch (e) {
      log('🔴 Error getting local daily challenges: $e');
      return [];
    }
  }

  @override
  Future<List<DailyChallengeView>> refreshDailyChallenges() async {
    return getTodayDailyChallenges();
  }

  @override
  Future<void> updateDailyChallengeProgress({
    required int challengeId,
    required int newProgress,
  }) async {
    try {
      await _challengesDao.updateChallengeProgress(
        _userId,
        challengeId,
        newProgress,
      );
    } catch (e) {
      log('🔴 Error updating local challenge progress: $e');
    }
  }

  @override
  Future<void> applyUserActivity({
    required String activityType,
    required Map<String, dynamic> payload,
  }) async {
    log('🟡 LocalHomeRepo.applyUserActivity called for $activityType');
    // Activities are primarily handled in LocalUserProgressRepository now.
  }

  @override
  Future<void> markChallengeCompleted({
    required int challengeId,
    required int reward,
  }) async {
    try {
      // 1. Update user_progress table - increment challengesCompleted
      final progress = await _userProgressDao.getOrCreateProgress(_userId);
      await _userProgressDao.updateProgress(
        _userId,
        UserProgressTableCompanion(
          challengesCompleted: Value(progress.challengesCompleted + 1),
        ),
      );

      // 2. Update user_daily_progress table - increment dailyChallengesCompleted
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

      log('✅ Challenge $challengeId marked as completed. Reward: $reward');
    } catch (e) {
      log('🔴 Error marking challenge as completed: $e');
    }
  }

  Future<void> _ensureTodayChallenges() async {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    final existing = await _challengesDao.getTodayChallenges(_userId);

    // Check if we have old placeholder challenges (IDs 1, 2, or 3)
    // these don't have descriptions and need to be cleared/regenerated.
    final hasOldIds = existing.any((e) => e.challengeId <= 3);

    // Check if challenges are from a previous day (stale challenges)
    final hasStaleData =
        existing.isNotEmpty &&
        existing.any(
          (e) =>
              e.day.year != today.year ||
              e.day.month != today.month ||
              e.day.day != today.day,
        );

    // Check if we have too many challenges (old bug created 6 instead of 3)
    final hasTooMany = existing.length > 3;

    if (hasOldIds || hasStaleData || hasTooMany) {
      log(
        '🧹 Clearing challenges for user $_userId (hasOldIds: $hasOldIds, hasStale: $hasStaleData, hasTooMany: $hasTooMany, count: ${existing.length})',
      );
      await _challengesDao.deleteTodayChallenges(_userId);
    } else if (existing.length == 3) {
      // We already have exactly 3 challenges for today - don't regenerate
      return;
    } else if (existing.isNotEmpty && existing.length < 3) {
      // Clear incomplete set and regenerate
      log('🧹 Clearing incomplete challenge set for user $_userId');
      await _challengesDao.deleteTodayChallenges(_userId);
    }

    // Pick 3 random challenges from templates
    final random = math.Random();
    final templates = List<Map<String, dynamic>>.from(
      kDailyChallengesTemplates,
    );

    // Identify and remove Surah Al-Kahf (ID 4) from the random pool
    final kahfChallenge = templates.firstWhere(
      (t) => t['id'] == 4,
      orElse: () => <String, dynamic>{}, // Return correct type
    );
    templates.removeWhere((t) => t['id'] == 4);

    templates.shuffle(random);

    final List<Map<String, dynamic>> selectedTemplates = [];

    // If today is Friday, add Surah Al-Kahf as the first challenge
    if (today.weekday == DateTime.friday && kahfChallenge.isNotEmpty) {
      selectedTemplates.add(kahfChallenge);
      selectedTemplates.addAll(templates.take(2));
    } else {
      // Otherwise, take top 3 random challenges (excluding Kahf)
      selectedTemplates.addAll(templates.take(3));
    }

    final List<UserDailyChallengesTableCompanion>
    companions = selectedTemplates.map((t) {
      return UserDailyChallengesTableCompanion.insert(
        userId: _userId,
        day: today,
        challengeId: t['id'],
        titleEn: t['title'] ?? t['title_en'] ?? 'Challenge',
        titleAr: t['title_ar'] ?? '',
        descriptionEn: Value(t['description'] ?? t['description_en'] ?? ''),
        descriptionAr: Value(t['description_ar'] ?? ''),
        icon: Value(t['icon'] ?? '📖'),
        type:
            'independent', // Always set to 'independent' for backward compatibility
        target: t['target'] ?? 1,
        reward: Value(t['reward'] ?? 50),
        progress: const Value(0), // Explicitly set progress to 0
      );
    }).toList();

    await _challengesDao.createChallenges(companions);
  }

  UserDailyProgress _mapEntryToUserDailyProgress(UserDailyProgressEntry entry) {
    return UserDailyProgress(
      dailyChallengesCompleted: entry.dailyChallengesCompleted,
      completedChallengesIds: entry.completedChallengesIds,
      ayahsRead: entry.ayahsRead,
      surahsReadIds: entry.surahsReadIds,
      surahsListenedIds: entry.surahsListenedIds,
      surahsListened: Map<String, List<int>>.from(
        (entry.surahsListened as Map<String, dynamic>?)?.map(
              (key, value) => MapEntry(key, List<int>.from(value as List)),
            ) ??
            {},
      ),
      duasAndAzkar: entry.duasAndAzkar,
      ahadithRead: entry.ahadithRead,
      readingTime: entry.readingTime,
      listeningMinutes: entry.listeningMinutes,
    );
  }

  DailyChallengeView _mapEntryToDailyChallengeView(
    UserDailyChallengeEntry entry,
  ) {
    // Find template to fallback if description is empty (e.g. from old data)
    final template = kDailyChallengesTemplates.firstWhere(
      (t) => t['id'] == entry.challengeId,
      orElse: () => {},
    );

    // Prioritize template values if entry values are missing (for old data)
    final title = entry.titleEn.isEmpty
        ? (template['title'] ?? template['title_en'] ?? '')
        : entry.titleEn;
    final titleAr = entry.titleAr.isEmpty
        ? (template['title_ar'] ?? '')
        : entry.titleAr;
    final desc = entry.descriptionEn.isEmpty
        ? (template['description'] ?? template['description_en'] ?? '')
        : entry.descriptionEn;
    final descAr = entry.descriptionAr.isEmpty
        ? (template['description_ar'] ?? '')
        : entry.descriptionAr;

    return DailyChallengeView.fromJson({
      'challenge_id': entry.challengeId,
      'title': title,
      'title_ar': titleAr,
      'description': desc,
      'description_ar': descAr,
      'icon': entry.icon.isEmpty ? (template['icon'] ?? '📖') : entry.icon,
      'type': entry.type,
      'target': entry.target,
      'completed': entry.progress,
      'reward': entry.reward,
    });
  }

  @override
  Stream<UserDailyProgress> watchTodayProgress() {
    return _dailyProgressDao.watchTodayProgress(_userId).map((entry) {
      if (entry != null) {
        return _mapEntryToUserDailyProgress(entry);
      }
      return UserDailyProgress.empty();
    });
  }

  @override
  Stream<List<DailyChallengeView>> watchTodayChallenges() {
    return _challengesDao.watchTodayChallenges(_userId).map((entries) {
      return entries.map(_mapEntryToDailyChallengeView).toList();
    });
  }
}
