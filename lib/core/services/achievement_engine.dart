import 'dart:convert';
import 'dart:developer';
import 'package:drift/drift.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';

/// Simplified Achievement Engine - Single User, Auto-tracking
/// Monitors user_progress table and automatically unlocks achievements
class AchievementEngine {
  final AppDatabase _db;

  AchievementEngine(this._db);

  // ================================================
  // AUTO-CHECK: Check all achievements against current progress
  // Called whenever user_progress changes
  // ================================================
  Future<List<AchievementEntry>> autoCheckAchievements() async {
    try {
      // 1. Get current month
      final currentMonth = await _getCurrentMonth();

      // 2. Get active (unlockable) achievements for current month
      final activeAchievements = await _getActiveAchievements(currentMonth);

      // 3. Get current user progress
      final progress = await _getUserProgress();
      if (progress == null) return [];

      // 4. Check which achievements are now unlocked
      final newlyUnlocked = <AchievementEntry>[];

      for (final achievement in activeAchievements) {
        final isUnlocked = await _checkUnlockCondition(achievement, progress);

        if (isUnlocked) {
          final unlocked = await _unlockAchievement(achievement);
          if (unlocked != null) {
            newlyUnlocked.add(unlocked);
          }
        }
      }

      // 5. Check if month is complete
      if (newlyUnlocked.isNotEmpty) {
        await _checkMonthCompletion(currentMonth);
      }

      return newlyUnlocked;
    } catch (e) {
      log('❌ Error checking achievements: $e');
      return [];
    }
  }

  // ================================================
  // Get current user progress (single user)
  // ================================================
  Future<UserProgressEntry?> _getUserProgress() async {
    return await (_db.select(
      _db.userProgressTable,
    )..limit(1)).getSingleOrNull();
  }

  // ================================================
  // Get current month
  // ================================================
  Future<int> _getCurrentMonth() async {
    final state = await (_db.select(
      _db.achievementStateTable,
    )..limit(1)).getSingleOrNull();

    if (state == null) {
      await _db
          .into(_db.achievementStateTable)
          .insert(AchievementStateTableCompanion.insert());
      return 1;
    }

    return state.currentMonth;
  }

  // ================================================
  // Get active achievements (not yet unlocked)
  // ================================================
  Future<List<AchievementEntry>> _getActiveAchievements(int month) async {
    final monthAchievements =
        await (_db.select(_db.achievementsTable)
              ..where((t) => t.monthNumber.equals(month))
              ..orderBy([(t) => OrderingTerm(expression: t.difficultyRank)]))
            .get();

    final unlocked = await _db.select(_db.unlockedAchievementsTable).get();
    final unlockedIds = unlocked.map((u) => u.achievementId).toSet();

    return monthAchievements.where((a) => !unlockedIds.contains(a.id)).toList();
  }

  // ================================================
  // Check if unlock condition is met
  // ================================================
  Future<bool> _checkUnlockCondition(
    AchievementEntry achievement,
    UserProgressEntry progress,
  ) async {
    try {
      final rules = jsonDecode(achievement.unlockRules) as Map<String, dynamic>;
      final type = rules['type'] as String;

      switch (type) {
        case 'count':
        case 'cumulative':
          return _checkCountCondition(rules, progress);

        case 'streak':
          return _checkStreakCondition(rules, progress);

        case 'time_based':
          return _checkTimeBasedCondition(rules, progress);

        case 'composite':
          return await _checkCompositeCondition(rules, progress);

        default:
          return false;
      }
    } catch (e) {
      log('❌ Error checking ${achievement.id}: $e');
      return false;
    }
  }

  // ================================================
  // Check count/cumulative condition
  // ================================================
  bool _checkCountCondition(
    Map<String, dynamic> rules,
    UserProgressEntry progress,
  ) {
    final metric = rules['metric'] as String;
    final comparison = rules['comparison'] as String;
    final targetValue = rules['value'] as int;

    int currentValue;
    switch (metric) {
      case 'totalSurahsRead':
        currentValue = progress.totalSurahsRead;
        break;
      case 'uniqueSurahsRead':
        currentValue = progress.uniqueSurahsRead;
        break;
      case 'totalDhikr':
        currentValue = progress.totalDhikr != 0
            ? progress.totalDhikr
            : progress.duasAndAzkar;
        break;
      case 'totalDuas':
        currentValue = progress.totalDuas != 0
            ? progress.totalDuas
            : progress.duasAndAzkar;
        break;
      case 'challengesCompleted':
        currentValue = progress.challengesCompleted;
        break;
      case 'totalReadingMinutes':
        currentValue = progress.totalReadingMinutes != 0
            ? progress.totalReadingMinutes
            : progress.readingTime.toInt();
        break;
      case 'totalAyahsRead':
        currentValue = progress.totalAyahsRead;
        break;
      default:
        currentValue = 0;
    }

    return _compareValues(currentValue, targetValue, comparison);
  }

