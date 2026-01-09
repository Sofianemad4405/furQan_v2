import 'package:drift/drift.dart';

/// Achievement state table
/// Tracks which month the user is currently on
/// One row per user (for multi-user support in future)
@DataClassName('AchievementStateEntry')
class AchievementStateTable extends Table {
  /// Auto-incrementing ID
  IntColumn get id => integer().autoIncrement()();

  /// Current achievement month (1-12)
  IntColumn get currentMonth => integer().withDefault(const Constant(1))();

  /// Unix timestamp when current month was completed (null if not completed)
  IntColumn get monthCompletedAt => integer().nullable()();

  /// Last check timestamp (for detecting month changes)
  IntColumn get lastCheckAt => integer().nullable()();
}
