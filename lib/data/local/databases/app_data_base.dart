import 'dart:developer';
import 'dart:io';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'converters/json_converter.dart';

import 'tables/user_progress_table.dart';
import 'tables/user_daily_progress_table.dart';
import 'tables/user_daily_challenges_table.dart';
import 'tables/achievements_table.dart';
import 'tables/unlocked_achievements_table.dart';
import 'tables/achievement_state_table.dart';

part 'app_data_base.g.dart';

@DriftDatabase(
  tables: [
    UserProgressTable,
    UserDailyProgressTable,
    UserDailyChallengesTable,
    AchievementsTable,
    UnlockedAchievementsTable,
    AchievementStateTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 5; // Added surahsListened map field

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      // Initialize achievement state
      await into(
        achievementStateTable,
      ).insert(AchievementStateTableCompanion.insert());

      // Load achievements from JSON
      await loadAchievementsFromJson();
    },
    onUpgrade: (m, from, to) async {
      if (from == 1 && to >= 2) {
        // Create new achievement tables
        await m.createTable(achievementsTable);
        await m.createTable(unlockedAchievementsTable);
        await m.createTable(achievementStateTable);

        // Initialize achievement state
        await into(
          achievementStateTable,
        ).insert(AchievementStateTableCompanion.insert());

        // Load achievements from JSON
        await loadAchievementsFromJson();

        // Add new columns to user_progress_table
        await m.addColumn(userProgressTable, userProgressTable.totalSurahsRead);
        await m.addColumn(
          userProgressTable,
          userProgressTable.uniqueSurahsRead,
        );
        await m.addColumn(userProgressTable, userProgressTable.totalAyahsRead);
        await m.addColumn(
          userProgressTable,
          userProgressTable.totalReadingMinutes,
        );
        await m.addColumn(userProgressTable, userProgressTable.totalDhikr);
        await m.addColumn(userProgressTable, userProgressTable.totalDuas);
        await m.addColumn(
          userProgressTable,
          userProgressTable.challengesCompleted,
        );
        await m.addColumn(userProgressTable, userProgressTable.longestStreak);
        await m.addColumn(
          userProgressTable,
          userProgressTable.lastActivityDate,
        );
        await m.addColumn(
          userProgressTable,
          userProgressTable.timeBasedActions,
        );
      }
      if (from < 3 && to >= 3) {
        // Migration v3: Merge azkarRecited and duasRecited into duasAndAzkar,
        // and add ahadithRead column

        // Add new columns to both tables
        await m.addColumn(userProgressTable, userProgressTable.duasAndAzkar);
        await m.addColumn(userProgressTable, userProgressTable.ahadithRead);
        await m.addColumn(
          userDailyProgressTable,
          userDailyProgressTable.duasAndAzkar,
        );
        await m.addColumn(
          userDailyProgressTable,
          userDailyProgressTable.ahadithRead,
        );

        // Migrate data: sum old columns into new merged column
        await customStatement('''
          UPDATE user_progress_table
          SET duas_and_azkar = COALESCE(azkar_recited, 0) + COALESCE(duas_recited, 0)
        ''');
        await customStatement('''
          UPDATE user_daily_progress_table
          SET duas_and_azkar = COALESCE(azkar_recited, 0) + COALESCE(duas_recited, 0)
        ''');
      }
      // Note: Quran search tables (v4) are created dynamically in LocalSearchDataSource
      // using raw SQL when first accessed, not through Drift migrations

      if (from < 5 && to >= 5) {
        // Migration v5: Add surahsListened map field for reciter-based tracking
        await m.addColumn(userProgressTable, userProgressTable.surahsListened);
        await m.addColumn(
          userDailyProgressTable,
          userDailyProgressTable.surahsListened,
        );
      }
    },
  );

  /// Load achievements from JSON file
  Future<void> loadAchievementsFromJson() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/achievements.json',
      );
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      final achievementsList = (data['achievements'] as List)
          .map(
            (json) => AchievementsTableCompanion.insert(
              id: json['id'] as String,
              monthNumber: json['month_number'] as int,
              difficultyRank: json['difficulty_rank'] as int,
              titleEn: json['title_en'] as String,
              titleAr: json['title_ar'] as String,
              descriptionEn: json['description_en'] as String,
              descriptionAr: json['description_ar'] as String,
              icon: json['icon'] as String,
              unlockRules: jsonEncode(json['unlock_rules']),
              rewardHasanat: Value(json['reward_hasanat'] as int? ?? 0),
            ),
          )
          .toList();

      await batch((batch) {
        batch.insertAll(
          achievementsTable,
          achievementsList,
          mode: InsertMode.insertOrReplace,
        );
      });
    } catch (e) {
      log('Error loading achievements: $e');
    }
  }

  /// Clear ALL user data from all tables (for logout/account switching)
  Future<void> clearAllUserData() async {
    await delete(userProgressTable).go();
    await delete(userDailyProgressTable).go();
    await delete(userDailyChallengesTable).go();
    await delete(unlockedAchievementsTable).go();
    // Reset achievement state
    await delete(achievementStateTable).go();
    await into(
      achievementStateTable,
    ).insert(AchievementStateTableCompanion.insert());
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'furqan.db'));
    return NativeDatabase.createInBackground(file);
  });
}
