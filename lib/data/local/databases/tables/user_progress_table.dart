import 'package:drift/drift.dart';
import '../converters/json_converter.dart';

@DataClassName('UserProgressEntry')
class UserProgressTable extends Table {
  TextColumn get userId => text()();
  IntColumn get totalHassanat => integer().withDefault(const Constant(0))();
  TextColumn get ayahsRead => text().map(const JsonMapConverter())();
  TextColumn get surahsReadIds => text().map(const IntListConverter())();
  TextColumn get surahsListenedIds => text().map(const IntListConverter())();

  /// Map of reciterName -> list of surah IDs listened
  /// Example: {"Al-Minshawi": [1, 2, 3], "Al-Husary": [1, 5]}
  TextColumn get surahsListened =>
      text().map(const JsonMapConverter()).withDefault(const Constant('{}'))();
  IntColumn get duasAndAzkar => integer().withDefault(const Constant(0))();
  IntColumn get ahadithRead => integer().withDefault(const Constant(0))();

  /// Map of hadithId -> timestamp (ISO string) to track which specific hadiths have been read
  /// Structure: {"bukhari_1": "2025-01-30T10:00:00Z", "muslim_42": "2025-01-29T14:30:00Z"}
  /// This is more scalable than creating a row per hadith and allows O(1) lookup
  TextColumn get readHadithsMap =>
      text().map(const JsonConverter()).withDefault(const Constant('{}'))();
  RealColumn get readingTime => real().withDefault(const Constant(0.0))();
  RealColumn get listeningMinutes => real().withDefault(const Constant(0.0))();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get bestStreak => integer().withDefault(const Constant(0))();
  TextColumn get likedAyahs => text().map(const JsonConverter())();

  // Achievement-related fields
  IntColumn get totalSurahsRead => integer().withDefault(const Constant(0))();
  IntColumn get uniqueSurahsRead => integer().withDefault(const Constant(0))();
  IntColumn get totalAyahsRead => integer().withDefault(const Constant(0))();
  IntColumn get totalReadingMinutes =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalDhikr => integer().withDefault(const Constant(0))();
  IntColumn get totalDuas => integer().withDefault(const Constant(0))();
  IntColumn get challengesCompleted =>
      integer().withDefault(const Constant(0))();
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();
  IntColumn get lastActivityDate => integer().nullable()(); // Unix timestamp
  TextColumn get timeBasedActions => text().withDefault(
    const Constant('{}'),
  )(); // JSON for time-based tracking

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userId};
}
