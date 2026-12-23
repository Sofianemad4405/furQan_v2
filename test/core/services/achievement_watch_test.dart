import 'dart:async';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/achievement_engine.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'achievement grid observes unlocks and month changes without reopening',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final engine = AchievementEngine(db);
      final updates = StreamIterator(engine.watchCurrentMonthAchievements());
      addTearDown(updates.cancel);
      Future<void> next() async {
        expect(
          await updates.moveNext().timeout(const Duration(seconds: 3)),
          isTrue,
        );
      }

      await next();
      final first = updates.current.first;
      expect(first.unlocked, isFalse);
      await db
          .into(db.unlockedAchievementsTable)
          .insert(
            UnlockedAchievementsTableCompanion.insert(
              achievementId: first.id,
              unlockedAt: 100,
            ),
          );
      await next();
      expect(updates.current.first.unlocked, isTrue);
      await db
          .update(db.achievementStateTable)
          .write(const AchievementStateTableCompanion(currentMonth: Value(2)));
      await next();
      expect(updates.current.first.id, isNot(first.id));
      expect(updates.current.first.unlocked, isFalse);
      expect(
        updates.current.map((a) => a.difficultyRank),
        orderedEquals([1, 2, 3, 4, 5, 6, 7, 8]),
      );
    },
  );
}
