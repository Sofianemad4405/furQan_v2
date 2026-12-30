import 'package:drift/drift.dart';
import '../app_data_base.dart';
import '../tables/user_progress_table.dart';

part 'user_progress_dao.g.dart';

@DriftAccessor(tables: [UserProgressTable])
class UserProgressDao extends DatabaseAccessor<AppDatabase>
    with _$UserProgressDaoMixin {
  UserProgressDao(super.db);

  Future<UserProgressEntry?> getProgress(String userId) {
    return (select(
      userProgressTable,
    )..where((t) => t.userId.equals(userId))).getSingleOrNull();
  }

  Future<UserProgressEntry> getOrCreateProgress(String userId) async {
    final existing = await getProgress(userId);
    if (existing != null) return existing;

    await into(userProgressTable).insert(
      UserProgressTableCompanion.insert(
        userId: userId,
        totalHassanat: const Value(0),
        ayahsRead: const {}.cast<String, List<int>>(),
        surahsReadIds: const <int>[],
        surahsListenedIds: const <int>[],
        surahsListened: const Value(<String, List<int>>{}),
        likedAyahs: const <String, dynamic>{},
      ),
      mode: InsertMode.insertOrIgnore,
    );
    return (await getProgress(userId))!;
  }

  Future<void> updateProgress(
    String userId,
    UserProgressTableCompanion companion,
  ) {
    return (update(
      userProgressTable,
    )..where((t) => t.userId.equals(userId))).write(companion);
  }

  Stream<UserProgressEntry?> watchProgress(String userId) {
    return (select(
      userProgressTable,
    )..where((t) => t.userId.equals(userId))).watchSingleOrNull();
  }
}
