// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_data_base.dart';

// ignore_for_file: type=lint
class $UserProgressTableTable extends UserProgressTable
    with TableInfo<$UserProgressTableTable, UserProgressEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalHassanatMeta =
      const VerificationMeta('totalHassanat');
  @override
  late final GeneratedColumn<int> totalHassanat = GeneratedColumn<int>(
      'total_hassanat', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _ayahsReadMeta =
      const VerificationMeta('ayahsRead');
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
      ayahsRead = GeneratedColumn<String>('ayahs_read', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Map<String, List<int>>>(
              $UserProgressTableTable.$converterayahsRead);
  static const VerificationMeta _surahsReadIdsMeta =
      const VerificationMeta('surahsReadIds');
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> surahsReadIds =
      GeneratedColumn<String>('surahs_read_ids', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<int>>(
              $UserProgressTableTable.$convertersurahsReadIds);
  static const VerificationMeta _surahsListenedIdsMeta =
      const VerificationMeta('surahsListenedIds');
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
      surahsListenedIds = GeneratedColumn<String>(
              'surahs_listened_ids', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<int>>(
              $UserProgressTableTable.$convertersurahsListenedIds);
  static const VerificationMeta _azkarRecitedMeta =
      const VerificationMeta('azkarRecited');
  @override
  late final GeneratedColumn<int> azkarRecited = GeneratedColumn<int>(
      'azkar_recited', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _duasRecitedMeta =
      const VerificationMeta('duasRecited');
  @override
  late final GeneratedColumn<int> duasRecited = GeneratedColumn<int>(
      'duas_recited', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _readingTimeMeta =
      const VerificationMeta('readingTime');
  @override
  late final GeneratedColumn<double> readingTime = GeneratedColumn<double>(
      'reading_time', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _listeningMinutesMeta =
      const VerificationMeta('listeningMinutes');
  @override
  late final GeneratedColumn<double> listeningMinutes = GeneratedColumn<double>(
      'listening_minutes', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _currentStreakMeta =
      const VerificationMeta('currentStreak');
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
      'current_streak', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _bestStreakMeta =
      const VerificationMeta('bestStreak');
  @override
  late final GeneratedColumn<int> bestStreak = GeneratedColumn<int>(
      'best_streak', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _likedAyahsMeta =
      const VerificationMeta('likedAyahs');
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
      likedAyahs = GeneratedColumn<String>('liked_ayahs', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Map<String, dynamic>>(
              $UserProgressTableTable.$converterlikedAyahs);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        userId,
        totalHassanat,
        ayahsRead,
        surahsReadIds,
        surahsListenedIds,
        azkarRecited,
        duasRecited,
        readingTime,
        listeningMinutes,
        currentStreak,
        bestStreak,
        likedAyahs,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_progress_table';
  @override
  VerificationContext validateIntegrity(Insertable<UserProgressEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('total_hassanat')) {
      context.handle(
          _totalHassanatMeta,
          totalHassanat.isAcceptableOrUnknown(
              data['total_hassanat']!, _totalHassanatMeta));
    }
    context.handle(_ayahsReadMeta, const VerificationResult.success());
    context.handle(_surahsReadIdsMeta, const VerificationResult.success());
    context.handle(_surahsListenedIdsMeta, const VerificationResult.success());
    if (data.containsKey('azkar_recited')) {
      context.handle(
          _azkarRecitedMeta,
          azkarRecited.isAcceptableOrUnknown(
              data['azkar_recited']!, _azkarRecitedMeta));
    }
    if (data.containsKey('duas_recited')) {
      context.handle(
          _duasRecitedMeta,
          duasRecited.isAcceptableOrUnknown(
              data['duas_recited']!, _duasRecitedMeta));
    }
    if (data.containsKey('reading_time')) {
      context.handle(
          _readingTimeMeta,
          readingTime.isAcceptableOrUnknown(
              data['reading_time']!, _readingTimeMeta));
    }
    if (data.containsKey('listening_minutes')) {
      context.handle(
          _listeningMinutesMeta,
          listeningMinutes.isAcceptableOrUnknown(
              data['listening_minutes']!, _listeningMinutesMeta));
    }
    if (data.containsKey('current_streak')) {
      context.handle(
          _currentStreakMeta,
          currentStreak.isAcceptableOrUnknown(
              data['current_streak']!, _currentStreakMeta));
    }
    if (data.containsKey('best_streak')) {
      context.handle(
          _bestStreakMeta,
          bestStreak.isAcceptableOrUnknown(
              data['best_streak']!, _bestStreakMeta));
    }
    context.handle(_likedAyahsMeta, const VerificationResult.success());
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserProgressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProgressEntry(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      totalHassanat: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_hassanat'])!,
      ayahsRead: $UserProgressTableTable.$converterayahsRead.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}ayahs_read'])!),
      surahsReadIds: $UserProgressTableTable.$convertersurahsReadIds.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}surahs_read_ids'])!),
      surahsListenedIds: $UserProgressTableTable.$convertersurahsListenedIds
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}surahs_listened_ids'])!),
      azkarRecited: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}azkar_recited'])!,
      duasRecited: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duas_recited'])!,
      readingTime: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}reading_time'])!,
      listeningMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}listening_minutes'])!,
      currentStreak: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_streak'])!,
      bestStreak: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}best_streak'])!,
      likedAyahs: $UserProgressTableTable.$converterlikedAyahs.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}liked_ayahs'])!),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserProgressTableTable createAlias(String alias) {
    return $UserProgressTableTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, List<int>>, String> $converterayahsRead =
      const JsonMapConverter();
  static TypeConverter<List<int>, String> $convertersurahsReadIds =
      const IntListConverter();
  static TypeConverter<List<int>, String> $convertersurahsListenedIds =
      const IntListConverter();
  static TypeConverter<Map<String, dynamic>, String> $converterlikedAyahs =
      const JsonConverter();
}

class UserProgressEntry extends DataClass
    implements Insertable<UserProgressEntry> {
  final String userId;
  final int totalHassanat;
  final Map<String, List<int>> ayahsRead;
  final List<int> surahsReadIds;
  final List<int> surahsListenedIds;
  final int azkarRecited;
  final int duasRecited;
  final double readingTime;
  final double listeningMinutes;
  final int currentStreak;
  final int bestStreak;
  final Map<String, dynamic> likedAyahs;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserProgressEntry(
      {required this.userId,
      required this.totalHassanat,
      required this.ayahsRead,
      required this.surahsReadIds,
      required this.surahsListenedIds,
      required this.azkarRecited,
      required this.duasRecited,
      required this.readingTime,
      required this.listeningMinutes,
      required this.currentStreak,
      required this.bestStreak,
      required this.likedAyahs,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['total_hassanat'] = Variable<int>(totalHassanat);
    {
      map['ayahs_read'] = Variable<String>(
          $UserProgressTableTable.$converterayahsRead.toSql(ayahsRead));
    }
    {
      map['surahs_read_ids'] = Variable<String>(
          $UserProgressTableTable.$convertersurahsReadIds.toSql(surahsReadIds));
    }
    {
      map['surahs_listened_ids'] = Variable<String>($UserProgressTableTable
          .$convertersurahsListenedIds
          .toSql(surahsListenedIds));
    }
    map['azkar_recited'] = Variable<int>(azkarRecited);
    map['duas_recited'] = Variable<int>(duasRecited);
    map['reading_time'] = Variable<double>(readingTime);
    map['listening_minutes'] = Variable<double>(listeningMinutes);
    map['current_streak'] = Variable<int>(currentStreak);
    map['best_streak'] = Variable<int>(bestStreak);
    {
      map['liked_ayahs'] = Variable<String>(
          $UserProgressTableTable.$converterlikedAyahs.toSql(likedAyahs));
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProgressTableCompanion toCompanion(bool nullToAbsent) {
    return UserProgressTableCompanion(
      userId: Value(userId),
      totalHassanat: Value(totalHassanat),
      ayahsRead: Value(ayahsRead),
      surahsReadIds: Value(surahsReadIds),
      surahsListenedIds: Value(surahsListenedIds),
      azkarRecited: Value(azkarRecited),
      duasRecited: Value(duasRecited),
      readingTime: Value(readingTime),
      listeningMinutes: Value(listeningMinutes),
      currentStreak: Value(currentStreak),
      bestStreak: Value(bestStreak),
      likedAyahs: Value(likedAyahs),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProgressEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProgressEntry(
      userId: serializer.fromJson<String>(json['userId']),
      totalHassanat: serializer.fromJson<int>(json['totalHassanat']),
      ayahsRead: serializer.fromJson<Map<String, List<int>>>(json['ayahsRead']),
      surahsReadIds: serializer.fromJson<List<int>>(json['surahsReadIds']),
      surahsListenedIds:
          serializer.fromJson<List<int>>(json['surahsListenedIds']),
      azkarRecited: serializer.fromJson<int>(json['azkarRecited']),
      duasRecited: serializer.fromJson<int>(json['duasRecited']),
      readingTime: serializer.fromJson<double>(json['readingTime']),
      listeningMinutes: serializer.fromJson<double>(json['listeningMinutes']),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      bestStreak: serializer.fromJson<int>(json['bestStreak']),
      likedAyahs: serializer.fromJson<Map<String, dynamic>>(json['likedAyahs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'totalHassanat': serializer.toJson<int>(totalHassanat),
      'ayahsRead': serializer.toJson<Map<String, List<int>>>(ayahsRead),
      'surahsReadIds': serializer.toJson<List<int>>(surahsReadIds),
      'surahsListenedIds': serializer.toJson<List<int>>(surahsListenedIds),
      'azkarRecited': serializer.toJson<int>(azkarRecited),
      'duasRecited': serializer.toJson<int>(duasRecited),
      'readingTime': serializer.toJson<double>(readingTime),
      'listeningMinutes': serializer.toJson<double>(listeningMinutes),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'bestStreak': serializer.toJson<int>(bestStreak),
      'likedAyahs': serializer.toJson<Map<String, dynamic>>(likedAyahs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProgressEntry copyWith(
          {String? userId,
          int? totalHassanat,
          Map<String, List<int>>? ayahsRead,
          List<int>? surahsReadIds,
          List<int>? surahsListenedIds,
          int? azkarRecited,
          int? duasRecited,
          double? readingTime,
          double? listeningMinutes,
          int? currentStreak,
          int? bestStreak,
          Map<String, dynamic>? likedAyahs,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      UserProgressEntry(
        userId: userId ?? this.userId,
        totalHassanat: totalHassanat ?? this.totalHassanat,
        ayahsRead: ayahsRead ?? this.ayahsRead,
        surahsReadIds: surahsReadIds ?? this.surahsReadIds,
        surahsListenedIds: surahsListenedIds ?? this.surahsListenedIds,
        azkarRecited: azkarRecited ?? this.azkarRecited,
        duasRecited: duasRecited ?? this.duasRecited,
        readingTime: readingTime ?? this.readingTime,
        listeningMinutes: listeningMinutes ?? this.listeningMinutes,
        currentStreak: currentStreak ?? this.currentStreak,
        bestStreak: bestStreak ?? this.bestStreak,
        likedAyahs: likedAyahs ?? this.likedAyahs,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserProgressEntry copyWithCompanion(UserProgressTableCompanion data) {
    return UserProgressEntry(
      userId: data.userId.present ? data.userId.value : this.userId,
      totalHassanat: data.totalHassanat.present
          ? data.totalHassanat.value
          : this.totalHassanat,
      ayahsRead: data.ayahsRead.present ? data.ayahsRead.value : this.ayahsRead,
      surahsReadIds: data.surahsReadIds.present
          ? data.surahsReadIds.value
          : this.surahsReadIds,
      surahsListenedIds: data.surahsListenedIds.present
          ? data.surahsListenedIds.value
          : this.surahsListenedIds,
      azkarRecited: data.azkarRecited.present
          ? data.azkarRecited.value
          : this.azkarRecited,
      duasRecited:
          data.duasRecited.present ? data.duasRecited.value : this.duasRecited,
      readingTime:
          data.readingTime.present ? data.readingTime.value : this.readingTime,
      listeningMinutes: data.listeningMinutes.present
          ? data.listeningMinutes.value
          : this.listeningMinutes,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      bestStreak:
          data.bestStreak.present ? data.bestStreak.value : this.bestStreak,
      likedAyahs:
          data.likedAyahs.present ? data.likedAyahs.value : this.likedAyahs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressEntry(')
          ..write('userId: $userId, ')
          ..write('totalHassanat: $totalHassanat, ')
          ..write('ayahsRead: $ayahsRead, ')
          ..write('surahsReadIds: $surahsReadIds, ')
          ..write('surahsListenedIds: $surahsListenedIds, ')
          ..write('azkarRecited: $azkarRecited, ')
          ..write('duasRecited: $duasRecited, ')
          ..write('readingTime: $readingTime, ')
          ..write('listeningMinutes: $listeningMinutes, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('likedAyahs: $likedAyahs, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userId,
      totalHassanat,
      ayahsRead,
      surahsReadIds,
      surahsListenedIds,
      azkarRecited,
      duasRecited,
      readingTime,
      listeningMinutes,
      currentStreak,
      bestStreak,
      likedAyahs,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProgressEntry &&
          other.userId == this.userId &&
          other.totalHassanat == this.totalHassanat &&
          other.ayahsRead == this.ayahsRead &&
          other.surahsReadIds == this.surahsReadIds &&
          other.surahsListenedIds == this.surahsListenedIds &&
          other.azkarRecited == this.azkarRecited &&
          other.duasRecited == this.duasRecited &&
          other.readingTime == this.readingTime &&
          other.listeningMinutes == this.listeningMinutes &&
          other.currentStreak == this.currentStreak &&
          other.bestStreak == this.bestStreak &&
          other.likedAyahs == this.likedAyahs &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserProgressTableCompanion extends UpdateCompanion<UserProgressEntry> {
  final Value<String> userId;
  final Value<int> totalHassanat;
  final Value<Map<String, List<int>>> ayahsRead;
  final Value<List<int>> surahsReadIds;
  final Value<List<int>> surahsListenedIds;
  final Value<int> azkarRecited;
  final Value<int> duasRecited;
  final Value<double> readingTime;
  final Value<double> listeningMinutes;
  final Value<int> currentStreak;
  final Value<int> bestStreak;
  final Value<Map<String, dynamic>> likedAyahs;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserProgressTableCompanion({
    this.userId = const Value.absent(),
    this.totalHassanat = const Value.absent(),
    this.ayahsRead = const Value.absent(),
    this.surahsReadIds = const Value.absent(),
    this.surahsListenedIds = const Value.absent(),
    this.azkarRecited = const Value.absent(),
    this.duasRecited = const Value.absent(),
    this.readingTime = const Value.absent(),
    this.listeningMinutes = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.bestStreak = const Value.absent(),
    this.likedAyahs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProgressTableCompanion.insert({
    required String userId,
    this.totalHassanat = const Value.absent(),
    required Map<String, List<int>> ayahsRead,
    required List<int> surahsReadIds,
    required List<int> surahsListenedIds,
    this.azkarRecited = const Value.absent(),
    this.duasRecited = const Value.absent(),
    this.readingTime = const Value.absent(),
    this.listeningMinutes = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.bestStreak = const Value.absent(),
    required Map<String, dynamic> likedAyahs,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        ayahsRead = Value(ayahsRead),
        surahsReadIds = Value(surahsReadIds),
        surahsListenedIds = Value(surahsListenedIds),
        likedAyahs = Value(likedAyahs);
  static Insertable<UserProgressEntry> custom({
    Expression<String>? userId,
    Expression<int>? totalHassanat,
    Expression<String>? ayahsRead,
    Expression<String>? surahsReadIds,
    Expression<String>? surahsListenedIds,
    Expression<int>? azkarRecited,
    Expression<int>? duasRecited,
    Expression<double>? readingTime,
    Expression<double>? listeningMinutes,
    Expression<int>? currentStreak,
    Expression<int>? bestStreak,
    Expression<String>? likedAyahs,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (totalHassanat != null) 'total_hassanat': totalHassanat,
      if (ayahsRead != null) 'ayahs_read': ayahsRead,
      if (surahsReadIds != null) 'surahs_read_ids': surahsReadIds,
      if (surahsListenedIds != null) 'surahs_listened_ids': surahsListenedIds,
      if (azkarRecited != null) 'azkar_recited': azkarRecited,
      if (duasRecited != null) 'duas_recited': duasRecited,
      if (readingTime != null) 'reading_time': readingTime,
      if (listeningMinutes != null) 'listening_minutes': listeningMinutes,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (bestStreak != null) 'best_streak': bestStreak,
      if (likedAyahs != null) 'liked_ayahs': likedAyahs,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProgressTableCompanion copyWith(
      {Value<String>? userId,
      Value<int>? totalHassanat,
      Value<Map<String, List<int>>>? ayahsRead,
      Value<List<int>>? surahsReadIds,
      Value<List<int>>? surahsListenedIds,
      Value<int>? azkarRecited,
      Value<int>? duasRecited,
      Value<double>? readingTime,
      Value<double>? listeningMinutes,
      Value<int>? currentStreak,
      Value<int>? bestStreak,
      Value<Map<String, dynamic>>? likedAyahs,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return UserProgressTableCompanion(
      userId: userId ?? this.userId,
      totalHassanat: totalHassanat ?? this.totalHassanat,
      ayahsRead: ayahsRead ?? this.ayahsRead,
      surahsReadIds: surahsReadIds ?? this.surahsReadIds,
      surahsListenedIds: surahsListenedIds ?? this.surahsListenedIds,
      azkarRecited: azkarRecited ?? this.azkarRecited,
      duasRecited: duasRecited ?? this.duasRecited,
      readingTime: readingTime ?? this.readingTime,
      listeningMinutes: listeningMinutes ?? this.listeningMinutes,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      likedAyahs: likedAyahs ?? this.likedAyahs,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (totalHassanat.present) {
      map['total_hassanat'] = Variable<int>(totalHassanat.value);
    }
    if (ayahsRead.present) {
      map['ayahs_read'] = Variable<String>(
          $UserProgressTableTable.$converterayahsRead.toSql(ayahsRead.value));
    }
    if (surahsReadIds.present) {
      map['surahs_read_ids'] = Variable<String>($UserProgressTableTable
          .$convertersurahsReadIds
          .toSql(surahsReadIds.value));
    }
    if (surahsListenedIds.present) {
      map['surahs_listened_ids'] = Variable<String>($UserProgressTableTable
          .$convertersurahsListenedIds
          .toSql(surahsListenedIds.value));
    }
    if (azkarRecited.present) {
      map['azkar_recited'] = Variable<int>(azkarRecited.value);
    }
    if (duasRecited.present) {
      map['duas_recited'] = Variable<int>(duasRecited.value);
    }
    if (readingTime.present) {
      map['reading_time'] = Variable<double>(readingTime.value);
    }
    if (listeningMinutes.present) {
      map['listening_minutes'] = Variable<double>(listeningMinutes.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (bestStreak.present) {
      map['best_streak'] = Variable<int>(bestStreak.value);
    }
    if (likedAyahs.present) {
      map['liked_ayahs'] = Variable<String>(
          $UserProgressTableTable.$converterlikedAyahs.toSql(likedAyahs.value));
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressTableCompanion(')
          ..write('userId: $userId, ')
          ..write('totalHassanat: $totalHassanat, ')
          ..write('ayahsRead: $ayahsRead, ')
          ..write('surahsReadIds: $surahsReadIds, ')
          ..write('surahsListenedIds: $surahsListenedIds, ')
          ..write('azkarRecited: $azkarRecited, ')
          ..write('duasRecited: $duasRecited, ')
          ..write('readingTime: $readingTime, ')
          ..write('listeningMinutes: $listeningMinutes, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('likedAyahs: $likedAyahs, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserDailyProgressTableTable extends UserDailyProgressTable
    with TableInfo<$UserDailyProgressTableTable, UserDailyProgressEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserDailyProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
      'day', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _totalHassanatMeta =
      const VerificationMeta('totalHassanat');
  @override
  late final GeneratedColumn<int> totalHassanat = GeneratedColumn<int>(
      'total_hassanat', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dailyChallengesCompletedMeta =
      const VerificationMeta('dailyChallengesCompleted');
  @override
  late final GeneratedColumn<int> dailyChallengesCompleted =
      GeneratedColumn<int>('daily_challenges_completed', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _completedChallengesIdsMeta =
      const VerificationMeta('completedChallengesIds');
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
      completedChallengesIds = GeneratedColumn<String>(
              'completed_challenges_ids', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<int>>(
              $UserDailyProgressTableTable.$convertercompletedChallengesIds);
  static const VerificationMeta _ayahsReadMeta =
      const VerificationMeta('ayahsRead');
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
      ayahsRead = GeneratedColumn<String>('ayahs_read', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Map<String, List<int>>>(
              $UserDailyProgressTableTable.$converterayahsRead);
  static const VerificationMeta _surahsReadIdsMeta =
      const VerificationMeta('surahsReadIds');
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> surahsReadIds =
      GeneratedColumn<String>('surahs_read_ids', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<int>>(
              $UserDailyProgressTableTable.$convertersurahsReadIds);
  static const VerificationMeta _surahsListenedIdsMeta =
      const VerificationMeta('surahsListenedIds');
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
      surahsListenedIds = GeneratedColumn<String>(
              'surahs_listened_ids', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<int>>(
              $UserDailyProgressTableTable.$convertersurahsListenedIds);
  static const VerificationMeta _azkarRecitedMeta =
      const VerificationMeta('azkarRecited');
  @override
  late final GeneratedColumn<int> azkarRecited = GeneratedColumn<int>(
      'azkar_recited', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _duasRecitedMeta =
      const VerificationMeta('duasRecited');
  @override
  late final GeneratedColumn<int> duasRecited = GeneratedColumn<int>(
      'duas_recited', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _readingTimeMeta =
      const VerificationMeta('readingTime');
  @override
  late final GeneratedColumn<double> readingTime = GeneratedColumn<double>(
      'reading_time', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _listeningMinutesMeta =
      const VerificationMeta('listeningMinutes');
  @override
  late final GeneratedColumn<double> listeningMinutes = GeneratedColumn<double>(
      'listening_minutes', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        day,
        totalHassanat,
        dailyChallengesCompleted,
        completedChallengesIds,
        ayahsRead,
        surahsReadIds,
        surahsListenedIds,
        azkarRecited,
        duasRecited,
        readingTime,
        listeningMinutes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_daily_progress_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<UserDailyProgressEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('total_hassanat')) {
      context.handle(
          _totalHassanatMeta,
          totalHassanat.isAcceptableOrUnknown(
              data['total_hassanat']!, _totalHassanatMeta));
    }
    if (data.containsKey('daily_challenges_completed')) {
      context.handle(
          _dailyChallengesCompletedMeta,
          dailyChallengesCompleted.isAcceptableOrUnknown(
              data['daily_challenges_completed']!,
              _dailyChallengesCompletedMeta));
    }
    context.handle(
        _completedChallengesIdsMeta, const VerificationResult.success());
    context.handle(_ayahsReadMeta, const VerificationResult.success());
    context.handle(_surahsReadIdsMeta, const VerificationResult.success());
    context.handle(_surahsListenedIdsMeta, const VerificationResult.success());
    if (data.containsKey('azkar_recited')) {
      context.handle(
          _azkarRecitedMeta,
          azkarRecited.isAcceptableOrUnknown(
              data['azkar_recited']!, _azkarRecitedMeta));
    }
    if (data.containsKey('duas_recited')) {
      context.handle(
          _duasRecitedMeta,
          duasRecited.isAcceptableOrUnknown(
              data['duas_recited']!, _duasRecitedMeta));
    }
    if (data.containsKey('reading_time')) {
      context.handle(
          _readingTimeMeta,
          readingTime.isAcceptableOrUnknown(
              data['reading_time']!, _readingTimeMeta));
    }
    if (data.containsKey('listening_minutes')) {
      context.handle(
          _listeningMinutesMeta,
          listeningMinutes.isAcceptableOrUnknown(
              data['listening_minutes']!, _listeningMinutesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {userId, day},
      ];
  @override
  UserDailyProgressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserDailyProgressEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}day'])!,
      totalHassanat: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_hassanat'])!,
      dailyChallengesCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}daily_challenges_completed'])!,
      completedChallengesIds: $UserDailyProgressTableTable
          .$convertercompletedChallengesIds
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}completed_challenges_ids'])!),
      ayahsRead: $UserDailyProgressTableTable.$converterayahsRead.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}ayahs_read'])!),
      surahsReadIds: $UserDailyProgressTableTable.$convertersurahsReadIds
          .fromSql(attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}surahs_read_ids'])!),
      surahsListenedIds: $UserDailyProgressTableTable
          .$convertersurahsListenedIds
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}surahs_listened_ids'])!),
      azkarRecited: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}azkar_recited'])!,
      duasRecited: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duas_recited'])!,
      readingTime: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}reading_time'])!,
      listeningMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}listening_minutes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserDailyProgressTableTable createAlias(String alias) {
    return $UserDailyProgressTableTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $convertercompletedChallengesIds =
      const IntListConverter();
  static TypeConverter<Map<String, List<int>>, String> $converterayahsRead =
      const JsonMapConverter();
  static TypeConverter<List<int>, String> $convertersurahsReadIds =
      const IntListConverter();
  static TypeConverter<List<int>, String> $convertersurahsListenedIds =
      const IntListConverter();
}

class UserDailyProgressEntry extends DataClass
    implements Insertable<UserDailyProgressEntry> {
  final int id;
  final String userId;
  final DateTime day;
  final int totalHassanat;
  final int dailyChallengesCompleted;
  final List<int> completedChallengesIds;
  final Map<String, List<int>> ayahsRead;
  final List<int> surahsReadIds;
  final List<int> surahsListenedIds;
  final int azkarRecited;
  final int duasRecited;
  final double readingTime;
  final double listeningMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserDailyProgressEntry(
      {required this.id,
      required this.userId,
      required this.day,
      required this.totalHassanat,
      required this.dailyChallengesCompleted,
      required this.completedChallengesIds,
      required this.ayahsRead,
      required this.surahsReadIds,
      required this.surahsListenedIds,
      required this.azkarRecited,
      required this.duasRecited,
      required this.readingTime,
      required this.listeningMinutes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['day'] = Variable<DateTime>(day);
    map['total_hassanat'] = Variable<int>(totalHassanat);
    map['daily_challenges_completed'] = Variable<int>(dailyChallengesCompleted);
    {
      map['completed_challenges_ids'] = Variable<String>(
          $UserDailyProgressTableTable.$convertercompletedChallengesIds
              .toSql(completedChallengesIds));
    }
    {
      map['ayahs_read'] = Variable<String>(
          $UserDailyProgressTableTable.$converterayahsRead.toSql(ayahsRead));
    }
    {
      map['surahs_read_ids'] = Variable<String>($UserDailyProgressTableTable
          .$convertersurahsReadIds
          .toSql(surahsReadIds));
    }
    {
      map['surahs_listened_ids'] = Variable<String>($UserDailyProgressTableTable
          .$convertersurahsListenedIds
          .toSql(surahsListenedIds));
    }
    map['azkar_recited'] = Variable<int>(azkarRecited);
    map['duas_recited'] = Variable<int>(duasRecited);
    map['reading_time'] = Variable<double>(readingTime);
    map['listening_minutes'] = Variable<double>(listeningMinutes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserDailyProgressTableCompanion toCompanion(bool nullToAbsent) {
    return UserDailyProgressTableCompanion(
      id: Value(id),
      userId: Value(userId),
      day: Value(day),
      totalHassanat: Value(totalHassanat),
      dailyChallengesCompleted: Value(dailyChallengesCompleted),
      completedChallengesIds: Value(completedChallengesIds),
      ayahsRead: Value(ayahsRead),
      surahsReadIds: Value(surahsReadIds),
      surahsListenedIds: Value(surahsListenedIds),
      azkarRecited: Value(azkarRecited),
      duasRecited: Value(duasRecited),
      readingTime: Value(readingTime),
      listeningMinutes: Value(listeningMinutes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserDailyProgressEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserDailyProgressEntry(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      day: serializer.fromJson<DateTime>(json['day']),
      totalHassanat: serializer.fromJson<int>(json['totalHassanat']),
      dailyChallengesCompleted:
          serializer.fromJson<int>(json['dailyChallengesCompleted']),
      completedChallengesIds:
          serializer.fromJson<List<int>>(json['completedChallengesIds']),
      ayahsRead: serializer.fromJson<Map<String, List<int>>>(json['ayahsRead']),
      surahsReadIds: serializer.fromJson<List<int>>(json['surahsReadIds']),
      surahsListenedIds:
          serializer.fromJson<List<int>>(json['surahsListenedIds']),
      azkarRecited: serializer.fromJson<int>(json['azkarRecited']),
      duasRecited: serializer.fromJson<int>(json['duasRecited']),
      readingTime: serializer.fromJson<double>(json['readingTime']),
      listeningMinutes: serializer.fromJson<double>(json['listeningMinutes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'day': serializer.toJson<DateTime>(day),
      'totalHassanat': serializer.toJson<int>(totalHassanat),
      'dailyChallengesCompleted':
          serializer.toJson<int>(dailyChallengesCompleted),
      'completedChallengesIds':
          serializer.toJson<List<int>>(completedChallengesIds),
      'ayahsRead': serializer.toJson<Map<String, List<int>>>(ayahsRead),
      'surahsReadIds': serializer.toJson<List<int>>(surahsReadIds),
      'surahsListenedIds': serializer.toJson<List<int>>(surahsListenedIds),
      'azkarRecited': serializer.toJson<int>(azkarRecited),
      'duasRecited': serializer.toJson<int>(duasRecited),
      'readingTime': serializer.toJson<double>(readingTime),
      'listeningMinutes': serializer.toJson<double>(listeningMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserDailyProgressEntry copyWith(
          {int? id,
          String? userId,
          DateTime? day,
          int? totalHassanat,
          int? dailyChallengesCompleted,
          List<int>? completedChallengesIds,
          Map<String, List<int>>? ayahsRead,
          List<int>? surahsReadIds,
          List<int>? surahsListenedIds,
          int? azkarRecited,
          int? duasRecited,
          double? readingTime,
          double? listeningMinutes,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      UserDailyProgressEntry(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        day: day ?? this.day,
        totalHassanat: totalHassanat ?? this.totalHassanat,
        dailyChallengesCompleted:
            dailyChallengesCompleted ?? this.dailyChallengesCompleted,
        completedChallengesIds:
            completedChallengesIds ?? this.completedChallengesIds,
        ayahsRead: ayahsRead ?? this.ayahsRead,
        surahsReadIds: surahsReadIds ?? this.surahsReadIds,
        surahsListenedIds: surahsListenedIds ?? this.surahsListenedIds,
        azkarRecited: azkarRecited ?? this.azkarRecited,
        duasRecited: duasRecited ?? this.duasRecited,
        readingTime: readingTime ?? this.readingTime,
        listeningMinutes: listeningMinutes ?? this.listeningMinutes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserDailyProgressEntry copyWithCompanion(
      UserDailyProgressTableCompanion data) {
    return UserDailyProgressEntry(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      day: data.day.present ? data.day.value : this.day,
      totalHassanat: data.totalHassanat.present
          ? data.totalHassanat.value
          : this.totalHassanat,
      dailyChallengesCompleted: data.dailyChallengesCompleted.present
          ? data.dailyChallengesCompleted.value
          : this.dailyChallengesCompleted,
      completedChallengesIds: data.completedChallengesIds.present
          ? data.completedChallengesIds.value
          : this.completedChallengesIds,
      ayahsRead: data.ayahsRead.present ? data.ayahsRead.value : this.ayahsRead,
      surahsReadIds: data.surahsReadIds.present
          ? data.surahsReadIds.value
          : this.surahsReadIds,
      surahsListenedIds: data.surahsListenedIds.present
          ? data.surahsListenedIds.value
          : this.surahsListenedIds,
      azkarRecited: data.azkarRecited.present
          ? data.azkarRecited.value
          : this.azkarRecited,
      duasRecited:
          data.duasRecited.present ? data.duasRecited.value : this.duasRecited,
      readingTime:
          data.readingTime.present ? data.readingTime.value : this.readingTime,
      listeningMinutes: data.listeningMinutes.present
          ? data.listeningMinutes.value
          : this.listeningMinutes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserDailyProgressEntry(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('day: $day, ')
          ..write('totalHassanat: $totalHassanat, ')
          ..write('dailyChallengesCompleted: $dailyChallengesCompleted, ')
          ..write('completedChallengesIds: $completedChallengesIds, ')
          ..write('ayahsRead: $ayahsRead, ')
          ..write('surahsReadIds: $surahsReadIds, ')
          ..write('surahsListenedIds: $surahsListenedIds, ')
          ..write('azkarRecited: $azkarRecited, ')
          ..write('duasRecited: $duasRecited, ')
          ..write('readingTime: $readingTime, ')
          ..write('listeningMinutes: $listeningMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      day,
      totalHassanat,
      dailyChallengesCompleted,
      completedChallengesIds,
      ayahsRead,
      surahsReadIds,
      surahsListenedIds,
      azkarRecited,
      duasRecited,
      readingTime,
      listeningMinutes,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserDailyProgressEntry &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.day == this.day &&
          other.totalHassanat == this.totalHassanat &&
          other.dailyChallengesCompleted == this.dailyChallengesCompleted &&
          other.completedChallengesIds == this.completedChallengesIds &&
          other.ayahsRead == this.ayahsRead &&
          other.surahsReadIds == this.surahsReadIds &&
          other.surahsListenedIds == this.surahsListenedIds &&
          other.azkarRecited == this.azkarRecited &&
          other.duasRecited == this.duasRecited &&
          other.readingTime == this.readingTime &&
          other.listeningMinutes == this.listeningMinutes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserDailyProgressTableCompanion
    extends UpdateCompanion<UserDailyProgressEntry> {
  final Value<int> id;
  final Value<String> userId;
  final Value<DateTime> day;
  final Value<int> totalHassanat;
  final Value<int> dailyChallengesCompleted;
  final Value<List<int>> completedChallengesIds;
  final Value<Map<String, List<int>>> ayahsRead;
  final Value<List<int>> surahsReadIds;
  final Value<List<int>> surahsListenedIds;
  final Value<int> azkarRecited;
  final Value<int> duasRecited;
  final Value<double> readingTime;
  final Value<double> listeningMinutes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const UserDailyProgressTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.day = const Value.absent(),
    this.totalHassanat = const Value.absent(),
    this.dailyChallengesCompleted = const Value.absent(),
    this.completedChallengesIds = const Value.absent(),
    this.ayahsRead = const Value.absent(),
    this.surahsReadIds = const Value.absent(),
    this.surahsListenedIds = const Value.absent(),
    this.azkarRecited = const Value.absent(),
    this.duasRecited = const Value.absent(),
    this.readingTime = const Value.absent(),
    this.listeningMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserDailyProgressTableCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required DateTime day,
    this.totalHassanat = const Value.absent(),
    this.dailyChallengesCompleted = const Value.absent(),
    required List<int> completedChallengesIds,
    required Map<String, List<int>> ayahsRead,
    required List<int> surahsReadIds,
    required List<int> surahsListenedIds,
    this.azkarRecited = const Value.absent(),
    this.duasRecited = const Value.absent(),
    this.readingTime = const Value.absent(),
    this.listeningMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : userId = Value(userId),
        day = Value(day),
        completedChallengesIds = Value(completedChallengesIds),
        ayahsRead = Value(ayahsRead),
        surahsReadIds = Value(surahsReadIds),
        surahsListenedIds = Value(surahsListenedIds);
  static Insertable<UserDailyProgressEntry> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<DateTime>? day,
    Expression<int>? totalHassanat,
    Expression<int>? dailyChallengesCompleted,
    Expression<String>? completedChallengesIds,
    Expression<String>? ayahsRead,
    Expression<String>? surahsReadIds,
    Expression<String>? surahsListenedIds,
    Expression<int>? azkarRecited,
    Expression<int>? duasRecited,
    Expression<double>? readingTime,
    Expression<double>? listeningMinutes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (day != null) 'day': day,
      if (totalHassanat != null) 'total_hassanat': totalHassanat,
      if (dailyChallengesCompleted != null)
        'daily_challenges_completed': dailyChallengesCompleted,
      if (completedChallengesIds != null)
        'completed_challenges_ids': completedChallengesIds,
      if (ayahsRead != null) 'ayahs_read': ayahsRead,
      if (surahsReadIds != null) 'surahs_read_ids': surahsReadIds,
      if (surahsListenedIds != null) 'surahs_listened_ids': surahsListenedIds,
      if (azkarRecited != null) 'azkar_recited': azkarRecited,
      if (duasRecited != null) 'duas_recited': duasRecited,
      if (readingTime != null) 'reading_time': readingTime,
      if (listeningMinutes != null) 'listening_minutes': listeningMinutes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserDailyProgressTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? userId,
      Value<DateTime>? day,
      Value<int>? totalHassanat,
      Value<int>? dailyChallengesCompleted,
      Value<List<int>>? completedChallengesIds,
      Value<Map<String, List<int>>>? ayahsRead,
      Value<List<int>>? surahsReadIds,
      Value<List<int>>? surahsListenedIds,
      Value<int>? azkarRecited,
      Value<int>? duasRecited,
      Value<double>? readingTime,
      Value<double>? listeningMinutes,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return UserDailyProgressTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      day: day ?? this.day,
      totalHassanat: totalHassanat ?? this.totalHassanat,
      dailyChallengesCompleted:
          dailyChallengesCompleted ?? this.dailyChallengesCompleted,
      completedChallengesIds:
          completedChallengesIds ?? this.completedChallengesIds,
      ayahsRead: ayahsRead ?? this.ayahsRead,
      surahsReadIds: surahsReadIds ?? this.surahsReadIds,
      surahsListenedIds: surahsListenedIds ?? this.surahsListenedIds,
      azkarRecited: azkarRecited ?? this.azkarRecited,
      duasRecited: duasRecited ?? this.duasRecited,
      readingTime: readingTime ?? this.readingTime,
      listeningMinutes: listeningMinutes ?? this.listeningMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (totalHassanat.present) {
      map['total_hassanat'] = Variable<int>(totalHassanat.value);
    }
    if (dailyChallengesCompleted.present) {
      map['daily_challenges_completed'] =
          Variable<int>(dailyChallengesCompleted.value);
    }
    if (completedChallengesIds.present) {
      map['completed_challenges_ids'] = Variable<String>(
          $UserDailyProgressTableTable.$convertercompletedChallengesIds
              .toSql(completedChallengesIds.value));
    }
    if (ayahsRead.present) {
      map['ayahs_read'] = Variable<String>($UserDailyProgressTableTable
          .$converterayahsRead
          .toSql(ayahsRead.value));
    }
    if (surahsReadIds.present) {
      map['surahs_read_ids'] = Variable<String>($UserDailyProgressTableTable
          .$convertersurahsReadIds
          .toSql(surahsReadIds.value));
    }
    if (surahsListenedIds.present) {
      map['surahs_listened_ids'] = Variable<String>($UserDailyProgressTableTable
          .$convertersurahsListenedIds
          .toSql(surahsListenedIds.value));
    }
    if (azkarRecited.present) {
      map['azkar_recited'] = Variable<int>(azkarRecited.value);
    }
    if (duasRecited.present) {
      map['duas_recited'] = Variable<int>(duasRecited.value);
    }
    if (readingTime.present) {
      map['reading_time'] = Variable<double>(readingTime.value);
    }
    if (listeningMinutes.present) {
      map['listening_minutes'] = Variable<double>(listeningMinutes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserDailyProgressTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('day: $day, ')
          ..write('totalHassanat: $totalHassanat, ')
          ..write('dailyChallengesCompleted: $dailyChallengesCompleted, ')
          ..write('completedChallengesIds: $completedChallengesIds, ')
          ..write('ayahsRead: $ayahsRead, ')
          ..write('surahsReadIds: $surahsReadIds, ')
          ..write('surahsListenedIds: $surahsListenedIds, ')
          ..write('azkarRecited: $azkarRecited, ')
          ..write('duasRecited: $duasRecited, ')
          ..write('readingTime: $readingTime, ')
          ..write('listeningMinutes: $listeningMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $UserDailyChallengesTableTable extends UserDailyChallengesTable
    with TableInfo<$UserDailyChallengesTableTable, UserDailyChallengeEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserDailyChallengesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
      'day', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _challengeIdMeta =
      const VerificationMeta('challengeId');
  @override
  late final GeneratedColumn<int> challengeId = GeneratedColumn<int>(
      'challenge_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleEnMeta =
      const VerificationMeta('titleEn');
  @override
  late final GeneratedColumn<String> titleEn = GeneratedColumn<String>(
      'title_en', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleArMeta =
      const VerificationMeta('titleAr');
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
      'title_ar', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionEnMeta =
      const VerificationMeta('descriptionEn');
  @override
  late final GeneratedColumn<String> descriptionEn = GeneratedColumn<String>(
      'description_en', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _descriptionArMeta =
      const VerificationMeta('descriptionAr');
  @override
  late final GeneratedColumn<String> descriptionAr = GeneratedColumn<String>(
      'description_ar', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
      'icon', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('📖'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
      'target', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _progressMeta =
      const VerificationMeta('progress');
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
      'progress', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _rewardMeta = const VerificationMeta('reward');
  @override
  late final GeneratedColumn<int> reward = GeneratedColumn<int>(
      'reward', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        day,
        challengeId,
        titleEn,
        titleAr,
        descriptionEn,
        descriptionAr,
        icon,
        type,
        target,
        progress,
        reward,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_daily_challenges_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<UserDailyChallengeEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('challenge_id')) {
      context.handle(
          _challengeIdMeta,
          challengeId.isAcceptableOrUnknown(
              data['challenge_id']!, _challengeIdMeta));
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('title_en')) {
      context.handle(_titleEnMeta,
          titleEn.isAcceptableOrUnknown(data['title_en']!, _titleEnMeta));
    } else if (isInserting) {
      context.missing(_titleEnMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(_titleArMeta,
          titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta));
    } else if (isInserting) {
      context.missing(_titleArMeta);
    }
    if (data.containsKey('description_en')) {
      context.handle(
          _descriptionEnMeta,
          descriptionEn.isAcceptableOrUnknown(
              data['description_en']!, _descriptionEnMeta));
    }
    if (data.containsKey('description_ar')) {
      context.handle(
          _descriptionArMeta,
          descriptionAr.isAcceptableOrUnknown(
              data['description_ar']!, _descriptionArMeta));
    }
    if (data.containsKey('icon')) {
      context.handle(
          _iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('target')) {
      context.handle(_targetMeta,
          target.isAcceptableOrUnknown(data['target']!, _targetMeta));
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(_progressMeta,
          progress.isAcceptableOrUnknown(data['progress']!, _progressMeta));
    }
    if (data.containsKey('reward')) {
      context.handle(_rewardMeta,
          reward.isAcceptableOrUnknown(data['reward']!, _rewardMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {userId, day, challengeId},
      ];
  @override
  UserDailyChallengeEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserDailyChallengeEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}day'])!,
      challengeId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}challenge_id'])!,
      titleEn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title_en'])!,
      titleAr: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title_ar'])!,
      descriptionEn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description_en'])!,
      descriptionAr: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description_ar'])!,
      icon: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      target: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target'])!,
      progress: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}progress'])!,
      reward: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reward'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserDailyChallengesTableTable createAlias(String alias) {
    return $UserDailyChallengesTableTable(attachedDatabase, alias);
  }
}

class UserDailyChallengeEntry extends DataClass
    implements Insertable<UserDailyChallengeEntry> {
  final int id;
  final String userId;
  final DateTime day;
  final int challengeId;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;
  final String icon;
  final String type;
  final int target;
  final int progress;
  final int reward;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserDailyChallengeEntry(
      {required this.id,
      required this.userId,
      required this.day,
      required this.challengeId,
      required this.titleEn,
      required this.titleAr,
      required this.descriptionEn,
      required this.descriptionAr,
      required this.icon,
      required this.type,
      required this.target,
      required this.progress,
      required this.reward,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['day'] = Variable<DateTime>(day);
    map['challenge_id'] = Variable<int>(challengeId);
    map['title_en'] = Variable<String>(titleEn);
    map['title_ar'] = Variable<String>(titleAr);
    map['description_en'] = Variable<String>(descriptionEn);
    map['description_ar'] = Variable<String>(descriptionAr);
    map['icon'] = Variable<String>(icon);
    map['type'] = Variable<String>(type);
    map['target'] = Variable<int>(target);
    map['progress'] = Variable<int>(progress);
    map['reward'] = Variable<int>(reward);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserDailyChallengesTableCompanion toCompanion(bool nullToAbsent) {
    return UserDailyChallengesTableCompanion(
      id: Value(id),
      userId: Value(userId),
      day: Value(day),
      challengeId: Value(challengeId),
      titleEn: Value(titleEn),
      titleAr: Value(titleAr),
      descriptionEn: Value(descriptionEn),
      descriptionAr: Value(descriptionAr),
      icon: Value(icon),
      type: Value(type),
      target: Value(target),
      progress: Value(progress),
      reward: Value(reward),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserDailyChallengeEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserDailyChallengeEntry(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      day: serializer.fromJson<DateTime>(json['day']),
      challengeId: serializer.fromJson<int>(json['challengeId']),
      titleEn: serializer.fromJson<String>(json['titleEn']),
      titleAr: serializer.fromJson<String>(json['titleAr']),
      descriptionEn: serializer.fromJson<String>(json['descriptionEn']),
      descriptionAr: serializer.fromJson<String>(json['descriptionAr']),
      icon: serializer.fromJson<String>(json['icon']),
      type: serializer.fromJson<String>(json['type']),
      target: serializer.fromJson<int>(json['target']),
      progress: serializer.fromJson<int>(json['progress']),
      reward: serializer.fromJson<int>(json['reward']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'day': serializer.toJson<DateTime>(day),
      'challengeId': serializer.toJson<int>(challengeId),
      'titleEn': serializer.toJson<String>(titleEn),
      'titleAr': serializer.toJson<String>(titleAr),
      'descriptionEn': serializer.toJson<String>(descriptionEn),
      'descriptionAr': serializer.toJson<String>(descriptionAr),
      'icon': serializer.toJson<String>(icon),
      'type': serializer.toJson<String>(type),
      'target': serializer.toJson<int>(target),
      'progress': serializer.toJson<int>(progress),
      'reward': serializer.toJson<int>(reward),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserDailyChallengeEntry copyWith(
          {int? id,
          String? userId,
          DateTime? day,
          int? challengeId,
          String? titleEn,
          String? titleAr,
          String? descriptionEn,
          String? descriptionAr,
          String? icon,
          String? type,
          int? target,
          int? progress,
          int? reward,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      UserDailyChallengeEntry(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        day: day ?? this.day,
        challengeId: challengeId ?? this.challengeId,
        titleEn: titleEn ?? this.titleEn,
        titleAr: titleAr ?? this.titleAr,
        descriptionEn: descriptionEn ?? this.descriptionEn,
        descriptionAr: descriptionAr ?? this.descriptionAr,
        icon: icon ?? this.icon,
        type: type ?? this.type,
        target: target ?? this.target,
        progress: progress ?? this.progress,
        reward: reward ?? this.reward,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserDailyChallengeEntry copyWithCompanion(
      UserDailyChallengesTableCompanion data) {
    return UserDailyChallengeEntry(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      day: data.day.present ? data.day.value : this.day,
      challengeId:
          data.challengeId.present ? data.challengeId.value : this.challengeId,
      titleEn: data.titleEn.present ? data.titleEn.value : this.titleEn,
      titleAr: data.titleAr.present ? data.titleAr.value : this.titleAr,
      descriptionEn: data.descriptionEn.present
          ? data.descriptionEn.value
          : this.descriptionEn,
      descriptionAr: data.descriptionAr.present
          ? data.descriptionAr.value
          : this.descriptionAr,
      icon: data.icon.present ? data.icon.value : this.icon,
      type: data.type.present ? data.type.value : this.type,
      target: data.target.present ? data.target.value : this.target,
      progress: data.progress.present ? data.progress.value : this.progress,
      reward: data.reward.present ? data.reward.value : this.reward,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserDailyChallengeEntry(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('day: $day, ')
          ..write('challengeId: $challengeId, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleAr: $titleAr, ')
          ..write('descriptionEn: $descriptionEn, ')
          ..write('descriptionAr: $descriptionAr, ')
          ..write('icon: $icon, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('progress: $progress, ')
          ..write('reward: $reward, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      day,
      challengeId,
      titleEn,
      titleAr,
      descriptionEn,
      descriptionAr,
      icon,
      type,
      target,
      progress,
      reward,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserDailyChallengeEntry &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.day == this.day &&
          other.challengeId == this.challengeId &&
          other.titleEn == this.titleEn &&
          other.titleAr == this.titleAr &&
          other.descriptionEn == this.descriptionEn &&
          other.descriptionAr == this.descriptionAr &&
          other.icon == this.icon &&
          other.type == this.type &&
          other.target == this.target &&
          other.progress == this.progress &&
          other.reward == this.reward &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserDailyChallengesTableCompanion
    extends UpdateCompanion<UserDailyChallengeEntry> {
  final Value<int> id;
  final Value<String> userId;
  final Value<DateTime> day;
  final Value<int> challengeId;
  final Value<String> titleEn;
  final Value<String> titleAr;
  final Value<String> descriptionEn;
  final Value<String> descriptionAr;
  final Value<String> icon;
  final Value<String> type;
  final Value<int> target;
  final Value<int> progress;
  final Value<int> reward;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const UserDailyChallengesTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.day = const Value.absent(),
    this.challengeId = const Value.absent(),
    this.titleEn = const Value.absent(),
    this.titleAr = const Value.absent(),
    this.descriptionEn = const Value.absent(),
    this.descriptionAr = const Value.absent(),
    this.icon = const Value.absent(),
    this.type = const Value.absent(),
    this.target = const Value.absent(),
    this.progress = const Value.absent(),
    this.reward = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserDailyChallengesTableCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required DateTime day,
    required int challengeId,
    required String titleEn,
    required String titleAr,
    this.descriptionEn = const Value.absent(),
    this.descriptionAr = const Value.absent(),
    this.icon = const Value.absent(),
    required String type,
    required int target,
    this.progress = const Value.absent(),
    this.reward = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : userId = Value(userId),
        day = Value(day),
        challengeId = Value(challengeId),
        titleEn = Value(titleEn),
        titleAr = Value(titleAr),
        type = Value(type),
        target = Value(target);
  static Insertable<UserDailyChallengeEntry> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<DateTime>? day,
    Expression<int>? challengeId,
    Expression<String>? titleEn,
    Expression<String>? titleAr,
    Expression<String>? descriptionEn,
    Expression<String>? descriptionAr,
    Expression<String>? icon,
    Expression<String>? type,
    Expression<int>? target,
    Expression<int>? progress,
    Expression<int>? reward,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (day != null) 'day': day,
      if (challengeId != null) 'challenge_id': challengeId,
      if (titleEn != null) 'title_en': titleEn,
      if (titleAr != null) 'title_ar': titleAr,
      if (descriptionEn != null) 'description_en': descriptionEn,
      if (descriptionAr != null) 'description_ar': descriptionAr,
      if (icon != null) 'icon': icon,
      if (type != null) 'type': type,
      if (target != null) 'target': target,
      if (progress != null) 'progress': progress,
      if (reward != null) 'reward': reward,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserDailyChallengesTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? userId,
      Value<DateTime>? day,
      Value<int>? challengeId,
      Value<String>? titleEn,
      Value<String>? titleAr,
      Value<String>? descriptionEn,
      Value<String>? descriptionAr,
      Value<String>? icon,
      Value<String>? type,
      Value<int>? target,
      Value<int>? progress,
      Value<int>? reward,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return UserDailyChallengesTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      day: day ?? this.day,
      challengeId: challengeId ?? this.challengeId,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      reward: reward ?? this.reward,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (challengeId.present) {
      map['challenge_id'] = Variable<int>(challengeId.value);
    }
    if (titleEn.present) {
      map['title_en'] = Variable<String>(titleEn.value);
    }
    if (titleAr.present) {
      map['title_ar'] = Variable<String>(titleAr.value);
    }
    if (descriptionEn.present) {
      map['description_en'] = Variable<String>(descriptionEn.value);
    }
    if (descriptionAr.present) {
      map['description_ar'] = Variable<String>(descriptionAr.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (reward.present) {
      map['reward'] = Variable<int>(reward.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserDailyChallengesTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('day: $day, ')
          ..write('challengeId: $challengeId, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleAr: $titleAr, ')
          ..write('descriptionEn: $descriptionEn, ')
          ..write('descriptionAr: $descriptionAr, ')
          ..write('icon: $icon, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('progress: $progress, ')
          ..write('reward: $reward, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProgressTableTable userProgressTable =
      $UserProgressTableTable(this);
  late final $UserDailyProgressTableTable userDailyProgressTable =
      $UserDailyProgressTableTable(this);
  late final $UserDailyChallengesTableTable userDailyChallengesTable =
      $UserDailyChallengesTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [userProgressTable, userDailyProgressTable, userDailyChallengesTable];
}

typedef $$UserProgressTableTableCreateCompanionBuilder
    = UserProgressTableCompanion Function({
  required String userId,
  Value<int> totalHassanat,
  required Map<String, List<int>> ayahsRead,
  required List<int> surahsReadIds,
  required List<int> surahsListenedIds,
  Value<int> azkarRecited,
  Value<int> duasRecited,
  Value<double> readingTime,
  Value<double> listeningMinutes,
  Value<int> currentStreak,
  Value<int> bestStreak,
  required Map<String, dynamic> likedAyahs,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$UserProgressTableTableUpdateCompanionBuilder
    = UserProgressTableCompanion Function({
  Value<String> userId,
  Value<int> totalHassanat,
  Value<Map<String, List<int>>> ayahsRead,
  Value<List<int>> surahsReadIds,
  Value<List<int>> surahsListenedIds,
  Value<int> azkarRecited,
  Value<int> duasRecited,
  Value<double> readingTime,
  Value<double> listeningMinutes,
  Value<int> currentStreak,
  Value<int> bestStreak,
  Value<Map<String, dynamic>> likedAyahs,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UserProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserProgressTableTable> {
  $$UserProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalHassanat => $composableBuilder(
      column: $table.totalHassanat, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, List<int>>, Map<String, List<int>>,
          String>
      get ayahsRead => $composableBuilder(
          column: $table.ayahsRead,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
      get surahsReadIds => $composableBuilder(
          column: $table.surahsReadIds,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
      get surahsListenedIds => $composableBuilder(
          column: $table.surahsListenedIds,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get azkarRecited => $composableBuilder(
      column: $table.azkarRecited, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get duasRecited => $composableBuilder(
      column: $table.duasRecited, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get readingTime => $composableBuilder(
      column: $table.readingTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get listeningMinutes => $composableBuilder(
      column: $table.listeningMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentStreak => $composableBuilder(
      column: $table.currentStreak, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bestStreak => $composableBuilder(
      column: $table.bestStreak, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>,
          String>
      get likedAyahs => $composableBuilder(
          column: $table.likedAyahs,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProgressTableTable> {
  $$UserProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalHassanat => $composableBuilder(
      column: $table.totalHassanat,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ayahsRead => $composableBuilder(
      column: $table.ayahsRead, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get surahsReadIds => $composableBuilder(
      column: $table.surahsReadIds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get surahsListenedIds => $composableBuilder(
      column: $table.surahsListenedIds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get azkarRecited => $composableBuilder(
      column: $table.azkarRecited,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get duasRecited => $composableBuilder(
      column: $table.duasRecited, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get readingTime => $composableBuilder(
      column: $table.readingTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get listeningMinutes => $composableBuilder(
      column: $table.listeningMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentStreak => $composableBuilder(
      column: $table.currentStreak,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bestStreak => $composableBuilder(
      column: $table.bestStreak, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get likedAyahs => $composableBuilder(
      column: $table.likedAyahs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProgressTableTable> {
  $$UserProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get totalHassanat => $composableBuilder(
      column: $table.totalHassanat, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
      get ayahsRead => $composableBuilder(
          column: $table.ayahsRead, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsReadIds =>
      $composableBuilder(
          column: $table.surahsReadIds, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsListenedIds =>
      $composableBuilder(
          column: $table.surahsListenedIds, builder: (column) => column);

  GeneratedColumn<int> get azkarRecited => $composableBuilder(
      column: $table.azkarRecited, builder: (column) => column);

  GeneratedColumn<int> get duasRecited => $composableBuilder(
      column: $table.duasRecited, builder: (column) => column);

  GeneratedColumn<double> get readingTime => $composableBuilder(
      column: $table.readingTime, builder: (column) => column);

  GeneratedColumn<double> get listeningMinutes => $composableBuilder(
      column: $table.listeningMinutes, builder: (column) => column);

  GeneratedColumn<int> get currentStreak => $composableBuilder(
      column: $table.currentStreak, builder: (column) => column);

  GeneratedColumn<int> get bestStreak => $composableBuilder(
      column: $table.bestStreak, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
      get likedAyahs => $composableBuilder(
          column: $table.likedAyahs, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProgressTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserProgressTableTable,
    UserProgressEntry,
    $$UserProgressTableTableFilterComposer,
    $$UserProgressTableTableOrderingComposer,
    $$UserProgressTableTableAnnotationComposer,
    $$UserProgressTableTableCreateCompanionBuilder,
    $$UserProgressTableTableUpdateCompanionBuilder,
    (
      UserProgressEntry,
      BaseReferences<_$AppDatabase, $UserProgressTableTable, UserProgressEntry>
    ),
    UserProgressEntry,
    PrefetchHooks Function()> {
  $$UserProgressTableTableTableManager(
      _$AppDatabase db, $UserProgressTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProgressTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProgressTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<int> totalHassanat = const Value.absent(),
            Value<Map<String, List<int>>> ayahsRead = const Value.absent(),
            Value<List<int>> surahsReadIds = const Value.absent(),
            Value<List<int>> surahsListenedIds = const Value.absent(),
            Value<int> azkarRecited = const Value.absent(),
            Value<int> duasRecited = const Value.absent(),
            Value<double> readingTime = const Value.absent(),
            Value<double> listeningMinutes = const Value.absent(),
            Value<int> currentStreak = const Value.absent(),
            Value<int> bestStreak = const Value.absent(),
            Value<Map<String, dynamic>> likedAyahs = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProgressTableCompanion(
            userId: userId,
            totalHassanat: totalHassanat,
            ayahsRead: ayahsRead,
            surahsReadIds: surahsReadIds,
            surahsListenedIds: surahsListenedIds,
            azkarRecited: azkarRecited,
            duasRecited: duasRecited,
            readingTime: readingTime,
            listeningMinutes: listeningMinutes,
            currentStreak: currentStreak,
            bestStreak: bestStreak,
            likedAyahs: likedAyahs,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            Value<int> totalHassanat = const Value.absent(),
            required Map<String, List<int>> ayahsRead,
            required List<int> surahsReadIds,
            required List<int> surahsListenedIds,
            Value<int> azkarRecited = const Value.absent(),
            Value<int> duasRecited = const Value.absent(),
            Value<double> readingTime = const Value.absent(),
            Value<double> listeningMinutes = const Value.absent(),
            Value<int> currentStreak = const Value.absent(),
            Value<int> bestStreak = const Value.absent(),
            required Map<String, dynamic> likedAyahs,
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProgressTableCompanion.insert(
            userId: userId,
            totalHassanat: totalHassanat,
            ayahsRead: ayahsRead,
            surahsReadIds: surahsReadIds,
            surahsListenedIds: surahsListenedIds,
            azkarRecited: azkarRecited,
            duasRecited: duasRecited,
            readingTime: readingTime,
            listeningMinutes: listeningMinutes,
            currentStreak: currentStreak,
            bestStreak: bestStreak,
            likedAyahs: likedAyahs,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserProgressTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserProgressTableTable,
    UserProgressEntry,
    $$UserProgressTableTableFilterComposer,
    $$UserProgressTableTableOrderingComposer,
    $$UserProgressTableTableAnnotationComposer,
    $$UserProgressTableTableCreateCompanionBuilder,
    $$UserProgressTableTableUpdateCompanionBuilder,
    (
      UserProgressEntry,
      BaseReferences<_$AppDatabase, $UserProgressTableTable, UserProgressEntry>
    ),
    UserProgressEntry,
    PrefetchHooks Function()>;
typedef $$UserDailyProgressTableTableCreateCompanionBuilder
    = UserDailyProgressTableCompanion Function({
  Value<int> id,
  required String userId,
  required DateTime day,
  Value<int> totalHassanat,
  Value<int> dailyChallengesCompleted,
  required List<int> completedChallengesIds,
  required Map<String, List<int>> ayahsRead,
  required List<int> surahsReadIds,
  required List<int> surahsListenedIds,
  Value<int> azkarRecited,
  Value<int> duasRecited,
  Value<double> readingTime,
  Value<double> listeningMinutes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$UserDailyProgressTableTableUpdateCompanionBuilder
    = UserDailyProgressTableCompanion Function({
  Value<int> id,
  Value<String> userId,
  Value<DateTime> day,
  Value<int> totalHassanat,
  Value<int> dailyChallengesCompleted,
  Value<List<int>> completedChallengesIds,
  Value<Map<String, List<int>>> ayahsRead,
  Value<List<int>> surahsReadIds,
  Value<List<int>> surahsListenedIds,
  Value<int> azkarRecited,
  Value<int> duasRecited,
  Value<double> readingTime,
  Value<double> listeningMinutes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$UserDailyProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserDailyProgressTableTable> {
  $$UserDailyProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalHassanat => $composableBuilder(
      column: $table.totalHassanat, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyChallengesCompleted => $composableBuilder(
      column: $table.dailyChallengesCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
      get completedChallengesIds => $composableBuilder(
          column: $table.completedChallengesIds,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Map<String, List<int>>, Map<String, List<int>>,
          String>
      get ayahsRead => $composableBuilder(
          column: $table.ayahsRead,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
      get surahsReadIds => $composableBuilder(
          column: $table.surahsReadIds,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
      get surahsListenedIds => $composableBuilder(
          column: $table.surahsListenedIds,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get azkarRecited => $composableBuilder(
      column: $table.azkarRecited, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get duasRecited => $composableBuilder(
      column: $table.duasRecited, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get readingTime => $composableBuilder(
      column: $table.readingTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get listeningMinutes => $composableBuilder(
      column: $table.listeningMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserDailyProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserDailyProgressTableTable> {
  $$UserDailyProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalHassanat => $composableBuilder(
      column: $table.totalHassanat,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyChallengesCompleted => $composableBuilder(
      column: $table.dailyChallengesCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get completedChallengesIds => $composableBuilder(
      column: $table.completedChallengesIds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ayahsRead => $composableBuilder(
      column: $table.ayahsRead, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get surahsReadIds => $composableBuilder(
      column: $table.surahsReadIds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get surahsListenedIds => $composableBuilder(
      column: $table.surahsListenedIds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get azkarRecited => $composableBuilder(
      column: $table.azkarRecited,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get duasRecited => $composableBuilder(
      column: $table.duasRecited, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get readingTime => $composableBuilder(
      column: $table.readingTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get listeningMinutes => $composableBuilder(
      column: $table.listeningMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserDailyProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserDailyProgressTableTable> {
  $$UserDailyProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get totalHassanat => $composableBuilder(
      column: $table.totalHassanat, builder: (column) => column);

  GeneratedColumn<int> get dailyChallengesCompleted => $composableBuilder(
      column: $table.dailyChallengesCompleted, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String>
      get completedChallengesIds => $composableBuilder(
          column: $table.completedChallengesIds, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
      get ayahsRead => $composableBuilder(
          column: $table.ayahsRead, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsReadIds =>
      $composableBuilder(
          column: $table.surahsReadIds, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsListenedIds =>
      $composableBuilder(
          column: $table.surahsListenedIds, builder: (column) => column);

  GeneratedColumn<int> get azkarRecited => $composableBuilder(
      column: $table.azkarRecited, builder: (column) => column);

  GeneratedColumn<int> get duasRecited => $composableBuilder(
      column: $table.duasRecited, builder: (column) => column);

  GeneratedColumn<double> get readingTime => $composableBuilder(
      column: $table.readingTime, builder: (column) => column);

  GeneratedColumn<double> get listeningMinutes => $composableBuilder(
      column: $table.listeningMinutes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserDailyProgressTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserDailyProgressTableTable,
    UserDailyProgressEntry,
    $$UserDailyProgressTableTableFilterComposer,
    $$UserDailyProgressTableTableOrderingComposer,
    $$UserDailyProgressTableTableAnnotationComposer,
    $$UserDailyProgressTableTableCreateCompanionBuilder,
    $$UserDailyProgressTableTableUpdateCompanionBuilder,
    (
      UserDailyProgressEntry,
      BaseReferences<_$AppDatabase, $UserDailyProgressTableTable,
          UserDailyProgressEntry>
    ),
    UserDailyProgressEntry,
    PrefetchHooks Function()> {
  $$UserDailyProgressTableTableTableManager(
      _$AppDatabase db, $UserDailyProgressTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserDailyProgressTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$UserDailyProgressTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserDailyProgressTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<DateTime> day = const Value.absent(),
            Value<int> totalHassanat = const Value.absent(),
            Value<int> dailyChallengesCompleted = const Value.absent(),
            Value<List<int>> completedChallengesIds = const Value.absent(),
            Value<Map<String, List<int>>> ayahsRead = const Value.absent(),
            Value<List<int>> surahsReadIds = const Value.absent(),
            Value<List<int>> surahsListenedIds = const Value.absent(),
            Value<int> azkarRecited = const Value.absent(),
            Value<int> duasRecited = const Value.absent(),
            Value<double> readingTime = const Value.absent(),
            Value<double> listeningMinutes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              UserDailyProgressTableCompanion(
            id: id,
            userId: userId,
            day: day,
            totalHassanat: totalHassanat,
            dailyChallengesCompleted: dailyChallengesCompleted,
            completedChallengesIds: completedChallengesIds,
            ayahsRead: ayahsRead,
            surahsReadIds: surahsReadIds,
            surahsListenedIds: surahsListenedIds,
            azkarRecited: azkarRecited,
            duasRecited: duasRecited,
            readingTime: readingTime,
            listeningMinutes: listeningMinutes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String userId,
            required DateTime day,
            Value<int> totalHassanat = const Value.absent(),
            Value<int> dailyChallengesCompleted = const Value.absent(),
            required List<int> completedChallengesIds,
            required Map<String, List<int>> ayahsRead,
            required List<int> surahsReadIds,
            required List<int> surahsListenedIds,
            Value<int> azkarRecited = const Value.absent(),
            Value<int> duasRecited = const Value.absent(),
            Value<double> readingTime = const Value.absent(),
            Value<double> listeningMinutes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              UserDailyProgressTableCompanion.insert(
            id: id,
            userId: userId,
            day: day,
            totalHassanat: totalHassanat,
            dailyChallengesCompleted: dailyChallengesCompleted,
            completedChallengesIds: completedChallengesIds,
            ayahsRead: ayahsRead,
            surahsReadIds: surahsReadIds,
            surahsListenedIds: surahsListenedIds,
            azkarRecited: azkarRecited,
            duasRecited: duasRecited,
            readingTime: readingTime,
            listeningMinutes: listeningMinutes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserDailyProgressTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $UserDailyProgressTableTable,
        UserDailyProgressEntry,
        $$UserDailyProgressTableTableFilterComposer,
        $$UserDailyProgressTableTableOrderingComposer,
        $$UserDailyProgressTableTableAnnotationComposer,
        $$UserDailyProgressTableTableCreateCompanionBuilder,
        $$UserDailyProgressTableTableUpdateCompanionBuilder,
        (
          UserDailyProgressEntry,
          BaseReferences<_$AppDatabase, $UserDailyProgressTableTable,
              UserDailyProgressEntry>
        ),
        UserDailyProgressEntry,
        PrefetchHooks Function()>;
typedef $$UserDailyChallengesTableTableCreateCompanionBuilder
    = UserDailyChallengesTableCompanion Function({
  Value<int> id,
  required String userId,
  required DateTime day,
  required int challengeId,
  required String titleEn,
  required String titleAr,
  Value<String> descriptionEn,
  Value<String> descriptionAr,
  Value<String> icon,
  required String type,
  required int target,
  Value<int> progress,
  Value<int> reward,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$UserDailyChallengesTableTableUpdateCompanionBuilder
    = UserDailyChallengesTableCompanion Function({
  Value<int> id,
  Value<String> userId,
  Value<DateTime> day,
  Value<int> challengeId,
  Value<String> titleEn,
  Value<String> titleAr,
  Value<String> descriptionEn,
  Value<String> descriptionAr,
  Value<String> icon,
  Value<String> type,
  Value<int> target,
  Value<int> progress,
  Value<int> reward,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$UserDailyChallengesTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserDailyChallengesTableTable> {
  $$UserDailyChallengesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get challengeId => $composableBuilder(
      column: $table.challengeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleEn => $composableBuilder(
      column: $table.titleEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleAr => $composableBuilder(
      column: $table.titleAr, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descriptionEn => $composableBuilder(
      column: $table.descriptionEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descriptionAr => $composableBuilder(
      column: $table.descriptionAr, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get target => $composableBuilder(
      column: $table.target, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get progress => $composableBuilder(
      column: $table.progress, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reward => $composableBuilder(
      column: $table.reward, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserDailyChallengesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserDailyChallengesTableTable> {
  $$UserDailyChallengesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get challengeId => $composableBuilder(
      column: $table.challengeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleEn => $composableBuilder(
      column: $table.titleEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleAr => $composableBuilder(
      column: $table.titleAr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descriptionEn => $composableBuilder(
      column: $table.descriptionEn,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descriptionAr => $composableBuilder(
      column: $table.descriptionAr,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get target => $composableBuilder(
      column: $table.target, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get progress => $composableBuilder(
      column: $table.progress, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reward => $composableBuilder(
      column: $table.reward, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserDailyChallengesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserDailyChallengesTableTable> {
  $$UserDailyChallengesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get challengeId => $composableBuilder(
      column: $table.challengeId, builder: (column) => column);

  GeneratedColumn<String> get titleEn =>
      $composableBuilder(column: $table.titleEn, builder: (column) => column);

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<String> get descriptionEn => $composableBuilder(
      column: $table.descriptionEn, builder: (column) => column);

  GeneratedColumn<String> get descriptionAr => $composableBuilder(
      column: $table.descriptionAr, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get reward =>
      $composableBuilder(column: $table.reward, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserDailyChallengesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserDailyChallengesTableTable,
    UserDailyChallengeEntry,
    $$UserDailyChallengesTableTableFilterComposer,
    $$UserDailyChallengesTableTableOrderingComposer,
    $$UserDailyChallengesTableTableAnnotationComposer,
    $$UserDailyChallengesTableTableCreateCompanionBuilder,
    $$UserDailyChallengesTableTableUpdateCompanionBuilder,
    (
      UserDailyChallengeEntry,
      BaseReferences<_$AppDatabase, $UserDailyChallengesTableTable,
          UserDailyChallengeEntry>
    ),
    UserDailyChallengeEntry,
    PrefetchHooks Function()> {
  $$UserDailyChallengesTableTableTableManager(
      _$AppDatabase db, $UserDailyChallengesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserDailyChallengesTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$UserDailyChallengesTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserDailyChallengesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<DateTime> day = const Value.absent(),
            Value<int> challengeId = const Value.absent(),
            Value<String> titleEn = const Value.absent(),
            Value<String> titleAr = const Value.absent(),
            Value<String> descriptionEn = const Value.absent(),
            Value<String> descriptionAr = const Value.absent(),
            Value<String> icon = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<int> target = const Value.absent(),
            Value<int> progress = const Value.absent(),
            Value<int> reward = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              UserDailyChallengesTableCompanion(
            id: id,
            userId: userId,
            day: day,
            challengeId: challengeId,
            titleEn: titleEn,
            titleAr: titleAr,
            descriptionEn: descriptionEn,
            descriptionAr: descriptionAr,
            icon: icon,
            type: type,
            target: target,
            progress: progress,
            reward: reward,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String userId,
            required DateTime day,
            required int challengeId,
            required String titleEn,
            required String titleAr,
            Value<String> descriptionEn = const Value.absent(),
            Value<String> descriptionAr = const Value.absent(),
            Value<String> icon = const Value.absent(),
            required String type,
            required int target,
            Value<int> progress = const Value.absent(),
            Value<int> reward = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              UserDailyChallengesTableCompanion.insert(
            id: id,
            userId: userId,
            day: day,
            challengeId: challengeId,
            titleEn: titleEn,
            titleAr: titleAr,
            descriptionEn: descriptionEn,
            descriptionAr: descriptionAr,
            icon: icon,
            type: type,
            target: target,
            progress: progress,
            reward: reward,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserDailyChallengesTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $UserDailyChallengesTableTable,
        UserDailyChallengeEntry,
        $$UserDailyChallengesTableTableFilterComposer,
        $$UserDailyChallengesTableTableOrderingComposer,
        $$UserDailyChallengesTableTableAnnotationComposer,
        $$UserDailyChallengesTableTableCreateCompanionBuilder,
        $$UserDailyChallengesTableTableUpdateCompanionBuilder,
        (
          UserDailyChallengeEntry,
          BaseReferences<_$AppDatabase, $UserDailyChallengesTableTable,
              UserDailyChallengeEntry>
        ),
        UserDailyChallengeEntry,
        PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProgressTableTableTableManager get userProgressTable =>
      $$UserProgressTableTableTableManager(_db, _db.userProgressTable);
  $$UserDailyProgressTableTableTableManager get userDailyProgressTable =>
      $$UserDailyProgressTableTableTableManager(
          _db, _db.userDailyProgressTable);
  $$UserDailyChallengesTableTableTableManager get userDailyChallengesTable =>
      $$UserDailyChallengesTableTableTableManager(
          _db, _db.userDailyChallengesTable);
}
