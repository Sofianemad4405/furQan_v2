import 'package:drift/drift.dart';
import '../app_data_base.dart';
import '../tables/user_daily_challenges_table.dart';

part 'user_daily_challenges_dao.g.dart';

@DriftAccessor(tables: [UserDailyChallengesTable])
class UserDailyChallengesDao extends DatabaseAccessor<AppDatabase>
    with _$UserDailyChallengesDaoMixin {
  UserDailyChallengesDao(super.db);

  DateTime _normalizedDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<List<UserDailyChallengeEntry>> getTodayChallenges(String userId) {
    final today = _normalizedDate(DateTime.now());
    return (select(
      userDailyChallengesTable,
    )..where((t) => t.userId.equals(userId) & t.day.equals(today))).get();
  }

  Future<void> createChallenges(
    List<UserDailyChallengesTableCompanion> companions,
  ) async {
    await batch((batch) {
      batch.insertAll(
        userDailyChallengesTable,
        companions,
        mode: InsertMode.insertOrIgnore, // Ignore duplicates
      );
    });
  }

  Future<void> updateChallengeProgress(
    String userId,
    int challengeId,
    int progress,
  ) async {
    final today = _normalizedDate(DateTime.now());
    await (update(userDailyChallengesTable)..where(
          (t) =>
              t.userId.equals(userId) &
              t.challengeId.equals(challengeId) &
              t.day.equals(today),
        ))
        .write(
          UserDailyChallengesTableCompanion(
            progress: Value(progress),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Stream<List<UserDailyChallengeEntry>> watchTodayChallenges(String userId) {
    final today = _normalizedDate(DateTime.now());
    return (select(
      userDailyChallengesTable,
    )..where((t) => t.userId.equals(userId) & t.day.equals(today))).watch();
  }

  Future<void> deleteTodayChallenges(String userId) async {
    final today = _normalizedDate(DateTime.now());
    await (delete(
      userDailyChallengesTable,
    )..where((t) => t.userId.equals(userId) & t.day.equals(today))).go();
  }

  /// Delete ALL challenges for a user (all dates)
  Future<void> deleteAllUserChallenges(String userId) async {
    await (delete(
      userDailyChallengesTable,
    )..where((t) => t.userId.equals(userId))).go();
  }
}
