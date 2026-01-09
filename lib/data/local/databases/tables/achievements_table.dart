import 'package:drift/drift.dart';

/// Achievements definition table
/// Stores metadata for all 96 achievements (loaded from JSON)
@DataClassName('AchievementEntry')
class AchievementsTable extends Table {
  /// Unique achievement ID (e.g., "month_1_achievement_1")
  TextColumn get id => text()();

  /// Month number (1-12)
  IntColumn get monthNumber => integer()();

  /// Difficulty rank within month (1-8, easiest to hardest)
  IntColumn get difficultyRank => integer()();

  /// English title
  TextColumn get titleEn => text()();

  /// Arabic title
  TextColumn get titleAr => text()();

  /// English description
  TextColumn get descriptionEn => text()();

  /// Arabic description
  TextColumn get descriptionAr => text()();

  /// Achievement icon (emoji)
  TextColumn get icon => text()();

  /// Unlock rules as JSON string
  TextColumn get unlockRules => text()();

  /// Reward in hasanat
  IntColumn get rewardHasanat => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {monthNumber, difficultyRank}, // Each month-rank combo is unique
  ];
}
