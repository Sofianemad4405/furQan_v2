import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'converters/json_converter.dart';

import 'tables/user_progress_table.dart';
import 'tables/user_daily_progress_table.dart';
import 'tables/user_daily_challenges_table.dart';

part 'app_data_base.g.dart';

@DriftDatabase(
  tables: [UserProgressTable, UserDailyProgressTable, UserDailyChallengesTable],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Handle future migrations here
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'furqan.db'));
    return NativeDatabase.createInBackground(file);
  });
}