  // ================================================
  // Check streak condition
  // ================================================
  bool _checkStreakCondition(
    Map<String, dynamic> rules,
    UserProgressEntry progress,
  ) {
    final targetValue = rules['value'] as int;
    final comparison = rules['comparison'] as String;

    return _compareValues(progress.currentStreak, targetValue, comparison);
  }

  // ================================================
  // Check time-based condition
  // ================================================
  bool _checkTimeBasedCondition(
    Map<String, dynamic> rules,
    UserProgressEntry progress,
  ) {
    final metric = rules['metric'] as String;
    final targetValue = rules['value'] as int;
    final comparison = rules['comparison'] as String;

    Map<String, dynamic> timeBasedActions = {};
    if (progress.timeBasedActions.isNotEmpty &&
        progress.timeBasedActions != '{}') {
      try {
        timeBasedActions = jsonDecode(progress.timeBasedActions);
      } catch (e) {
        timeBasedActions = {};
      }
    }

    final currentValue = timeBasedActions[metric] ?? 0;
    return _compareValues(currentValue, targetValue, comparison);
  }

  // ================================================
  // Check composite condition (AND/OR)
  // ================================================
  Future<bool> _checkCompositeCondition(
    Map<String, dynamic> rules,
    UserProgressEntry progress,
  ) async {
    final operator = rules['operator'] as String;
    final conditions = rules['conditions'] as List;

    final results = <bool>[];

    for (final condition in conditions) {
      final type = condition['type'] as String;

      bool result;
      switch (type) {
        case 'count':
        case 'cumulative':
          result = _checkCountCondition(condition, progress);
          break;
        case 'streak':
          result = _checkStreakCondition(condition, progress);
          break;
        case 'time_based':
          result = _checkTimeBasedCondition(condition, progress);
          break;
        default:
          result = false;
      }

      results.add(result);
    }

    return operator == 'AND' ? results.every((r) => r) : results.any((r) => r);
  }

  // ================================================
  // Compare values
  // ================================================
  bool _compareValues(int current, int target, String comparison) {
    switch (comparison) {
      case '>=':
        return current >= target;
      case '>':
        return current > target;
      case '==':
        return current == target;
      case '<=':
        return current <= target;
      case '<':
        return current < target;
      default:
        return false;
    }
  }

  // ================================================
  // Unlock achievement (INSERT-ONLY)
  // ================================================
  Future<AchievementEntry?> _unlockAchievement(
    AchievementEntry achievement,
  ) async {
    try {
      final now = DateTime.now();

      await _db
          .into(_db.unlockedAchievementsTable)
          .insert(
            UnlockedAchievementsTableCompanion.insert(
              achievementId: achievement.id,
              unlockedAt: now.millisecondsSinceEpoch ~/ 1000,
            ),
          );

      log(
        '🎉 ACHIEVEMENT UNLOCKED: ${achievement.titleEn} (+${achievement.rewardHasanat} hasanat)',
      );

      return achievement;
    } catch (e) {
      if (e.toString().contains('UNIQUE constraint failed')) {
        return null; // Already unlocked
      }
      rethrow;
    }
  }

  // ================================================
  // Check if month is complete
  // ================================================
  Future<void> _checkMonthCompletion(int currentMonth) async {
    final monthAchievements = await (_db.select(
      _db.achievementsTable,
    )..where((t) => t.monthNumber.equals(currentMonth))).get();

    final unlocked = await _db.select(_db.unlockedAchievementsTable).get();
    final unlockedIds = unlocked.map((u) => u.achievementId).toSet();

    final allUnlocked = monthAchievements.every(
      (a) => unlockedIds.contains(a.id),
    );

    if (allUnlocked && currentMonth < 12) {
      final state = await (_db.select(
        _db.achievementStateTable,
      )..limit(1)).getSingle();

      final now = DateTime.now();

      await (_db.update(
        _db.achievementStateTable,
      )..where((t) => t.id.equals(state.id))).write(
        AchievementStateTableCompanion(
          currentMonth: Value(currentMonth + 1),
          monthCompletedAt: Value(now.millisecondsSinceEpoch ~/ 1000),
        ),
      );

      log(
        '🎊 MONTH $currentMonth COMPLETED! Month ${currentMonth + 1} unlocked!',
      );
    }
  }

