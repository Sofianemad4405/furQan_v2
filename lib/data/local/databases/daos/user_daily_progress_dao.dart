import 'package:drift/drift.dart';
import '../app_data_base.dart';
import '../tables/user_daily_progress_table.dart';

part 'user_daily_progress_dao.g.dart';

@DriftAccessor(tables: [UserDailyProgressTable])
class UserDailyProgressDao extends DatabaseAccessor<AppDatabase>
    with _$UserDailyProgressDaoMixin {
  UserDailyProgressDao(super.db);

  DateTime _normalizedDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<UserDailyProgressEntry?> getDailyProgress(
    String userId,
    DateTime day,
  ) {
    final date = _normalizedDate(day);
    return (select(userDailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.day.equals(date)))
        .getSingleOrNull();
  }

  Future<UserDailyProgressEntry?> getTodayProgress(String userId) {
    return getDailyProgress(userId, DateTime.now());
  }

  Future<UserDailyProgressEntry> getOrCreateTodayProgress(String userId) async {
    final today = _normalizedDate(DateTime.now());
    final existing = await getDailyProgress(userId, today);
    if (existing != null) return existing;

    await into(userDailyProgressTable).insert(
      UserDailyProgressTableCompanion.insert(
        userId: userId,
        day: today,
        totalHassanat: const Value(0),
        completedChallengesIds: const <int>[],
        ayahsRead: const {}.cast<String, List<int>>(),
        surahsReadIds: const <int>[],
        surahsListenedIds: const <int>[],
        surahsListened: const Value(<String, List<int>>{}),
      ),
    );
    return (await getDailyProgress(userId, today))!;
  }

  Future<void> updateTodayProgress(
    String userId,
    UserDailyProgressTableCompanion companion,
  ) async {
    final today = _normalizedDate(DateTime.now());
    await (update(userDailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.day.equals(today)))
        .write(companion);
  }

  Stream<UserDailyProgressEntry?> watchTodayProgress(String userId) { 
    final today = _normalizedDate(DateTime.now());
    return (select(userDailyProgressTable)
    
          ..where((t) => t.userId.equals(userId) & t.day.equals(today)))
        .watchSingleOrNull();
  }

  Future<List<UserDailyProgressEntry>> getLast7DaysStats(String userId) {
    final weekAgo = _normalizedDate(
      DateTime.now().subtract(const Duration(days: 6)),
    );
    return (select(userDailyProgressTable)
          ..where(
            (t) =>
                t.userId.equals(userId) & t.day.isBiggerOrEqualValue(weekAgo),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.day)]))
        .get();
  }

  Future<List<UserDailyProgressEntry>> getMonthlyStats(
    String userId,
    DateTime month,
  ) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    return (select(userDailyProgressTable)..where(
          (t) =>
              t.userId.equals(userId) &
              t.day.isBiggerOrEqualValue(start) &
              t.day.isSmallerOrEqualValue(end),
        ))
        .get();
  }

  /// Get all daily entries within the current month for weekly aggregation
  Future<List<UserDailyProgressEntry>> getCurrentMonthStats(String userId) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);
    return (select(userDailyProgressTable)
          ..where(
            (t) =>
                t.userId.equals(userId) &
                t.day.isBiggerOrEqualValue(start) &
                t.day.isSmallerOrEqualValue(end),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.day)]))
        .get();
  }
}
