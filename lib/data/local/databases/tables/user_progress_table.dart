import 'package:drift/drift.dart';
import '../converters/json_converter.dart';

@DataClassName('UserProgressEntry')
class UserProgressTable extends Table {
  TextColumn get userId => text()();
  IntColumn get totalHassanat => integer().withDefault(const Constant(0))();
  TextColumn get ayahsRead => text().map(const JsonMapConverter())();
  TextColumn get surahsReadIds => text().map(const IntListConverter())();
  TextColumn get surahsListenedIds => text().map(const IntListConverter())();
  IntColumn get azkarRecited => integer().withDefault(const Constant(0))();
  IntColumn get duasRecited => integer().withDefault(const Constant(0))();
  RealColumn get readingTime => real().withDefault(const Constant(0.0))();
  RealColumn get listeningMinutes => real().withDefault(const Constant(0.0))();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get bestStreak => integer().withDefault(const Constant(0))();
  TextColumn get likedAyahs => text().map(const JsonConverter())();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userId};
}