  // ================================================
  // Get current month achievements for UI
  // ================================================
  Future<List<Map<String, dynamic>>> getCurrentMonthAchievements() async {
    final currentMonth = await _getCurrentMonth();

    var achievements =
        await (_db.select(_db.achievementsTable)
              ..where((t) => t.monthNumber.equals(currentMonth))
              ..orderBy([(t) => OrderingTerm(expression: t.difficultyRank)]))
            .get();

    // If empty, try reloading from JSON (handles case where migration failed to load assets in background)
    if (achievements.isEmpty) {
      await _db.loadAchievementsFromJson();
      achievements =
          await (_db.select(_db.achievementsTable)
                ..where((t) => t.monthNumber.equals(currentMonth))
                ..orderBy([(t) => OrderingTerm(expression: t.difficultyRank)]))
              .get();
    }

    final unlocked = await _db.select(_db.unlockedAchievementsTable).get();
    final unlockedIds = unlocked.map((u) => u.achievementId).toSet();

    return achievements.map((a) {
      return {'achievement': a, 'unlocked': unlockedIds.contains(a.id)};
    }).toList();
  }

  // ================================================
  // Stream current month achievements (reactive)
  // ================================================
  Stream<List<Map<String, dynamic>>> watchCurrentMonthAchievements() async* {
    final currentMonth = await _getCurrentMonth();

    // Ensure achievements are loaded if the table is empty
    final existing = await _db.select(_db.achievementsTable).get();
    if (existing.isEmpty) {
      await _db.loadAchievementsFromJson();
    }

    await for (final _ in _db.select(_db.achievementsTable).watch()) {
      final achievements =
          await (_db.select(_db.achievementsTable)
                ..where((t) => t.monthNumber.equals(currentMonth))
                ..orderBy([(t) => OrderingTerm(expression: t.difficultyRank)]))
              .get();

      final unlocked = await _db.select(_db.unlockedAchievementsTable).get();
      final unlockedIds = unlocked.map((u) => u.achievementId).toSet();

      yield achievements.map((a) {
        return {'achievement': a, 'unlocked': unlockedIds.contains(a.id)};
      }).toList();
    }
  }

  // ================================================
  // Get newly unlocked achievements to celebrate
  // ================================================
  Future<List<AchievementEntry>> getNewlyUnlockedAchievements() async {
    try {
      final state = await (_db.select(
        _db.achievementStateTable,
      )..limit(1)).getSingleOrNull();

      if (state == null) return [];

      // If lastCheckAt is 0, it means we never checked before.
      // Set it to now and return empty to avoid showing all old achievements as "new"
      if (state.lastCheckAt == null || state.lastCheckAt == 0) {
        await acknowledgeCelebrations();
        return [];
      }

      final lastCheck = state.lastCheckAt!;

      final newlyUnlockedEntries = await (_db.select(
        _db.unlockedAchievementsTable,
      )..where((t) => t.unlockedAt.isBiggerThanValue(lastCheck))).get();

      if (newlyUnlockedEntries.isEmpty) return [];

      final ids = newlyUnlockedEntries.map((e) => e.achievementId).toList();
      final achievements = await (_db.select(
        _db.achievementsTable,
      )..where((t) => t.id.isIn(ids))).get();

      return achievements;
    } catch (e) {
      log('❌ Error getting newly unlocked achievements: $e');
      return [];
    }
  }

  // ================================================
  // Mark celebrations as done
  // ================================================
  Future<void> acknowledgeCelebrations() async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await (_db.update(_db.achievementStateTable)
            ..where((t) => t.id.isNotNull()))
          .write(AchievementStateTableCompanion(lastCheckAt: Value(now)));
    } catch (e) {
      log('❌ Error acknowledging celebrations: $e');
    }
  }
}
