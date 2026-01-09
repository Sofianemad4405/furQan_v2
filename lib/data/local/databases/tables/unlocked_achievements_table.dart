import 'package:drift/drift.dart';

/// Unlocked achievements table
/// INSERT-ONLY table - no boolean flags
/// Only contains achievements that have been unlocked
@DataClassName('UnlockedAchievementEntry')
class UnlockedAchievementsTable extends Table {
  /// Auto-incrementing ID
  IntColumn get id => integer().autoIncrement()();

  /// Reference to achievement ID
  TextColumn get achievementId => text()();

  /// Unix timestamp when unlocked
  IntColumn get unlockedAt => integer()();

  /// Event that triggered unlock (optional)
  TextColumn get triggerEvent => text().nullable()();

  /// Value associated with trigger (optional)
  TextColumn get triggerValue => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {achievementId}, // Can only unlock each achievement once
  ];
}
