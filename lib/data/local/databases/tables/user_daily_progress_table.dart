import 'package:drift/drift.dart';
import '../converters/json_converter.dart';

@DataClassName('UserDailyProgressEntry')
class UserDailyProgressTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  DateTimeColumn get day => dateTime()();
  IntColumn get totalHassanat => integer().withDefault(const Constant(0))();
  IntColumn get dailyChallengesCompleted =>
      integer().withDefault(const Constant(0))();
  TextColumn get completedChallengesIds =>
      text().map(const IntListConverter())();
  TextColumn get ayahsRead => text().map(const JsonMapConverter())();
  TextColumn get surahsReadIds => text().map(const IntListConverter())();
  TextColumn get surahsListenedIds => text().map(const IntListConverter())();

  /// Map of reciterName -> list of surah IDs listened today
  /// Example: {"Al-Minshawi": [1, 2, 3], "Al-Husary": [1, 5]}
  TextColumn get surahsListened =>
      text().map(const JsonMapConverter()).withDefault(const Constant('{}'))();
  IntColumn get duasAndAzkar => integer().withDefault(const Constant(0))();
  IntColumn get ahadithRead => integer().withDefault(const Constant(0))();
  RealColumn get readingTime => real().withDefault(const Constant(0.0))();
  RealColumn get listeningMinutes => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {userId, day},
  ];
}
