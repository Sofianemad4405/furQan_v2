import 'package:drift/drift.dart';

@DataClassName('UserDailyChallengeEntry')
class UserDailyChallengesTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  DateTimeColumn get day => dateTime()();
  IntColumn get challengeId => integer()();
  TextColumn get titleEn => text()();
  TextColumn get titleAr => text()();
  TextColumn get descriptionEn => text().withDefault(const Constant(''))();
  TextColumn get descriptionAr => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('📖'))();
  TextColumn get type => text()();
  IntColumn get target => integer()();
  IntColumn get progress => integer().withDefault(const Constant(0))();
  IntColumn get reward => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {userId, day, challengeId},
  ];
}
