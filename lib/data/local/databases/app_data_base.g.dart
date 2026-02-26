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
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalHassanatMeta = const VerificationMeta(
    'totalHassanat',
  );
  @override
  late final GeneratedColumn<int> totalHassanat = GeneratedColumn<int>(
    'total_hassanat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ayahsReadMeta = const VerificationMeta(
    'ayahsRead',
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  ayahsRead =
      GeneratedColumn<String>(
        'ayahs_read',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, List<int>>>(
        $UserProgressTableTable.$converterayahsRead,
      );
  static const VerificationMeta _surahsReadIdsMeta = const VerificationMeta(
    'surahsReadIds',
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> surahsReadIds =
      GeneratedColumn<String>(
        'surahs_read_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>(
        $UserProgressTableTable.$convertersurahsReadIds,
      );
  static const VerificationMeta _surahsListenedIdsMeta = const VerificationMeta(
    'surahsListenedIds',
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  surahsListenedIds =
      GeneratedColumn<String>(
        'surahs_listened_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>(
        $UserProgressTableTable.$convertersurahsListenedIds,
      );
  static const VerificationMeta _surahsListenedMeta = const VerificationMeta(
    'surahsListened',
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  surahsListened =
      GeneratedColumn<String>(
        'surahs_listened',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      ).withConverter<Map<String, List<int>>>(
        $UserProgressTableTable.$convertersurahsListened,
      );
  static const VerificationMeta _duasAndAzkarMeta = const VerificationMeta(
    'duasAndAzkar',
  );
  @override
  late final GeneratedColumn<int> duasAndAzkar = GeneratedColumn<int>(
    'duas_and_azkar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ahadithReadMeta = const VerificationMeta(
    'ahadithRead',
  );
  @override
  late final GeneratedColumn<int> ahadithRead = GeneratedColumn<int>(
    'ahadith_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _readHadithsMapMeta = const VerificationMeta(
    'readHadithsMap',
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  readHadithsMap =
      GeneratedColumn<String>(
        'read_hadiths_map',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      ).withConverter<Map<String, dynamic>>(
        $UserProgressTableTable.$converterreadHadithsMap,
      );
  static const VerificationMeta _readingTimeMeta = const VerificationMeta(
    'readingTime',
  );
  @override
  late final GeneratedColumn<double> readingTime = GeneratedColumn<double>(
    'reading_time',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _listeningMinutesMeta = const VerificationMeta(
    'listeningMinutes',
  );
  @override
  late final GeneratedColumn<double> listeningMinutes = GeneratedColumn<double>(
    'listening_minutes',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _currentStreakMeta = const VerificationMeta(
    'currentStreak',
  );
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
    'current_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bestStreakMeta = const VerificationMeta(
    'bestStreak',
  );
  @override
  late final GeneratedColumn<int> bestStreak = GeneratedColumn<int>(
    'best_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _likedAyahsMeta = const VerificationMeta(
    'likedAyahs',
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  likedAyahs =
      GeneratedColumn<String>(
        'liked_ayahs',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, dynamic>>(
        $UserProgressTableTable.$converterlikedAyahs,
      );
  static const VerificationMeta _totalSurahsReadMeta = const VerificationMeta(
    'totalSurahsRead',
  );
  @override
  late final GeneratedColumn<int> totalSurahsRead = GeneratedColumn<int>(
    'total_surahs_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uniqueSurahsReadMeta = const VerificationMeta(
    'uniqueSurahsRead',
  );
  @override
  late final GeneratedColumn<int> uniqueSurahsRead = GeneratedColumn<int>(
    'unique_surahs_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalAyahsReadMeta = const VerificationMeta(
    'totalAyahsRead',
  );
  @override
  late final GeneratedColumn<int> totalAyahsRead = GeneratedColumn<int>(
    'total_ayahs_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalReadingMinutesMeta =
      const VerificationMeta('totalReadingMinutes');
  @override
  late final GeneratedColumn<int> totalReadingMinutes = GeneratedColumn<int>(
    'total_reading_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalDhikrMeta = const VerificationMeta(
    'totalDhikr',
  );
  @override
  late final GeneratedColumn<int> totalDhikr = GeneratedColumn<int>(
    'total_dhikr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalDuasMeta = const VerificationMeta(
    'totalDuas',
  );
  @override
  late final GeneratedColumn<int> totalDuas = GeneratedColumn<int>(
    'total_duas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _challengesCompletedMeta =
      const VerificationMeta('challengesCompleted');
  @override
  late final GeneratedColumn<int> challengesCompleted = GeneratedColumn<int>(
    'challenges_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _longestStreakMeta = const VerificationMeta(
    'longestStreak',
  );
  @override
  late final GeneratedColumn<int> longestStreak = GeneratedColumn<int>(
    'longest_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastActivityDateMeta = const VerificationMeta(
    'lastActivityDate',
  );
  @override
  late final GeneratedColumn<int> lastActivityDate = GeneratedColumn<int>(
    'last_activity_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeBasedActionsMeta = const VerificationMeta(
    'timeBasedActions',
  );
  @override
  late final GeneratedColumn<String> timeBasedActions = GeneratedColumn<String>(
    'time_based_actions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    totalHassanat,
    ayahsRead,
    surahsReadIds,
    surahsListenedIds,
    surahsListened,
    duasAndAzkar,
    ahadithRead,
    readHadithsMap,
    readingTime,
    listeningMinutes,
    currentStreak,
    bestStreak,
    likedAyahs,
    totalSurahsRead,
    uniqueSurahsRead,
    totalAyahsRead,
    totalReadingMinutes,
    totalDhikr,
    totalDuas,
    challengesCompleted,
    longestStreak,
    lastActivityDate,
    timeBasedActions,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_progress_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProgressEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('total_hassanat')) {
      context.handle(
        _totalHassanatMeta,
        totalHassanat.isAcceptableOrUnknown(
          data['total_hassanat']!,
          _totalHassanatMeta,
        ),
      );
    }
    context.handle(_ayahsReadMeta, const VerificationResult.success());
    context.handle(_surahsReadIdsMeta, const VerificationResult.success());
    context.handle(_surahsListenedIdsMeta, const VerificationResult.success());
    context.handle(_surahsListenedMeta, const VerificationResult.success());
    if (data.containsKey('duas_and_azkar')) {
      context.handle(
        _duasAndAzkarMeta,
        duasAndAzkar.isAcceptableOrUnknown(
          data['duas_and_azkar']!,
          _duasAndAzkarMeta,
        ),
      );
    }
    if (data.containsKey('ahadith_read')) {
      context.handle(
        _ahadithReadMeta,
        ahadithRead.isAcceptableOrUnknown(
          data['ahadith_read']!,
          _ahadithReadMeta,
        ),
      );
    }
    context.handle(_readHadithsMapMeta, const VerificationResult.success());
    if (data.containsKey('reading_time')) {
      context.handle(
        _readingTimeMeta,
        readingTime.isAcceptableOrUnknown(
          data['reading_time']!,
          _readingTimeMeta,
        ),
      );
    }
    if (data.containsKey('listening_minutes')) {
      context.handle(
        _listeningMinutesMeta,
        listeningMinutes.isAcceptableOrUnknown(
          data['listening_minutes']!,
          _listeningMinutesMeta,
        ),
      );
    }
    if (data.containsKey('current_streak')) {
      context.handle(
        _currentStreakMeta,
        currentStreak.isAcceptableOrUnknown(
          data['current_streak']!,
          _currentStreakMeta,
        ),
      );
    }
    if (data.containsKey('best_streak')) {
      context.handle(
        _bestStreakMeta,
        bestStreak.isAcceptableOrUnknown(data['best_streak']!, _bestStreakMeta),
      );
    }
    context.handle(_likedAyahsMeta, const VerificationResult.success());
    if (data.containsKey('total_surahs_read')) {
      context.handle(
        _totalSurahsReadMeta,
        totalSurahsRead.isAcceptableOrUnknown(
          data['total_surahs_read']!,
          _totalSurahsReadMeta,
        ),
      );
    }
    if (data.containsKey('unique_surahs_read')) {
      context.handle(
        _uniqueSurahsReadMeta,
        uniqueSurahsRead.isAcceptableOrUnknown(
          data['unique_surahs_read']!,
          _uniqueSurahsReadMeta,
        ),
      );
    }
    if (data.containsKey('total_ayahs_read')) {
      context.handle(
        _totalAyahsReadMeta,
        totalAyahsRead.isAcceptableOrUnknown(
          data['total_ayahs_read']!,
          _totalAyahsReadMeta,
        ),
      );
    }
    if (data.containsKey('total_reading_minutes')) {
      context.handle(
        _totalReadingMinutesMeta,
        totalReadingMinutes.isAcceptableOrUnknown(
          data['total_reading_minutes']!,
          _totalReadingMinutesMeta,
        ),
      );
    }
    if (data.containsKey('total_dhikr')) {
      context.handle(
        _totalDhikrMeta,
        totalDhikr.isAcceptableOrUnknown(data['total_dhikr']!, _totalDhikrMeta),
      );
    }
    if (data.containsKey('total_duas')) {
      context.handle(
        _totalDuasMeta,
        totalDuas.isAcceptableOrUnknown(data['total_duas']!, _totalDuasMeta),
      );
    }
    if (data.containsKey('challenges_completed')) {
      context.handle(
        _challengesCompletedMeta,
        challengesCompleted.isAcceptableOrUnknown(
          data['challenges_completed']!,
          _challengesCompletedMeta,
        ),
      );
    }
    if (data.containsKey('longest_streak')) {
      context.handle(
        _longestStreakMeta,
        longestStreak.isAcceptableOrUnknown(
          data['longest_streak']!,
          _longestStreakMeta,
        ),
      );
    }
    if (data.containsKey('last_activity_date')) {
      context.handle(
        _lastActivityDateMeta,
        lastActivityDate.isAcceptableOrUnknown(
          data['last_activity_date']!,
          _lastActivityDateMeta,
        ),
      );
    }
    if (data.containsKey('time_based_actions')) {
      context.handle(
        _timeBasedActionsMeta,
        timeBasedActions.isAcceptableOrUnknown(
          data['time_based_actions']!,
          _timeBasedActionsMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserProgressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProgressEntry(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      totalHassanat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_hassanat'],
      )!,
      ayahsRead: $UserProgressTableTable.$converterayahsRead.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ayahs_read'],
        )!,
      ),
      surahsReadIds: $UserProgressTableTable.$convertersurahsReadIds.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}surahs_read_ids'],
        )!,
      ),
      surahsListenedIds: $UserProgressTableTable.$convertersurahsListenedIds
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}surahs_listened_ids'],
            )!,
          ),
      surahsListened: $UserProgressTableTable.$convertersurahsListened.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}surahs_listened'],
        )!,
      ),
      duasAndAzkar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duas_and_azkar'],
      )!,
      ahadithRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ahadith_read'],
      )!,
      readHadithsMap: $UserProgressTableTable.$converterreadHadithsMap.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}read_hadiths_map'],
        )!,
      ),
      readingTime: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reading_time'],
      )!,
      listeningMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}listening_minutes'],
      )!,
      currentStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak'],
      )!,
      bestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_streak'],
      )!,
      likedAyahs: $UserProgressTableTable.$converterlikedAyahs.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}liked_ayahs'],
        )!,
      ),
      totalSurahsRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_surahs_read'],
      )!,
      uniqueSurahsRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unique_surahs_read'],
      )!,
      totalAyahsRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ayahs_read'],
      )!,
      totalReadingMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_reading_minutes'],
      )!,
      totalDhikr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_dhikr'],
      )!,
      totalDuas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_duas'],
      )!,
      challengesCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenges_completed'],
      )!,
      longestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}longest_streak'],
      )!,
      lastActivityDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_activity_date'],
      ),
      timeBasedActions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_based_actions'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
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
  static TypeConverter<Map<String, List<int>>, String>
  $convertersurahsListened = const JsonMapConverter();
  static TypeConverter<Map<String, dynamic>, String> $converterreadHadithsMap =
      const JsonConverter();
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

  /// Map of reciterName -> list of surah IDs listened
  /// Example: {"Al-Minshawi": [1, 2, 3], "Al-Husary": [1, 5]}
  final Map<String, List<int>> surahsListened;
  final int duasAndAzkar;
  final int ahadithRead;

  /// Map of hadithId -> timestamp (ISO string) to track which specific hadiths have been read
  /// Structure: {"bukhari_1": "2025-01-30T10:00:00Z", "muslim_42": "2025-01-29T14:30:00Z"}
  /// This is more scalable than creating a row per hadith and allows O(1) lookup
  final Map<String, dynamic> readHadithsMap;
  final double readingTime;
  final double listeningMinutes;
  final int currentStreak;
  final int bestStreak;
  final Map<String, dynamic> likedAyahs;
  final int totalSurahsRead;
  final int uniqueSurahsRead;
  final int totalAyahsRead;
  final int totalReadingMinutes;
  final int totalDhikr;
  final int totalDuas;
  final int challengesCompleted;
  final int longestStreak;
  final int? lastActivityDate;
  final String timeBasedActions;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserProgressEntry({
    required this.userId,
    required this.totalHassanat,
    required this.ayahsRead,
    required this.surahsReadIds,
    required this.surahsListenedIds,
    required this.surahsListened,
    required this.duasAndAzkar,
    required this.ahadithRead,
    required this.readHadithsMap,
    required this.readingTime,
    required this.listeningMinutes,
    required this.currentStreak,
    required this.bestStreak,
    required this.likedAyahs,
    required this.totalSurahsRead,
    required this.uniqueSurahsRead,
    required this.totalAyahsRead,
    required this.totalReadingMinutes,
    required this.totalDhikr,
    required this.totalDuas,
    required this.challengesCompleted,
    required this.longestStreak,
    this.lastActivityDate,
    required this.timeBasedActions,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['total_hassanat'] = Variable<int>(totalHassanat);
    {
      map['ayahs_read'] = Variable<String>(
        $UserProgressTableTable.$converterayahsRead.toSql(ayahsRead),
      );
    }
    {
      map['surahs_read_ids'] = Variable<String>(
        $UserProgressTableTable.$convertersurahsReadIds.toSql(surahsReadIds),
      );
    }
    {
      map['surahs_listened_ids'] = Variable<String>(
        $UserProgressTableTable.$convertersurahsListenedIds.toSql(
          surahsListenedIds,
        ),
      );
    }
    {
      map['surahs_listened'] = Variable<String>(
        $UserProgressTableTable.$convertersurahsListened.toSql(surahsListened),
      );
    }
    map['duas_and_azkar'] = Variable<int>(duasAndAzkar);
    map['ahadith_read'] = Variable<int>(ahadithRead);
    {
      map['read_hadiths_map'] = Variable<String>(
        $UserProgressTableTable.$converterreadHadithsMap.toSql(readHadithsMap),
      );
    }
    map['reading_time'] = Variable<double>(readingTime);
    map['listening_minutes'] = Variable<double>(listeningMinutes);
    map['current_streak'] = Variable<int>(currentStreak);
    map['best_streak'] = Variable<int>(bestStreak);
    {
      map['liked_ayahs'] = Variable<String>(
        $UserProgressTableTable.$converterlikedAyahs.toSql(likedAyahs),
      );
    }
    map['total_surahs_read'] = Variable<int>(totalSurahsRead);
    map['unique_surahs_read'] = Variable<int>(uniqueSurahsRead);
    map['total_ayahs_read'] = Variable<int>(totalAyahsRead);
    map['total_reading_minutes'] = Variable<int>(totalReadingMinutes);
    map['total_dhikr'] = Variable<int>(totalDhikr);
    map['total_duas'] = Variable<int>(totalDuas);
    map['challenges_completed'] = Variable<int>(challengesCompleted);
    map['longest_streak'] = Variable<int>(longestStreak);
    if (!nullToAbsent || lastActivityDate != null) {
      map['last_activity_date'] = Variable<int>(lastActivityDate);
    }
    map['time_based_actions'] = Variable<String>(timeBasedActions);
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
      surahsListened: Value(surahsListened),
      duasAndAzkar: Value(duasAndAzkar),
      ahadithRead: Value(ahadithRead),
      readHadithsMap: Value(readHadithsMap),
      readingTime: Value(readingTime),
      listeningMinutes: Value(listeningMinutes),
      currentStreak: Value(currentStreak),
      bestStreak: Value(bestStreak),
      likedAyahs: Value(likedAyahs),
      totalSurahsRead: Value(totalSurahsRead),
      uniqueSurahsRead: Value(uniqueSurahsRead),
      totalAyahsRead: Value(totalAyahsRead),
      totalReadingMinutes: Value(totalReadingMinutes),
      totalDhikr: Value(totalDhikr),
      totalDuas: Value(totalDuas),
      challengesCompleted: Value(challengesCompleted),
      longestStreak: Value(longestStreak),
      lastActivityDate: lastActivityDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActivityDate),
      timeBasedActions: Value(timeBasedActions),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProgressEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProgressEntry(
      userId: serializer.fromJson<String>(json['userId']),
      totalHassanat: serializer.fromJson<int>(json['totalHassanat']),
      ayahsRead: serializer.fromJson<Map<String, List<int>>>(json['ayahsRead']),
      surahsReadIds: serializer.fromJson<List<int>>(json['surahsReadIds']),
      surahsListenedIds: serializer.fromJson<List<int>>(
        json['surahsListenedIds'],
      ),
      surahsListened: serializer.fromJson<Map<String, List<int>>>(
        json['surahsListened'],
      ),
      duasAndAzkar: serializer.fromJson<int>(json['duasAndAzkar']),
      ahadithRead: serializer.fromJson<int>(json['ahadithRead']),
      readHadithsMap: serializer.fromJson<Map<String, dynamic>>(
        json['readHadithsMap'],
      ),
      readingTime: serializer.fromJson<double>(json['readingTime']),
      listeningMinutes: serializer.fromJson<double>(json['listeningMinutes']),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      bestStreak: serializer.fromJson<int>(json['bestStreak']),
      likedAyahs: serializer.fromJson<Map<String, dynamic>>(json['likedAyahs']),
      totalSurahsRead: serializer.fromJson<int>(json['totalSurahsRead']),
      uniqueSurahsRead: serializer.fromJson<int>(json['uniqueSurahsRead']),
      totalAyahsRead: serializer.fromJson<int>(json['totalAyahsRead']),
      totalReadingMinutes: serializer.fromJson<int>(
        json['totalReadingMinutes'],
      ),
      totalDhikr: serializer.fromJson<int>(json['totalDhikr']),
      totalDuas: serializer.fromJson<int>(json['totalDuas']),
      challengesCompleted: serializer.fromJson<int>(
        json['challengesCompleted'],
      ),
      longestStreak: serializer.fromJson<int>(json['longestStreak']),
      lastActivityDate: serializer.fromJson<int?>(json['lastActivityDate']),
      timeBasedActions: serializer.fromJson<String>(json['timeBasedActions']),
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
      'surahsListened': serializer.toJson<Map<String, List<int>>>(
        surahsListened,
      ),
      'duasAndAzkar': serializer.toJson<int>(duasAndAzkar),
      'ahadithRead': serializer.toJson<int>(ahadithRead),
      'readHadithsMap': serializer.toJson<Map<String, dynamic>>(readHadithsMap),
      'readingTime': serializer.toJson<double>(readingTime),
      'listeningMinutes': serializer.toJson<double>(listeningMinutes),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'bestStreak': serializer.toJson<int>(bestStreak),
      'likedAyahs': serializer.toJson<Map<String, dynamic>>(likedAyahs),
      'totalSurahsRead': serializer.toJson<int>(totalSurahsRead),
      'uniqueSurahsRead': serializer.toJson<int>(uniqueSurahsRead),
      'totalAyahsRead': serializer.toJson<int>(totalAyahsRead),
      'totalReadingMinutes': serializer.toJson<int>(totalReadingMinutes),
      'totalDhikr': serializer.toJson<int>(totalDhikr),
      'totalDuas': serializer.toJson<int>(totalDuas),
      'challengesCompleted': serializer.toJson<int>(challengesCompleted),
      'longestStreak': serializer.toJson<int>(longestStreak),
      'lastActivityDate': serializer.toJson<int?>(lastActivityDate),
      'timeBasedActions': serializer.toJson<String>(timeBasedActions),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProgressEntry copyWith({
    String? userId,
    int? totalHassanat,
    Map<String, List<int>>? ayahsRead,
    List<int>? surahsReadIds,
    List<int>? surahsListenedIds,
    Map<String, List<int>>? surahsListened,
    int? duasAndAzkar,
    int? ahadithRead,
    Map<String, dynamic>? readHadithsMap,
    double? readingTime,
    double? listeningMinutes,
    int? currentStreak,
    int? bestStreak,
    Map<String, dynamic>? likedAyahs,
    int? totalSurahsRead,
    int? uniqueSurahsRead,
    int? totalAyahsRead,
    int? totalReadingMinutes,
    int? totalDhikr,
    int? totalDuas,
    int? challengesCompleted,
    int? longestStreak,
    Value<int?> lastActivityDate = const Value.absent(),
    String? timeBasedActions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserProgressEntry(
    userId: userId ?? this.userId,
    totalHassanat: totalHassanat ?? this.totalHassanat,
    ayahsRead: ayahsRead ?? this.ayahsRead,
    surahsReadIds: surahsReadIds ?? this.surahsReadIds,
    surahsListenedIds: surahsListenedIds ?? this.surahsListenedIds,
    surahsListened: surahsListened ?? this.surahsListened,
    duasAndAzkar: duasAndAzkar ?? this.duasAndAzkar,
    ahadithRead: ahadithRead ?? this.ahadithRead,
    readHadithsMap: readHadithsMap ?? this.readHadithsMap,
    readingTime: readingTime ?? this.readingTime,
    listeningMinutes: listeningMinutes ?? this.listeningMinutes,
    currentStreak: currentStreak ?? this.currentStreak,
    bestStreak: bestStreak ?? this.bestStreak,
    likedAyahs: likedAyahs ?? this.likedAyahs,
    totalSurahsRead: totalSurahsRead ?? this.totalSurahsRead,
    uniqueSurahsRead: uniqueSurahsRead ?? this.uniqueSurahsRead,
    totalAyahsRead: totalAyahsRead ?? this.totalAyahsRead,
    totalReadingMinutes: totalReadingMinutes ?? this.totalReadingMinutes,
    totalDhikr: totalDhikr ?? this.totalDhikr,
    totalDuas: totalDuas ?? this.totalDuas,
    challengesCompleted: challengesCompleted ?? this.challengesCompleted,
    longestStreak: longestStreak ?? this.longestStreak,
    lastActivityDate: lastActivityDate.present
        ? lastActivityDate.value
        : this.lastActivityDate,
    timeBasedActions: timeBasedActions ?? this.timeBasedActions,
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
      surahsListened: data.surahsListened.present
          ? data.surahsListened.value
          : this.surahsListened,
      duasAndAzkar: data.duasAndAzkar.present
          ? data.duasAndAzkar.value
          : this.duasAndAzkar,
      ahadithRead: data.ahadithRead.present
          ? data.ahadithRead.value
          : this.ahadithRead,
      readHadithsMap: data.readHadithsMap.present
          ? data.readHadithsMap.value
          : this.readHadithsMap,
      readingTime: data.readingTime.present
          ? data.readingTime.value
          : this.readingTime,
      listeningMinutes: data.listeningMinutes.present
          ? data.listeningMinutes.value
          : this.listeningMinutes,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      bestStreak: data.bestStreak.present
          ? data.bestStreak.value
          : this.bestStreak,
      likedAyahs: data.likedAyahs.present
          ? data.likedAyahs.value
          : this.likedAyahs,
      totalSurahsRead: data.totalSurahsRead.present
          ? data.totalSurahsRead.value
          : this.totalSurahsRead,
      uniqueSurahsRead: data.uniqueSurahsRead.present
          ? data.uniqueSurahsRead.value
          : this.uniqueSurahsRead,
      totalAyahsRead: data.totalAyahsRead.present
          ? data.totalAyahsRead.value
          : this.totalAyahsRead,
      totalReadingMinutes: data.totalReadingMinutes.present
          ? data.totalReadingMinutes.value
          : this.totalReadingMinutes,
      totalDhikr: data.totalDhikr.present
          ? data.totalDhikr.value
          : this.totalDhikr,
      totalDuas: data.totalDuas.present ? data.totalDuas.value : this.totalDuas,
      challengesCompleted: data.challengesCompleted.present
          ? data.challengesCompleted.value
          : this.challengesCompleted,
      longestStreak: data.longestStreak.present
          ? data.longestStreak.value
          : this.longestStreak,
      lastActivityDate: data.lastActivityDate.present
          ? data.lastActivityDate.value
          : this.lastActivityDate,
      timeBasedActions: data.timeBasedActions.present
          ? data.timeBasedActions.value
          : this.timeBasedActions,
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
          ..write('surahsListened: $surahsListened, ')
          ..write('duasAndAzkar: $duasAndAzkar, ')
          ..write('ahadithRead: $ahadithRead, ')
          ..write('readHadithsMap: $readHadithsMap, ')
          ..write('readingTime: $readingTime, ')
          ..write('listeningMinutes: $listeningMinutes, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('likedAyahs: $likedAyahs, ')
          ..write('totalSurahsRead: $totalSurahsRead, ')
          ..write('uniqueSurahsRead: $uniqueSurahsRead, ')
          ..write('totalAyahsRead: $totalAyahsRead, ')
          ..write('totalReadingMinutes: $totalReadingMinutes, ')
          ..write('totalDhikr: $totalDhikr, ')
          ..write('totalDuas: $totalDuas, ')
          ..write('challengesCompleted: $challengesCompleted, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('lastActivityDate: $lastActivityDate, ')
          ..write('timeBasedActions: $timeBasedActions, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    userId,
    totalHassanat,
    ayahsRead,
    surahsReadIds,
    surahsListenedIds,
    surahsListened,
    duasAndAzkar,
    ahadithRead,
    readHadithsMap,
    readingTime,
    listeningMinutes,
    currentStreak,
    bestStreak,
    likedAyahs,
    totalSurahsRead,
    uniqueSurahsRead,
    totalAyahsRead,
    totalReadingMinutes,
    totalDhikr,
    totalDuas,
    challengesCompleted,
    longestStreak,
    lastActivityDate,
    timeBasedActions,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProgressEntry &&
          other.userId == this.userId &&
          other.totalHassanat == this.totalHassanat &&
          other.ayahsRead == this.ayahsRead &&
          other.surahsReadIds == this.surahsReadIds &&
          other.surahsListenedIds == this.surahsListenedIds &&
          other.surahsListened == this.surahsListened &&
          other.duasAndAzkar == this.duasAndAzkar &&
          other.ahadithRead == this.ahadithRead &&
          other.readHadithsMap == this.readHadithsMap &&
          other.readingTime == this.readingTime &&
          other.listeningMinutes == this.listeningMinutes &&
          other.currentStreak == this.currentStreak &&
          other.bestStreak == this.bestStreak &&
          other.likedAyahs == this.likedAyahs &&
          other.totalSurahsRead == this.totalSurahsRead &&
          other.uniqueSurahsRead == this.uniqueSurahsRead &&
          other.totalAyahsRead == this.totalAyahsRead &&
          other.totalReadingMinutes == this.totalReadingMinutes &&
          other.totalDhikr == this.totalDhikr &&
          other.totalDuas == this.totalDuas &&
          other.challengesCompleted == this.challengesCompleted &&
          other.longestStreak == this.longestStreak &&
          other.lastActivityDate == this.lastActivityDate &&
          other.timeBasedActions == this.timeBasedActions &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserProgressTableCompanion extends UpdateCompanion<UserProgressEntry> {
  final Value<String> userId;
  final Value<int> totalHassanat;
  final Value<Map<String, List<int>>> ayahsRead;
  final Value<List<int>> surahsReadIds;
  final Value<List<int>> surahsListenedIds;
  final Value<Map<String, List<int>>> surahsListened;
  final Value<int> duasAndAzkar;
  final Value<int> ahadithRead;
  final Value<Map<String, dynamic>> readHadithsMap;
  final Value<double> readingTime;
  final Value<double> listeningMinutes;
  final Value<int> currentStreak;
  final Value<int> bestStreak;
  final Value<Map<String, dynamic>> likedAyahs;
  final Value<int> totalSurahsRead;
  final Value<int> uniqueSurahsRead;
  final Value<int> totalAyahsRead;
  final Value<int> totalReadingMinutes;
  final Value<int> totalDhikr;
  final Value<int> totalDuas;
  final Value<int> challengesCompleted;
  final Value<int> longestStreak;
  final Value<int?> lastActivityDate;
  final Value<String> timeBasedActions;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserProgressTableCompanion({
    this.userId = const Value.absent(),
    this.totalHassanat = const Value.absent(),
    this.ayahsRead = const Value.absent(),
    this.surahsReadIds = const Value.absent(),
    this.surahsListenedIds = const Value.absent(),
    this.surahsListened = const Value.absent(),
    this.duasAndAzkar = const Value.absent(),
    this.ahadithRead = const Value.absent(),
    this.readHadithsMap = const Value.absent(),
    this.readingTime = const Value.absent(),
    this.listeningMinutes = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.bestStreak = const Value.absent(),
    this.likedAyahs = const Value.absent(),
    this.totalSurahsRead = const Value.absent(),
    this.uniqueSurahsRead = const Value.absent(),
    this.totalAyahsRead = const Value.absent(),
    this.totalReadingMinutes = const Value.absent(),
    this.totalDhikr = const Value.absent(),
    this.totalDuas = const Value.absent(),
    this.challengesCompleted = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.lastActivityDate = const Value.absent(),
    this.timeBasedActions = const Value.absent(),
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
    this.surahsListened = const Value.absent(),
    this.duasAndAzkar = const Value.absent(),
    this.ahadithRead = const Value.absent(),
    this.readHadithsMap = const Value.absent(),
    this.readingTime = const Value.absent(),
    this.listeningMinutes = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.bestStreak = const Value.absent(),
    required Map<String, dynamic> likedAyahs,
    this.totalSurahsRead = const Value.absent(),
    this.uniqueSurahsRead = const Value.absent(),
    this.totalAyahsRead = const Value.absent(),
    this.totalReadingMinutes = const Value.absent(),
    this.totalDhikr = const Value.absent(),
    this.totalDuas = const Value.absent(),
    this.challengesCompleted = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.lastActivityDate = const Value.absent(),
    this.timeBasedActions = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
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
    Expression<String>? surahsListened,
    Expression<int>? duasAndAzkar,
    Expression<int>? ahadithRead,
    Expression<String>? readHadithsMap,
    Expression<double>? readingTime,
    Expression<double>? listeningMinutes,
    Expression<int>? currentStreak,
    Expression<int>? bestStreak,
    Expression<String>? likedAyahs,
    Expression<int>? totalSurahsRead,
    Expression<int>? uniqueSurahsRead,
    Expression<int>? totalAyahsRead,
    Expression<int>? totalReadingMinutes,
    Expression<int>? totalDhikr,
    Expression<int>? totalDuas,
    Expression<int>? challengesCompleted,
    Expression<int>? longestStreak,
    Expression<int>? lastActivityDate,
    Expression<String>? timeBasedActions,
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
      if (surahsListened != null) 'surahs_listened': surahsListened,
      if (duasAndAzkar != null) 'duas_and_azkar': duasAndAzkar,
      if (ahadithRead != null) 'ahadith_read': ahadithRead,
      if (readHadithsMap != null) 'read_hadiths_map': readHadithsMap,
      if (readingTime != null) 'reading_time': readingTime,
      if (listeningMinutes != null) 'listening_minutes': listeningMinutes,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (bestStreak != null) 'best_streak': bestStreak,
      if (likedAyahs != null) 'liked_ayahs': likedAyahs,
      if (totalSurahsRead != null) 'total_surahs_read': totalSurahsRead,
      if (uniqueSurahsRead != null) 'unique_surahs_read': uniqueSurahsRead,
      if (totalAyahsRead != null) 'total_ayahs_read': totalAyahsRead,
      if (totalReadingMinutes != null)
        'total_reading_minutes': totalReadingMinutes,
      if (totalDhikr != null) 'total_dhikr': totalDhikr,
      if (totalDuas != null) 'total_duas': totalDuas,
      if (challengesCompleted != null)
        'challenges_completed': challengesCompleted,
      if (longestStreak != null) 'longest_streak': longestStreak,
      if (lastActivityDate != null) 'last_activity_date': lastActivityDate,
      if (timeBasedActions != null) 'time_based_actions': timeBasedActions,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProgressTableCompanion copyWith({
    Value<String>? userId,
    Value<int>? totalHassanat,
    Value<Map<String, List<int>>>? ayahsRead,
    Value<List<int>>? surahsReadIds,
    Value<List<int>>? surahsListenedIds,
    Value<Map<String, List<int>>>? surahsListened,
    Value<int>? duasAndAzkar,
    Value<int>? ahadithRead,
    Value<Map<String, dynamic>>? readHadithsMap,
    Value<double>? readingTime,
    Value<double>? listeningMinutes,
    Value<int>? currentStreak,
    Value<int>? bestStreak,
    Value<Map<String, dynamic>>? likedAyahs,
    Value<int>? totalSurahsRead,
    Value<int>? uniqueSurahsRead,
    Value<int>? totalAyahsRead,
    Value<int>? totalReadingMinutes,
    Value<int>? totalDhikr,
    Value<int>? totalDuas,
    Value<int>? challengesCompleted,
    Value<int>? longestStreak,
    Value<int?>? lastActivityDate,
    Value<String>? timeBasedActions,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserProgressTableCompanion(
      userId: userId ?? this.userId,
      totalHassanat: totalHassanat ?? this.totalHassanat,
      ayahsRead: ayahsRead ?? this.ayahsRead,
      surahsReadIds: surahsReadIds ?? this.surahsReadIds,
      surahsListenedIds: surahsListenedIds ?? this.surahsListenedIds,
      surahsListened: surahsListened ?? this.surahsListened,
      duasAndAzkar: duasAndAzkar ?? this.duasAndAzkar,
      ahadithRead: ahadithRead ?? this.ahadithRead,
      readHadithsMap: readHadithsMap ?? this.readHadithsMap,
      readingTime: readingTime ?? this.readingTime,
      listeningMinutes: listeningMinutes ?? this.listeningMinutes,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      likedAyahs: likedAyahs ?? this.likedAyahs,
      totalSurahsRead: totalSurahsRead ?? this.totalSurahsRead,
      uniqueSurahsRead: uniqueSurahsRead ?? this.uniqueSurahsRead,
      totalAyahsRead: totalAyahsRead ?? this.totalAyahsRead,
      totalReadingMinutes: totalReadingMinutes ?? this.totalReadingMinutes,
      totalDhikr: totalDhikr ?? this.totalDhikr,
      totalDuas: totalDuas ?? this.totalDuas,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
      timeBasedActions: timeBasedActions ?? this.timeBasedActions,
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
        $UserProgressTableTable.$converterayahsRead.toSql(ayahsRead.value),
      );
    }
    if (surahsReadIds.present) {
      map['surahs_read_ids'] = Variable<String>(
        $UserProgressTableTable.$convertersurahsReadIds.toSql(
          surahsReadIds.value,
        ),
      );
    }
    if (surahsListenedIds.present) {
      map['surahs_listened_ids'] = Variable<String>(
        $UserProgressTableTable.$convertersurahsListenedIds.toSql(
          surahsListenedIds.value,
        ),
      );
    }
    if (surahsListened.present) {
      map['surahs_listened'] = Variable<String>(
        $UserProgressTableTable.$convertersurahsListened.toSql(
          surahsListened.value,
        ),
      );
    }
    if (duasAndAzkar.present) {
      map['duas_and_azkar'] = Variable<int>(duasAndAzkar.value);
    }
    if (ahadithRead.present) {
      map['ahadith_read'] = Variable<int>(ahadithRead.value);
    }
    if (readHadithsMap.present) {
      map['read_hadiths_map'] = Variable<String>(
        $UserProgressTableTable.$converterreadHadithsMap.toSql(
          readHadithsMap.value,
        ),
      );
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
        $UserProgressTableTable.$converterlikedAyahs.toSql(likedAyahs.value),
      );
    }
    if (totalSurahsRead.present) {
      map['total_surahs_read'] = Variable<int>(totalSurahsRead.value);
    }
    if (uniqueSurahsRead.present) {
      map['unique_surahs_read'] = Variable<int>(uniqueSurahsRead.value);
    }
    if (totalAyahsRead.present) {
      map['total_ayahs_read'] = Variable<int>(totalAyahsRead.value);
    }
    if (totalReadingMinutes.present) {
      map['total_reading_minutes'] = Variable<int>(totalReadingMinutes.value);
    }
    if (totalDhikr.present) {
      map['total_dhikr'] = Variable<int>(totalDhikr.value);
    }
    if (totalDuas.present) {
      map['total_duas'] = Variable<int>(totalDuas.value);
    }
    if (challengesCompleted.present) {
      map['challenges_completed'] = Variable<int>(challengesCompleted.value);
    }
    if (longestStreak.present) {
      map['longest_streak'] = Variable<int>(longestStreak.value);
    }
    if (lastActivityDate.present) {
      map['last_activity_date'] = Variable<int>(lastActivityDate.value);
    }
    if (timeBasedActions.present) {
      map['time_based_actions'] = Variable<String>(timeBasedActions.value);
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
          ..write('surahsListened: $surahsListened, ')
          ..write('duasAndAzkar: $duasAndAzkar, ')
          ..write('ahadithRead: $ahadithRead, ')
          ..write('readHadithsMap: $readHadithsMap, ')
          ..write('readingTime: $readingTime, ')
          ..write('listeningMinutes: $listeningMinutes, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('likedAyahs: $likedAyahs, ')
          ..write('totalSurahsRead: $totalSurahsRead, ')
          ..write('uniqueSurahsRead: $uniqueSurahsRead, ')
          ..write('totalAyahsRead: $totalAyahsRead, ')
          ..write('totalReadingMinutes: $totalReadingMinutes, ')
          ..write('totalDhikr: $totalDhikr, ')
          ..write('totalDuas: $totalDuas, ')
          ..write('challengesCompleted: $challengesCompleted, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('lastActivityDate: $lastActivityDate, ')
          ..write('timeBasedActions: $timeBasedActions, ')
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
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalHassanatMeta = const VerificationMeta(
    'totalHassanat',
  );
  @override
  late final GeneratedColumn<int> totalHassanat = GeneratedColumn<int>(
    'total_hassanat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dailyChallengesCompletedMeta =
      const VerificationMeta('dailyChallengesCompleted');
  @override
  late final GeneratedColumn<int> dailyChallengesCompleted =
      GeneratedColumn<int>(
        'daily_challenges_completed',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _completedChallengesIdsMeta =
      const VerificationMeta('completedChallengesIds');
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  completedChallengesIds =
      GeneratedColumn<String>(
        'completed_challenges_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>(
        $UserDailyProgressTableTable.$convertercompletedChallengesIds,
      );
  static const VerificationMeta _ayahsReadMeta = const VerificationMeta(
    'ayahsRead',
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  ayahsRead =
      GeneratedColumn<String>(
        'ayahs_read',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Map<String, List<int>>>(
        $UserDailyProgressTableTable.$converterayahsRead,
      );
  static const VerificationMeta _surahsReadIdsMeta = const VerificationMeta(
    'surahsReadIds',
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> surahsReadIds =
      GeneratedColumn<String>(
        'surahs_read_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>(
        $UserDailyProgressTableTable.$convertersurahsReadIds,
      );
  static const VerificationMeta _surahsListenedIdsMeta = const VerificationMeta(
    'surahsListenedIds',
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String>
  surahsListenedIds =
      GeneratedColumn<String>(
        'surahs_listened_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>(
        $UserDailyProgressTableTable.$convertersurahsListenedIds,
      );
  static const VerificationMeta _surahsListenedMeta = const VerificationMeta(
    'surahsListened',
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  surahsListened =
      GeneratedColumn<String>(
        'surahs_listened',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      ).withConverter<Map<String, List<int>>>(
        $UserDailyProgressTableTable.$convertersurahsListened,
      );
  static const VerificationMeta _duasAndAzkarMeta = const VerificationMeta(
    'duasAndAzkar',
  );
  @override
  late final GeneratedColumn<int> duasAndAzkar = GeneratedColumn<int>(
    'duas_and_azkar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ahadithReadMeta = const VerificationMeta(
    'ahadithRead',
  );
  @override
  late final GeneratedColumn<int> ahadithRead = GeneratedColumn<int>(
    'ahadith_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _readingTimeMeta = const VerificationMeta(
    'readingTime',
  );
  @override
  late final GeneratedColumn<double> readingTime = GeneratedColumn<double>(
    'reading_time',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _listeningMinutesMeta = const VerificationMeta(
    'listeningMinutes',
  );
  @override
  late final GeneratedColumn<double> listeningMinutes = GeneratedColumn<double>(
    'listening_minutes',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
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
    surahsListened,
    duasAndAzkar,
    ahadithRead,
    readingTime,
    listeningMinutes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_daily_progress_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserDailyProgressEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('total_hassanat')) {
      context.handle(
        _totalHassanatMeta,
        totalHassanat.isAcceptableOrUnknown(
          data['total_hassanat']!,
          _totalHassanatMeta,
        ),
      );
    }
    if (data.containsKey('daily_challenges_completed')) {
      context.handle(
        _dailyChallengesCompletedMeta,
        dailyChallengesCompleted.isAcceptableOrUnknown(
          data['daily_challenges_completed']!,
          _dailyChallengesCompletedMeta,
        ),
      );
    }
    context.handle(
      _completedChallengesIdsMeta,
      const VerificationResult.success(),
    );
    context.handle(_ayahsReadMeta, const VerificationResult.success());
    context.handle(_surahsReadIdsMeta, const VerificationResult.success());
    context.handle(_surahsListenedIdsMeta, const VerificationResult.success());
    context.handle(_surahsListenedMeta, const VerificationResult.success());
    if (data.containsKey('duas_and_azkar')) {
      context.handle(
        _duasAndAzkarMeta,
        duasAndAzkar.isAcceptableOrUnknown(
          data['duas_and_azkar']!,
          _duasAndAzkarMeta,
        ),
      );
    }
    if (data.containsKey('ahadith_read')) {
      context.handle(
        _ahadithReadMeta,
        ahadithRead.isAcceptableOrUnknown(
          data['ahadith_read']!,
          _ahadithReadMeta,
        ),
      );
    }
    if (data.containsKey('reading_time')) {
      context.handle(
        _readingTimeMeta,
        readingTime.isAcceptableOrUnknown(
          data['reading_time']!,
          _readingTimeMeta,
        ),
      );
    }
    if (data.containsKey('listening_minutes')) {
      context.handle(
        _listeningMinutesMeta,
        listeningMinutes.isAcceptableOrUnknown(
          data['listening_minutes']!,
          _listeningMinutesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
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
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}day'],
      )!,
      totalHassanat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_hassanat'],
      )!,
      dailyChallengesCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_challenges_completed'],
      )!,
      completedChallengesIds: $UserDailyProgressTableTable
          .$convertercompletedChallengesIds
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}completed_challenges_ids'],
            )!,
          ),
      ayahsRead: $UserDailyProgressTableTable.$converterayahsRead.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ayahs_read'],
        )!,
      ),
      surahsReadIds: $UserDailyProgressTableTable.$convertersurahsReadIds
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}surahs_read_ids'],
            )!,
          ),
      surahsListenedIds: $UserDailyProgressTableTable
          .$convertersurahsListenedIds
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}surahs_listened_ids'],
            )!,
          ),
      surahsListened: $UserDailyProgressTableTable.$convertersurahsListened
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}surahs_listened'],
            )!,
          ),
      duasAndAzkar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duas_and_azkar'],
      )!,
      ahadithRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ahadith_read'],
      )!,
      readingTime: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reading_time'],
      )!,
      listeningMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}listening_minutes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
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
  static TypeConverter<Map<String, List<int>>, String>
  $convertersurahsListened = const JsonMapConverter();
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

  /// Map of reciterName -> list of surah IDs listened today
  /// Example: {"Al-Minshawi": [1, 2, 3], "Al-Husary": [1, 5]}
  final Map<String, List<int>> surahsListened;
  final int duasAndAzkar;
  final int ahadithRead;
  final double readingTime;
  final double listeningMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserDailyProgressEntry({
    required this.id,
    required this.userId,
    required this.day,
    required this.totalHassanat,
    required this.dailyChallengesCompleted,
    required this.completedChallengesIds,
    required this.ayahsRead,
    required this.surahsReadIds,
    required this.surahsListenedIds,
    required this.surahsListened,
    required this.duasAndAzkar,
    required this.ahadithRead,
    required this.readingTime,
    required this.listeningMinutes,
    required this.createdAt,
    required this.updatedAt,
  });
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
        $UserDailyProgressTableTable.$convertercompletedChallengesIds.toSql(
          completedChallengesIds,
        ),
      );
    }
    {
      map['ayahs_read'] = Variable<String>(
        $UserDailyProgressTableTable.$converterayahsRead.toSql(ayahsRead),
      );
    }
    {
      map['surahs_read_ids'] = Variable<String>(
        $UserDailyProgressTableTable.$convertersurahsReadIds.toSql(
          surahsReadIds,
        ),
      );
    }
    {
      map['surahs_listened_ids'] = Variable<String>(
        $UserDailyProgressTableTable.$convertersurahsListenedIds.toSql(
          surahsListenedIds,
        ),
      );
    }
    {
      map['surahs_listened'] = Variable<String>(
        $UserDailyProgressTableTable.$convertersurahsListened.toSql(
          surahsListened,
        ),
      );
    }
    map['duas_and_azkar'] = Variable<int>(duasAndAzkar);
    map['ahadith_read'] = Variable<int>(ahadithRead);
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
      surahsListened: Value(surahsListened),
      duasAndAzkar: Value(duasAndAzkar),
      ahadithRead: Value(ahadithRead),
      readingTime: Value(readingTime),
      listeningMinutes: Value(listeningMinutes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserDailyProgressEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserDailyProgressEntry(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      day: serializer.fromJson<DateTime>(json['day']),
      totalHassanat: serializer.fromJson<int>(json['totalHassanat']),
      dailyChallengesCompleted: serializer.fromJson<int>(
        json['dailyChallengesCompleted'],
      ),
      completedChallengesIds: serializer.fromJson<List<int>>(
        json['completedChallengesIds'],
      ),
      ayahsRead: serializer.fromJson<Map<String, List<int>>>(json['ayahsRead']),
      surahsReadIds: serializer.fromJson<List<int>>(json['surahsReadIds']),
      surahsListenedIds: serializer.fromJson<List<int>>(
        json['surahsListenedIds'],
      ),
      surahsListened: serializer.fromJson<Map<String, List<int>>>(
        json['surahsListened'],
      ),
      duasAndAzkar: serializer.fromJson<int>(json['duasAndAzkar']),
      ahadithRead: serializer.fromJson<int>(json['ahadithRead']),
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
      'dailyChallengesCompleted': serializer.toJson<int>(
        dailyChallengesCompleted,
      ),
      'completedChallengesIds': serializer.toJson<List<int>>(
        completedChallengesIds,
      ),
      'ayahsRead': serializer.toJson<Map<String, List<int>>>(ayahsRead),
      'surahsReadIds': serializer.toJson<List<int>>(surahsReadIds),
      'surahsListenedIds': serializer.toJson<List<int>>(surahsListenedIds),
      'surahsListened': serializer.toJson<Map<String, List<int>>>(
        surahsListened,
      ),
      'duasAndAzkar': serializer.toJson<int>(duasAndAzkar),
      'ahadithRead': serializer.toJson<int>(ahadithRead),
      'readingTime': serializer.toJson<double>(readingTime),
      'listeningMinutes': serializer.toJson<double>(listeningMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserDailyProgressEntry copyWith({
    int? id,
    String? userId,
    DateTime? day,
    int? totalHassanat,
    int? dailyChallengesCompleted,
    List<int>? completedChallengesIds,
    Map<String, List<int>>? ayahsRead,
    List<int>? surahsReadIds,
    List<int>? surahsListenedIds,
    Map<String, List<int>>? surahsListened,
    int? duasAndAzkar,
    int? ahadithRead,
    double? readingTime,
    double? listeningMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserDailyProgressEntry(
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
    surahsListened: surahsListened ?? this.surahsListened,
    duasAndAzkar: duasAndAzkar ?? this.duasAndAzkar,
    ahadithRead: ahadithRead ?? this.ahadithRead,
    readingTime: readingTime ?? this.readingTime,
    listeningMinutes: listeningMinutes ?? this.listeningMinutes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserDailyProgressEntry copyWithCompanion(
    UserDailyProgressTableCompanion data,
  ) {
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
      surahsListened: data.surahsListened.present
          ? data.surahsListened.value
          : this.surahsListened,
      duasAndAzkar: data.duasAndAzkar.present
          ? data.duasAndAzkar.value
          : this.duasAndAzkar,
      ahadithRead: data.ahadithRead.present
          ? data.ahadithRead.value
          : this.ahadithRead,
      readingTime: data.readingTime.present
          ? data.readingTime.value
          : this.readingTime,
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
          ..write('surahsListened: $surahsListened, ')
          ..write('duasAndAzkar: $duasAndAzkar, ')
          ..write('ahadithRead: $ahadithRead, ')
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
    surahsListened,
    duasAndAzkar,
    ahadithRead,
    readingTime,
    listeningMinutes,
    createdAt,
    updatedAt,
  );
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
          other.surahsListened == this.surahsListened &&
          other.duasAndAzkar == this.duasAndAzkar &&
          other.ahadithRead == this.ahadithRead &&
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
  final Value<Map<String, List<int>>> surahsListened;
  final Value<int> duasAndAzkar;
  final Value<int> ahadithRead;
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
    this.surahsListened = const Value.absent(),
    this.duasAndAzkar = const Value.absent(),
    this.ahadithRead = const Value.absent(),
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
    this.surahsListened = const Value.absent(),
    this.duasAndAzkar = const Value.absent(),
    this.ahadithRead = const Value.absent(),
    this.readingTime = const Value.absent(),
    this.listeningMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : userId = Value(userId),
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
    Expression<String>? surahsListened,
    Expression<int>? duasAndAzkar,
    Expression<int>? ahadithRead,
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
      if (surahsListened != null) 'surahs_listened': surahsListened,
      if (duasAndAzkar != null) 'duas_and_azkar': duasAndAzkar,
      if (ahadithRead != null) 'ahadith_read': ahadithRead,
      if (readingTime != null) 'reading_time': readingTime,
      if (listeningMinutes != null) 'listening_minutes': listeningMinutes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserDailyProgressTableCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<DateTime>? day,
    Value<int>? totalHassanat,
    Value<int>? dailyChallengesCompleted,
    Value<List<int>>? completedChallengesIds,
    Value<Map<String, List<int>>>? ayahsRead,
    Value<List<int>>? surahsReadIds,
    Value<List<int>>? surahsListenedIds,
    Value<Map<String, List<int>>>? surahsListened,
    Value<int>? duasAndAzkar,
    Value<int>? ahadithRead,
    Value<double>? readingTime,
    Value<double>? listeningMinutes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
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
      surahsListened: surahsListened ?? this.surahsListened,
      duasAndAzkar: duasAndAzkar ?? this.duasAndAzkar,
      ahadithRead: ahadithRead ?? this.ahadithRead,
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
      map['daily_challenges_completed'] = Variable<int>(
        dailyChallengesCompleted.value,
      );
    }
    if (completedChallengesIds.present) {
      map['completed_challenges_ids'] = Variable<String>(
        $UserDailyProgressTableTable.$convertercompletedChallengesIds.toSql(
          completedChallengesIds.value,
        ),
      );
    }
    if (ayahsRead.present) {
      map['ayahs_read'] = Variable<String>(
        $UserDailyProgressTableTable.$converterayahsRead.toSql(ayahsRead.value),
      );
    }
    if (surahsReadIds.present) {
      map['surahs_read_ids'] = Variable<String>(
        $UserDailyProgressTableTable.$convertersurahsReadIds.toSql(
          surahsReadIds.value,
        ),
      );
    }
    if (surahsListenedIds.present) {
      map['surahs_listened_ids'] = Variable<String>(
        $UserDailyProgressTableTable.$convertersurahsListenedIds.toSql(
          surahsListenedIds.value,
        ),
      );
    }
    if (surahsListened.present) {
      map['surahs_listened'] = Variable<String>(
        $UserDailyProgressTableTable.$convertersurahsListened.toSql(
          surahsListened.value,
        ),
      );
    }
    if (duasAndAzkar.present) {
      map['duas_and_azkar'] = Variable<int>(duasAndAzkar.value);
    }
    if (ahadithRead.present) {
      map['ahadith_read'] = Variable<int>(ahadithRead.value);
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
          ..write('surahsListened: $surahsListened, ')
          ..write('duasAndAzkar: $duasAndAzkar, ')
          ..write('ahadithRead: $ahadithRead, ')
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
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challengeIdMeta = const VerificationMeta(
    'challengeId',
  );
  @override
  late final GeneratedColumn<int> challengeId = GeneratedColumn<int>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleEnMeta = const VerificationMeta(
    'titleEn',
  );
  @override
  late final GeneratedColumn<String> titleEn = GeneratedColumn<String>(
    'title_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleArMeta = const VerificationMeta(
    'titleAr',
  );
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
    'title_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionEnMeta = const VerificationMeta(
    'descriptionEn',
  );
  @override
  late final GeneratedColumn<String> descriptionEn = GeneratedColumn<String>(
    'description_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionArMeta = const VerificationMeta(
    'descriptionAr',
  );
  @override
  late final GeneratedColumn<String> descriptionAr = GeneratedColumn<String>(
    'description_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('📖'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rewardMeta = const VerificationMeta('reward');
  @override
  late final GeneratedColumn<int> reward = GeneratedColumn<int>(
    'reward',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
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
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_daily_challenges_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserDailyChallengeEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(
          data['challenge_id']!,
          _challengeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('title_en')) {
      context.handle(
        _titleEnMeta,
        titleEn.isAcceptableOrUnknown(data['title_en']!, _titleEnMeta),
      );
    } else if (isInserting) {
      context.missing(_titleEnMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(
        _titleArMeta,
        titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta),
      );
    } else if (isInserting) {
      context.missing(_titleArMeta);
    }
    if (data.containsKey('description_en')) {
      context.handle(
        _descriptionEnMeta,
        descriptionEn.isAcceptableOrUnknown(
          data['description_en']!,
          _descriptionEnMeta,
        ),
      );
    }
    if (data.containsKey('description_ar')) {
      context.handle(
        _descriptionArMeta,
        descriptionAr.isAcceptableOrUnknown(
          data['description_ar']!,
          _descriptionArMeta,
        ),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('reward')) {
      context.handle(
        _rewardMeta,
        reward.isAcceptableOrUnknown(data['reward']!, _rewardMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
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
  UserDailyChallengeEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserDailyChallengeEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}day'],
      )!,
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenge_id'],
      )!,
      titleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_en'],
      )!,
      titleAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ar'],
      )!,
      descriptionEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_en'],
      )!,
      descriptionAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_ar'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      reward: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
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
  const UserDailyChallengeEntry({
    required this.id,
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
    required this.updatedAt,
  });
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

  factory UserDailyChallengeEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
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

  UserDailyChallengeEntry copyWith({
    int? id,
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
    DateTime? updatedAt,
  }) => UserDailyChallengeEntry(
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
    UserDailyChallengesTableCompanion data,
  ) {
    return UserDailyChallengeEntry(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      day: data.day.present ? data.day.value : this.day,
      challengeId: data.challengeId.present
          ? data.challengeId.value
          : this.challengeId,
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
    updatedAt,
  );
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
  }) : userId = Value(userId),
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

  UserDailyChallengesTableCompanion copyWith({
    Value<int>? id,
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
    Value<DateTime>? updatedAt,
  }) {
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

class $AchievementsTableTable extends AchievementsTable
    with TableInfo<$AchievementsTableTable, AchievementEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthNumberMeta = const VerificationMeta(
    'monthNumber',
  );
  @override
  late final GeneratedColumn<int> monthNumber = GeneratedColumn<int>(
    'month_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyRankMeta = const VerificationMeta(
    'difficultyRank',
  );
  @override
  late final GeneratedColumn<int> difficultyRank = GeneratedColumn<int>(
    'difficulty_rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleEnMeta = const VerificationMeta(
    'titleEn',
  );
  @override
  late final GeneratedColumn<String> titleEn = GeneratedColumn<String>(
    'title_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleArMeta = const VerificationMeta(
    'titleAr',
  );
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
    'title_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionEnMeta = const VerificationMeta(
    'descriptionEn',
  );
  @override
  late final GeneratedColumn<String> descriptionEn = GeneratedColumn<String>(
    'description_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionArMeta = const VerificationMeta(
    'descriptionAr',
  );
  @override
  late final GeneratedColumn<String> descriptionAr = GeneratedColumn<String>(
    'description_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockRulesMeta = const VerificationMeta(
    'unlockRules',
  );
  @override
  late final GeneratedColumn<String> unlockRules = GeneratedColumn<String>(
    'unlock_rules',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardHasanatMeta = const VerificationMeta(
    'rewardHasanat',
  );
  @override
  late final GeneratedColumn<int> rewardHasanat = GeneratedColumn<int>(
    'reward_hasanat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthNumber,
    difficultyRank,
    titleEn,
    titleAr,
    descriptionEn,
    descriptionAr,
    icon,
    unlockRules,
    rewardHasanat,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month_number')) {
      context.handle(
        _monthNumberMeta,
        monthNumber.isAcceptableOrUnknown(
          data['month_number']!,
          _monthNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthNumberMeta);
    }
    if (data.containsKey('difficulty_rank')) {
      context.handle(
        _difficultyRankMeta,
        difficultyRank.isAcceptableOrUnknown(
          data['difficulty_rank']!,
          _difficultyRankMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_difficultyRankMeta);
    }
    if (data.containsKey('title_en')) {
      context.handle(
        _titleEnMeta,
        titleEn.isAcceptableOrUnknown(data['title_en']!, _titleEnMeta),
      );
    } else if (isInserting) {
      context.missing(_titleEnMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(
        _titleArMeta,
        titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta),
      );
    } else if (isInserting) {
      context.missing(_titleArMeta);
    }
    if (data.containsKey('description_en')) {
      context.handle(
        _descriptionEnMeta,
        descriptionEn.isAcceptableOrUnknown(
          data['description_en']!,
          _descriptionEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionEnMeta);
    }
    if (data.containsKey('description_ar')) {
      context.handle(
        _descriptionArMeta,
        descriptionAr.isAcceptableOrUnknown(
          data['description_ar']!,
          _descriptionArMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionArMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('unlock_rules')) {
      context.handle(
        _unlockRulesMeta,
        unlockRules.isAcceptableOrUnknown(
          data['unlock_rules']!,
          _unlockRulesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unlockRulesMeta);
    }
    if (data.containsKey('reward_hasanat')) {
      context.handle(
        _rewardHasanatMeta,
        rewardHasanat.isAcceptableOrUnknown(
          data['reward_hasanat']!,
          _rewardHasanatMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {monthNumber, difficultyRank},
  ];
  @override
  AchievementEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      monthNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_number'],
      )!,
      difficultyRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty_rank'],
      )!,
      titleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_en'],
      )!,
      titleAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ar'],
      )!,
      descriptionEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_en'],
      )!,
      descriptionAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_ar'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      unlockRules: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unlock_rules'],
      )!,
      rewardHasanat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_hasanat'],
      )!,
    );
  }

  @override
  $AchievementsTableTable createAlias(String alias) {
    return $AchievementsTableTable(attachedDatabase, alias);
  }
}

class AchievementEntry extends DataClass
    implements Insertable<AchievementEntry> {
  /// Unique achievement ID (e.g., "month_1_achievement_1")
  final String id;

  /// Month number (1-12)
  final int monthNumber;

  /// Difficulty rank within month (1-8, easiest to hardest)
  final int difficultyRank;

  /// English title
  final String titleEn;

  /// Arabic title
  final String titleAr;

  /// English description
  final String descriptionEn;

  /// Arabic description
  final String descriptionAr;

  /// Achievement icon (emoji)
  final String icon;

  /// Unlock rules as JSON string
  final String unlockRules;

  /// Reward in hasanat
  final int rewardHasanat;
  const AchievementEntry({
    required this.id,
    required this.monthNumber,
    required this.difficultyRank,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.icon,
    required this.unlockRules,
    required this.rewardHasanat,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['month_number'] = Variable<int>(monthNumber);
    map['difficulty_rank'] = Variable<int>(difficultyRank);
    map['title_en'] = Variable<String>(titleEn);
    map['title_ar'] = Variable<String>(titleAr);
    map['description_en'] = Variable<String>(descriptionEn);
    map['description_ar'] = Variable<String>(descriptionAr);
    map['icon'] = Variable<String>(icon);
    map['unlock_rules'] = Variable<String>(unlockRules);
    map['reward_hasanat'] = Variable<int>(rewardHasanat);
    return map;
  }

  AchievementsTableCompanion toCompanion(bool nullToAbsent) {
    return AchievementsTableCompanion(
      id: Value(id),
      monthNumber: Value(monthNumber),
      difficultyRank: Value(difficultyRank),
      titleEn: Value(titleEn),
      titleAr: Value(titleAr),
      descriptionEn: Value(descriptionEn),
      descriptionAr: Value(descriptionAr),
      icon: Value(icon),
      unlockRules: Value(unlockRules),
      rewardHasanat: Value(rewardHasanat),
    );
  }

  factory AchievementEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementEntry(
      id: serializer.fromJson<String>(json['id']),
      monthNumber: serializer.fromJson<int>(json['monthNumber']),
      difficultyRank: serializer.fromJson<int>(json['difficultyRank']),
      titleEn: serializer.fromJson<String>(json['titleEn']),
      titleAr: serializer.fromJson<String>(json['titleAr']),
      descriptionEn: serializer.fromJson<String>(json['descriptionEn']),
      descriptionAr: serializer.fromJson<String>(json['descriptionAr']),
      icon: serializer.fromJson<String>(json['icon']),
      unlockRules: serializer.fromJson<String>(json['unlockRules']),
      rewardHasanat: serializer.fromJson<int>(json['rewardHasanat']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'monthNumber': serializer.toJson<int>(monthNumber),
      'difficultyRank': serializer.toJson<int>(difficultyRank),
      'titleEn': serializer.toJson<String>(titleEn),
      'titleAr': serializer.toJson<String>(titleAr),
      'descriptionEn': serializer.toJson<String>(descriptionEn),
      'descriptionAr': serializer.toJson<String>(descriptionAr),
      'icon': serializer.toJson<String>(icon),
      'unlockRules': serializer.toJson<String>(unlockRules),
      'rewardHasanat': serializer.toJson<int>(rewardHasanat),
    };
  }

  AchievementEntry copyWith({
    String? id,
    int? monthNumber,
    int? difficultyRank,
    String? titleEn,
    String? titleAr,
    String? descriptionEn,
    String? descriptionAr,
    String? icon,
    String? unlockRules,
    int? rewardHasanat,
  }) => AchievementEntry(
    id: id ?? this.id,
    monthNumber: monthNumber ?? this.monthNumber,
    difficultyRank: difficultyRank ?? this.difficultyRank,
    titleEn: titleEn ?? this.titleEn,
    titleAr: titleAr ?? this.titleAr,
    descriptionEn: descriptionEn ?? this.descriptionEn,
    descriptionAr: descriptionAr ?? this.descriptionAr,
    icon: icon ?? this.icon,
    unlockRules: unlockRules ?? this.unlockRules,
    rewardHasanat: rewardHasanat ?? this.rewardHasanat,
  );
  AchievementEntry copyWithCompanion(AchievementsTableCompanion data) {
    return AchievementEntry(
      id: data.id.present ? data.id.value : this.id,
      monthNumber: data.monthNumber.present
          ? data.monthNumber.value
          : this.monthNumber,
      difficultyRank: data.difficultyRank.present
          ? data.difficultyRank.value
          : this.difficultyRank,
      titleEn: data.titleEn.present ? data.titleEn.value : this.titleEn,
      titleAr: data.titleAr.present ? data.titleAr.value : this.titleAr,
      descriptionEn: data.descriptionEn.present
          ? data.descriptionEn.value
          : this.descriptionEn,
      descriptionAr: data.descriptionAr.present
          ? data.descriptionAr.value
          : this.descriptionAr,
      icon: data.icon.present ? data.icon.value : this.icon,
      unlockRules: data.unlockRules.present
          ? data.unlockRules.value
          : this.unlockRules,
      rewardHasanat: data.rewardHasanat.present
          ? data.rewardHasanat.value
          : this.rewardHasanat,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementEntry(')
          ..write('id: $id, ')
          ..write('monthNumber: $monthNumber, ')
          ..write('difficultyRank: $difficultyRank, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleAr: $titleAr, ')
          ..write('descriptionEn: $descriptionEn, ')
          ..write('descriptionAr: $descriptionAr, ')
          ..write('icon: $icon, ')
          ..write('unlockRules: $unlockRules, ')
          ..write('rewardHasanat: $rewardHasanat')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthNumber,
    difficultyRank,
    titleEn,
    titleAr,
    descriptionEn,
    descriptionAr,
    icon,
    unlockRules,
    rewardHasanat,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementEntry &&
          other.id == this.id &&
          other.monthNumber == this.monthNumber &&
          other.difficultyRank == this.difficultyRank &&
          other.titleEn == this.titleEn &&
          other.titleAr == this.titleAr &&
          other.descriptionEn == this.descriptionEn &&
          other.descriptionAr == this.descriptionAr &&
          other.icon == this.icon &&
          other.unlockRules == this.unlockRules &&
          other.rewardHasanat == this.rewardHasanat);
}

class AchievementsTableCompanion extends UpdateCompanion<AchievementEntry> {
  final Value<String> id;
  final Value<int> monthNumber;
  final Value<int> difficultyRank;
  final Value<String> titleEn;
  final Value<String> titleAr;
  final Value<String> descriptionEn;
  final Value<String> descriptionAr;
  final Value<String> icon;
  final Value<String> unlockRules;
  final Value<int> rewardHasanat;
  final Value<int> rowid;
  const AchievementsTableCompanion({
    this.id = const Value.absent(),
    this.monthNumber = const Value.absent(),
    this.difficultyRank = const Value.absent(),
    this.titleEn = const Value.absent(),
    this.titleAr = const Value.absent(),
    this.descriptionEn = const Value.absent(),
    this.descriptionAr = const Value.absent(),
    this.icon = const Value.absent(),
    this.unlockRules = const Value.absent(),
    this.rewardHasanat = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementsTableCompanion.insert({
    required String id,
    required int monthNumber,
    required int difficultyRank,
    required String titleEn,
    required String titleAr,
    required String descriptionEn,
    required String descriptionAr,
    required String icon,
    required String unlockRules,
    this.rewardHasanat = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       monthNumber = Value(monthNumber),
       difficultyRank = Value(difficultyRank),
       titleEn = Value(titleEn),
       titleAr = Value(titleAr),
       descriptionEn = Value(descriptionEn),
       descriptionAr = Value(descriptionAr),
       icon = Value(icon),
       unlockRules = Value(unlockRules);
  static Insertable<AchievementEntry> custom({
    Expression<String>? id,
    Expression<int>? monthNumber,
    Expression<int>? difficultyRank,
    Expression<String>? titleEn,
    Expression<String>? titleAr,
    Expression<String>? descriptionEn,
    Expression<String>? descriptionAr,
    Expression<String>? icon,
    Expression<String>? unlockRules,
    Expression<int>? rewardHasanat,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthNumber != null) 'month_number': monthNumber,
      if (difficultyRank != null) 'difficulty_rank': difficultyRank,
      if (titleEn != null) 'title_en': titleEn,
      if (titleAr != null) 'title_ar': titleAr,
      if (descriptionEn != null) 'description_en': descriptionEn,
      if (descriptionAr != null) 'description_ar': descriptionAr,
      if (icon != null) 'icon': icon,
      if (unlockRules != null) 'unlock_rules': unlockRules,
      if (rewardHasanat != null) 'reward_hasanat': rewardHasanat,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? monthNumber,
    Value<int>? difficultyRank,
    Value<String>? titleEn,
    Value<String>? titleAr,
    Value<String>? descriptionEn,
    Value<String>? descriptionAr,
    Value<String>? icon,
    Value<String>? unlockRules,
    Value<int>? rewardHasanat,
    Value<int>? rowid,
  }) {
    return AchievementsTableCompanion(
      id: id ?? this.id,
      monthNumber: monthNumber ?? this.monthNumber,
      difficultyRank: difficultyRank ?? this.difficultyRank,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      icon: icon ?? this.icon,
      unlockRules: unlockRules ?? this.unlockRules,
      rewardHasanat: rewardHasanat ?? this.rewardHasanat,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (monthNumber.present) {
      map['month_number'] = Variable<int>(monthNumber.value);
    }
    if (difficultyRank.present) {
      map['difficulty_rank'] = Variable<int>(difficultyRank.value);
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
    if (unlockRules.present) {
      map['unlock_rules'] = Variable<String>(unlockRules.value);
    }
    if (rewardHasanat.present) {
      map['reward_hasanat'] = Variable<int>(rewardHasanat.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsTableCompanion(')
          ..write('id: $id, ')
          ..write('monthNumber: $monthNumber, ')
          ..write('difficultyRank: $difficultyRank, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleAr: $titleAr, ')
          ..write('descriptionEn: $descriptionEn, ')
          ..write('descriptionAr: $descriptionAr, ')
          ..write('icon: $icon, ')
          ..write('unlockRules: $unlockRules, ')
          ..write('rewardHasanat: $rewardHasanat, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnlockedAchievementsTableTable extends UnlockedAchievementsTable
    with TableInfo<$UnlockedAchievementsTableTable, UnlockedAchievementEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnlockedAchievementsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerEventMeta = const VerificationMeta(
    'triggerEvent',
  );
  @override
  late final GeneratedColumn<String> triggerEvent = GeneratedColumn<String>(
    'trigger_event',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _triggerValueMeta = const VerificationMeta(
    'triggerValue',
  );
  @override
  late final GeneratedColumn<String> triggerValue = GeneratedColumn<String>(
    'trigger_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    achievementId,
    unlockedAt,
    triggerEvent,
    triggerValue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unlocked_achievements_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnlockedAchievementEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    if (data.containsKey('trigger_event')) {
      context.handle(
        _triggerEventMeta,
        triggerEvent.isAcceptableOrUnknown(
          data['trigger_event']!,
          _triggerEventMeta,
        ),
      );
    }
    if (data.containsKey('trigger_value')) {
      context.handle(
        _triggerValueMeta,
        triggerValue.isAcceptableOrUnknown(
          data['trigger_value']!,
          _triggerValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {achievementId},
  ];
  @override
  UnlockedAchievementEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnlockedAchievementEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked_at'],
      )!,
      triggerEvent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_event'],
      ),
      triggerValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_value'],
      ),
    );
  }

  @override
  $UnlockedAchievementsTableTable createAlias(String alias) {
    return $UnlockedAchievementsTableTable(attachedDatabase, alias);
  }
}

class UnlockedAchievementEntry extends DataClass
    implements Insertable<UnlockedAchievementEntry> {
  /// Auto-incrementing ID
  final int id;

  /// Reference to achievement ID
  final String achievementId;

  /// Unix timestamp when unlocked
  final int unlockedAt;

  /// Event that triggered unlock (optional)
  final String? triggerEvent;

  /// Value associated with trigger (optional)
  final String? triggerValue;
  const UnlockedAchievementEntry({
    required this.id,
    required this.achievementId,
    required this.unlockedAt,
    this.triggerEvent,
    this.triggerValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['achievement_id'] = Variable<String>(achievementId);
    map['unlocked_at'] = Variable<int>(unlockedAt);
    if (!nullToAbsent || triggerEvent != null) {
      map['trigger_event'] = Variable<String>(triggerEvent);
    }
    if (!nullToAbsent || triggerValue != null) {
      map['trigger_value'] = Variable<String>(triggerValue);
    }
    return map;
  }

  UnlockedAchievementsTableCompanion toCompanion(bool nullToAbsent) {
    return UnlockedAchievementsTableCompanion(
      id: Value(id),
      achievementId: Value(achievementId),
      unlockedAt: Value(unlockedAt),
      triggerEvent: triggerEvent == null && nullToAbsent
          ? const Value.absent()
          : Value(triggerEvent),
      triggerValue: triggerValue == null && nullToAbsent
          ? const Value.absent()
          : Value(triggerValue),
    );
  }

  factory UnlockedAchievementEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnlockedAchievementEntry(
      id: serializer.fromJson<int>(json['id']),
      achievementId: serializer.fromJson<String>(json['achievementId']),
      unlockedAt: serializer.fromJson<int>(json['unlockedAt']),
      triggerEvent: serializer.fromJson<String?>(json['triggerEvent']),
      triggerValue: serializer.fromJson<String?>(json['triggerValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'achievementId': serializer.toJson<String>(achievementId),
      'unlockedAt': serializer.toJson<int>(unlockedAt),
      'triggerEvent': serializer.toJson<String?>(triggerEvent),
      'triggerValue': serializer.toJson<String?>(triggerValue),
    };
  }

  UnlockedAchievementEntry copyWith({
    int? id,
    String? achievementId,
    int? unlockedAt,
    Value<String?> triggerEvent = const Value.absent(),
    Value<String?> triggerValue = const Value.absent(),
  }) => UnlockedAchievementEntry(
    id: id ?? this.id,
    achievementId: achievementId ?? this.achievementId,
    unlockedAt: unlockedAt ?? this.unlockedAt,
    triggerEvent: triggerEvent.present ? triggerEvent.value : this.triggerEvent,
    triggerValue: triggerValue.present ? triggerValue.value : this.triggerValue,
  );
  UnlockedAchievementEntry copyWithCompanion(
    UnlockedAchievementsTableCompanion data,
  ) {
    return UnlockedAchievementEntry(
      id: data.id.present ? data.id.value : this.id,
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      triggerEvent: data.triggerEvent.present
          ? data.triggerEvent.value
          : this.triggerEvent,
      triggerValue: data.triggerValue.present
          ? data.triggerValue.value
          : this.triggerValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedAchievementEntry(')
          ..write('id: $id, ')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('triggerEvent: $triggerEvent, ')
          ..write('triggerValue: $triggerValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, achievementId, unlockedAt, triggerEvent, triggerValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnlockedAchievementEntry &&
          other.id == this.id &&
          other.achievementId == this.achievementId &&
          other.unlockedAt == this.unlockedAt &&
          other.triggerEvent == this.triggerEvent &&
          other.triggerValue == this.triggerValue);
}

class UnlockedAchievementsTableCompanion
    extends UpdateCompanion<UnlockedAchievementEntry> {
  final Value<int> id;
  final Value<String> achievementId;
  final Value<int> unlockedAt;
  final Value<String?> triggerEvent;
  final Value<String?> triggerValue;
  const UnlockedAchievementsTableCompanion({
    this.id = const Value.absent(),
    this.achievementId = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.triggerEvent = const Value.absent(),
    this.triggerValue = const Value.absent(),
  });
  UnlockedAchievementsTableCompanion.insert({
    this.id = const Value.absent(),
    required String achievementId,
    required int unlockedAt,
    this.triggerEvent = const Value.absent(),
    this.triggerValue = const Value.absent(),
  }) : achievementId = Value(achievementId),
       unlockedAt = Value(unlockedAt);
  static Insertable<UnlockedAchievementEntry> custom({
    Expression<int>? id,
    Expression<String>? achievementId,
    Expression<int>? unlockedAt,
    Expression<String>? triggerEvent,
    Expression<String>? triggerValue,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (achievementId != null) 'achievement_id': achievementId,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (triggerEvent != null) 'trigger_event': triggerEvent,
      if (triggerValue != null) 'trigger_value': triggerValue,
    });
  }

  UnlockedAchievementsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? achievementId,
    Value<int>? unlockedAt,
    Value<String?>? triggerEvent,
    Value<String?>? triggerValue,
  }) {
    return UnlockedAchievementsTableCompanion(
      id: id ?? this.id,
      achievementId: achievementId ?? this.achievementId,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      triggerEvent: triggerEvent ?? this.triggerEvent,
      triggerValue: triggerValue ?? this.triggerValue,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (triggerEvent.present) {
      map['trigger_event'] = Variable<String>(triggerEvent.value);
    }
    if (triggerValue.present) {
      map['trigger_value'] = Variable<String>(triggerValue.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedAchievementsTableCompanion(')
          ..write('id: $id, ')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('triggerEvent: $triggerEvent, ')
          ..write('triggerValue: $triggerValue')
          ..write(')'))
        .toString();
  }
}

class $AchievementStateTableTable extends AchievementStateTable
    with TableInfo<$AchievementStateTableTable, AchievementStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementStateTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _currentMonthMeta = const VerificationMeta(
    'currentMonth',
  );
  @override
  late final GeneratedColumn<int> currentMonth = GeneratedColumn<int>(
    'current_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _monthCompletedAtMeta = const VerificationMeta(
    'monthCompletedAt',
  );
  @override
  late final GeneratedColumn<int> monthCompletedAt = GeneratedColumn<int>(
    'month_completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCheckAtMeta = const VerificationMeta(
    'lastCheckAt',
  );
  @override
  late final GeneratedColumn<int> lastCheckAt = GeneratedColumn<int>(
    'last_check_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentMonth,
    monthCompletedAt,
    lastCheckAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievement_state_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementStateEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_month')) {
      context.handle(
        _currentMonthMeta,
        currentMonth.isAcceptableOrUnknown(
          data['current_month']!,
          _currentMonthMeta,
        ),
      );
    }
    if (data.containsKey('month_completed_at')) {
      context.handle(
        _monthCompletedAtMeta,
        monthCompletedAt.isAcceptableOrUnknown(
          data['month_completed_at']!,
          _monthCompletedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_check_at')) {
      context.handle(
        _lastCheckAtMeta,
        lastCheckAt.isAcceptableOrUnknown(
          data['last_check_at']!,
          _lastCheckAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AchievementStateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementStateEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_month'],
      )!,
      monthCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_completed_at'],
      ),
      lastCheckAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_check_at'],
      ),
    );
  }

  @override
  $AchievementStateTableTable createAlias(String alias) {
    return $AchievementStateTableTable(attachedDatabase, alias);
  }
}

class AchievementStateEntry extends DataClass
    implements Insertable<AchievementStateEntry> {
  /// Auto-incrementing ID
  final int id;

  /// Current achievement month (1-12)
  final int currentMonth;

  /// Unix timestamp when current month was completed (null if not completed)
  final int? monthCompletedAt;

  /// Last check timestamp (for detecting month changes)
  final int? lastCheckAt;
  const AchievementStateEntry({
    required this.id,
    required this.currentMonth,
    this.monthCompletedAt,
    this.lastCheckAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current_month'] = Variable<int>(currentMonth);
    if (!nullToAbsent || monthCompletedAt != null) {
      map['month_completed_at'] = Variable<int>(monthCompletedAt);
    }
    if (!nullToAbsent || lastCheckAt != null) {
      map['last_check_at'] = Variable<int>(lastCheckAt);
    }
    return map;
  }

  AchievementStateTableCompanion toCompanion(bool nullToAbsent) {
    return AchievementStateTableCompanion(
      id: Value(id),
      currentMonth: Value(currentMonth),
      monthCompletedAt: monthCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(monthCompletedAt),
      lastCheckAt: lastCheckAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckAt),
    );
  }

  factory AchievementStateEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementStateEntry(
      id: serializer.fromJson<int>(json['id']),
      currentMonth: serializer.fromJson<int>(json['currentMonth']),
      monthCompletedAt: serializer.fromJson<int?>(json['monthCompletedAt']),
      lastCheckAt: serializer.fromJson<int?>(json['lastCheckAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentMonth': serializer.toJson<int>(currentMonth),
      'monthCompletedAt': serializer.toJson<int?>(monthCompletedAt),
      'lastCheckAt': serializer.toJson<int?>(lastCheckAt),
    };
  }

  AchievementStateEntry copyWith({
    int? id,
    int? currentMonth,
    Value<int?> monthCompletedAt = const Value.absent(),
    Value<int?> lastCheckAt = const Value.absent(),
  }) => AchievementStateEntry(
    id: id ?? this.id,
    currentMonth: currentMonth ?? this.currentMonth,
    monthCompletedAt: monthCompletedAt.present
        ? monthCompletedAt.value
        : this.monthCompletedAt,
    lastCheckAt: lastCheckAt.present ? lastCheckAt.value : this.lastCheckAt,
  );
  AchievementStateEntry copyWithCompanion(AchievementStateTableCompanion data) {
    return AchievementStateEntry(
      id: data.id.present ? data.id.value : this.id,
      currentMonth: data.currentMonth.present
          ? data.currentMonth.value
          : this.currentMonth,
      monthCompletedAt: data.monthCompletedAt.present
          ? data.monthCompletedAt.value
          : this.monthCompletedAt,
      lastCheckAt: data.lastCheckAt.present
          ? data.lastCheckAt.value
          : this.lastCheckAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementStateEntry(')
          ..write('id: $id, ')
          ..write('currentMonth: $currentMonth, ')
          ..write('monthCompletedAt: $monthCompletedAt, ')
          ..write('lastCheckAt: $lastCheckAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, currentMonth, monthCompletedAt, lastCheckAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementStateEntry &&
          other.id == this.id &&
          other.currentMonth == this.currentMonth &&
          other.monthCompletedAt == this.monthCompletedAt &&
          other.lastCheckAt == this.lastCheckAt);
}

class AchievementStateTableCompanion
    extends UpdateCompanion<AchievementStateEntry> {
  final Value<int> id;
  final Value<int> currentMonth;
  final Value<int?> monthCompletedAt;
  final Value<int?> lastCheckAt;
  const AchievementStateTableCompanion({
    this.id = const Value.absent(),
    this.currentMonth = const Value.absent(),
    this.monthCompletedAt = const Value.absent(),
    this.lastCheckAt = const Value.absent(),
  });
  AchievementStateTableCompanion.insert({
    this.id = const Value.absent(),
    this.currentMonth = const Value.absent(),
    this.monthCompletedAt = const Value.absent(),
    this.lastCheckAt = const Value.absent(),
  });
  static Insertable<AchievementStateEntry> custom({
    Expression<int>? id,
    Expression<int>? currentMonth,
    Expression<int>? monthCompletedAt,
    Expression<int>? lastCheckAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentMonth != null) 'current_month': currentMonth,
      if (monthCompletedAt != null) 'month_completed_at': monthCompletedAt,
      if (lastCheckAt != null) 'last_check_at': lastCheckAt,
    });
  }

  AchievementStateTableCompanion copyWith({
    Value<int>? id,
    Value<int>? currentMonth,
    Value<int?>? monthCompletedAt,
    Value<int?>? lastCheckAt,
  }) {
    return AchievementStateTableCompanion(
      id: id ?? this.id,
      currentMonth: currentMonth ?? this.currentMonth,
      monthCompletedAt: monthCompletedAt ?? this.monthCompletedAt,
      lastCheckAt: lastCheckAt ?? this.lastCheckAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentMonth.present) {
      map['current_month'] = Variable<int>(currentMonth.value);
    }
    if (monthCompletedAt.present) {
      map['month_completed_at'] = Variable<int>(monthCompletedAt.value);
    }
    if (lastCheckAt.present) {
      map['last_check_at'] = Variable<int>(lastCheckAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementStateTableCompanion(')
          ..write('id: $id, ')
          ..write('currentMonth: $currentMonth, ')
          ..write('monthCompletedAt: $monthCompletedAt, ')
          ..write('lastCheckAt: $lastCheckAt')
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
  late final $AchievementsTableTable achievementsTable =
      $AchievementsTableTable(this);
  late final $UnlockedAchievementsTableTable unlockedAchievementsTable =
      $UnlockedAchievementsTableTable(this);
  late final $AchievementStateTableTable achievementStateTable =
      $AchievementStateTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProgressTable,
    userDailyProgressTable,
    userDailyChallengesTable,
    achievementsTable,
    unlockedAchievementsTable,
    achievementStateTable,
  ];
}

typedef $$UserProgressTableTableCreateCompanionBuilder =
    UserProgressTableCompanion Function({
      required String userId,
      Value<int> totalHassanat,
      required Map<String, List<int>> ayahsRead,
      required List<int> surahsReadIds,
      required List<int> surahsListenedIds,
      Value<Map<String, List<int>>> surahsListened,
      Value<int> duasAndAzkar,
      Value<int> ahadithRead,
      Value<Map<String, dynamic>> readHadithsMap,
      Value<double> readingTime,
      Value<double> listeningMinutes,
      Value<int> currentStreak,
      Value<int> bestStreak,
      required Map<String, dynamic> likedAyahs,
      Value<int> totalSurahsRead,
      Value<int> uniqueSurahsRead,
      Value<int> totalAyahsRead,
      Value<int> totalReadingMinutes,
      Value<int> totalDhikr,
      Value<int> totalDuas,
      Value<int> challengesCompleted,
      Value<int> longestStreak,
      Value<int?> lastActivityDate,
      Value<String> timeBasedActions,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$UserProgressTableTableUpdateCompanionBuilder =
    UserProgressTableCompanion Function({
      Value<String> userId,
      Value<int> totalHassanat,
      Value<Map<String, List<int>>> ayahsRead,
      Value<List<int>> surahsReadIds,
      Value<List<int>> surahsListenedIds,
      Value<Map<String, List<int>>> surahsListened,
      Value<int> duasAndAzkar,
      Value<int> ahadithRead,
      Value<Map<String, dynamic>> readHadithsMap,
      Value<double> readingTime,
      Value<double> listeningMinutes,
      Value<int> currentStreak,
      Value<int> bestStreak,
      Value<Map<String, dynamic>> likedAyahs,
      Value<int> totalSurahsRead,
      Value<int> uniqueSurahsRead,
      Value<int> totalAyahsRead,
      Value<int> totalReadingMinutes,
      Value<int> totalDhikr,
      Value<int> totalDuas,
      Value<int> challengesCompleted,
      Value<int> longestStreak,
      Value<int?> lastActivityDate,
      Value<String> timeBasedActions,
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
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalHassanat => $composableBuilder(
    column: $table.totalHassanat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, List<int>>,
    Map<String, List<int>>,
    String
  >
  get ayahsRead => $composableBuilder(
    column: $table.ayahsRead,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get surahsReadIds => $composableBuilder(
    column: $table.surahsReadIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get surahsListenedIds => $composableBuilder(
    column: $table.surahsListenedIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, List<int>>,
    Map<String, List<int>>,
    String
  >
  get surahsListened => $composableBuilder(
    column: $table.surahsListened,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get duasAndAzkar => $composableBuilder(
    column: $table.duasAndAzkar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ahadithRead => $composableBuilder(
    column: $table.ahadithRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get readHadithsMap => $composableBuilder(
    column: $table.readHadithsMap,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get readingTime => $composableBuilder(
    column: $table.readingTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get listeningMinutes => $composableBuilder(
    column: $table.listeningMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get likedAyahs => $composableBuilder(
    column: $table.likedAyahs,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get totalSurahsRead => $composableBuilder(
    column: $table.totalSurahsRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uniqueSurahsRead => $composableBuilder(
    column: $table.uniqueSurahsRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalAyahsRead => $composableBuilder(
    column: $table.totalAyahsRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalReadingMinutes => $composableBuilder(
    column: $table.totalReadingMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDhikr => $composableBuilder(
    column: $table.totalDhikr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDuas => $composableBuilder(
    column: $table.totalDuas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get challengesCompleted => $composableBuilder(
    column: $table.challengesCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastActivityDate => $composableBuilder(
    column: $table.lastActivityDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeBasedActions => $composableBuilder(
    column: $table.timeBasedActions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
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
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalHassanat => $composableBuilder(
    column: $table.totalHassanat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayahsRead => $composableBuilder(
    column: $table.ayahsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahsReadIds => $composableBuilder(
    column: $table.surahsReadIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahsListenedIds => $composableBuilder(
    column: $table.surahsListenedIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahsListened => $composableBuilder(
    column: $table.surahsListened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duasAndAzkar => $composableBuilder(
    column: $table.duasAndAzkar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ahadithRead => $composableBuilder(
    column: $table.ahadithRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readHadithsMap => $composableBuilder(
    column: $table.readHadithsMap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readingTime => $composableBuilder(
    column: $table.readingTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get listeningMinutes => $composableBuilder(
    column: $table.listeningMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get likedAyahs => $composableBuilder(
    column: $table.likedAyahs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSurahsRead => $composableBuilder(
    column: $table.totalSurahsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uniqueSurahsRead => $composableBuilder(
    column: $table.uniqueSurahsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalAyahsRead => $composableBuilder(
    column: $table.totalAyahsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalReadingMinutes => $composableBuilder(
    column: $table.totalReadingMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDhikr => $composableBuilder(
    column: $table.totalDhikr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDuas => $composableBuilder(
    column: $table.totalDuas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get challengesCompleted => $composableBuilder(
    column: $table.challengesCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastActivityDate => $composableBuilder(
    column: $table.lastActivityDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeBasedActions => $composableBuilder(
    column: $table.timeBasedActions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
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
    column: $table.totalHassanat,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  get ayahsRead =>
      $composableBuilder(column: $table.ayahsRead, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsReadIds =>
      $composableBuilder(
        column: $table.surahsReadIds,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsListenedIds =>
      $composableBuilder(
        column: $table.surahsListenedIds,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  get surahsListened => $composableBuilder(
    column: $table.surahsListened,
    builder: (column) => column,
  );

  GeneratedColumn<int> get duasAndAzkar => $composableBuilder(
    column: $table.duasAndAzkar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ahadithRead => $composableBuilder(
    column: $table.ahadithRead,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  get readHadithsMap => $composableBuilder(
    column: $table.readHadithsMap,
    builder: (column) => column,
  );

  GeneratedColumn<double> get readingTime => $composableBuilder(
    column: $table.readingTime,
    builder: (column) => column,
  );

  GeneratedColumn<double> get listeningMinutes => $composableBuilder(
    column: $table.listeningMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  get likedAyahs => $composableBuilder(
    column: $table.likedAyahs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSurahsRead => $composableBuilder(
    column: $table.totalSurahsRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get uniqueSurahsRead => $composableBuilder(
    column: $table.uniqueSurahsRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalAyahsRead => $composableBuilder(
    column: $table.totalAyahsRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalReadingMinutes => $composableBuilder(
    column: $table.totalReadingMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalDhikr => $composableBuilder(
    column: $table.totalDhikr,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalDuas =>
      $composableBuilder(column: $table.totalDuas, builder: (column) => column);

  GeneratedColumn<int> get challengesCompleted => $composableBuilder(
    column: $table.challengesCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastActivityDate => $composableBuilder(
    column: $table.lastActivityDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeBasedActions => $composableBuilder(
    column: $table.timeBasedActions,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProgressTableTableTableManager
    extends
        RootTableManager<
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
            BaseReferences<
              _$AppDatabase,
              $UserProgressTableTable,
              UserProgressEntry
            >,
          ),
          UserProgressEntry,
          PrefetchHooks Function()
        > {
  $$UserProgressTableTableTableManager(
    _$AppDatabase db,
    $UserProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProgressTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<int> totalHassanat = const Value.absent(),
                Value<Map<String, List<int>>> ayahsRead = const Value.absent(),
                Value<List<int>> surahsReadIds = const Value.absent(),
                Value<List<int>> surahsListenedIds = const Value.absent(),
                Value<Map<String, List<int>>> surahsListened =
                    const Value.absent(),
                Value<int> duasAndAzkar = const Value.absent(),
                Value<int> ahadithRead = const Value.absent(),
                Value<Map<String, dynamic>> readHadithsMap =
                    const Value.absent(),
                Value<double> readingTime = const Value.absent(),
                Value<double> listeningMinutes = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> bestStreak = const Value.absent(),
                Value<Map<String, dynamic>> likedAyahs = const Value.absent(),
                Value<int> totalSurahsRead = const Value.absent(),
                Value<int> uniqueSurahsRead = const Value.absent(),
                Value<int> totalAyahsRead = const Value.absent(),
                Value<int> totalReadingMinutes = const Value.absent(),
                Value<int> totalDhikr = const Value.absent(),
                Value<int> totalDuas = const Value.absent(),
                Value<int> challengesCompleted = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<int?> lastActivityDate = const Value.absent(),
                Value<String> timeBasedActions = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProgressTableCompanion(
                userId: userId,
                totalHassanat: totalHassanat,
                ayahsRead: ayahsRead,
                surahsReadIds: surahsReadIds,
                surahsListenedIds: surahsListenedIds,
                surahsListened: surahsListened,
                duasAndAzkar: duasAndAzkar,
                ahadithRead: ahadithRead,
                readHadithsMap: readHadithsMap,
                readingTime: readingTime,
                listeningMinutes: listeningMinutes,
                currentStreak: currentStreak,
                bestStreak: bestStreak,
                likedAyahs: likedAyahs,
                totalSurahsRead: totalSurahsRead,
                uniqueSurahsRead: uniqueSurahsRead,
                totalAyahsRead: totalAyahsRead,
                totalReadingMinutes: totalReadingMinutes,
                totalDhikr: totalDhikr,
                totalDuas: totalDuas,
                challengesCompleted: challengesCompleted,
                longestStreak: longestStreak,
                lastActivityDate: lastActivityDate,
                timeBasedActions: timeBasedActions,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<int> totalHassanat = const Value.absent(),
                required Map<String, List<int>> ayahsRead,
                required List<int> surahsReadIds,
                required List<int> surahsListenedIds,
                Value<Map<String, List<int>>> surahsListened =
                    const Value.absent(),
                Value<int> duasAndAzkar = const Value.absent(),
                Value<int> ahadithRead = const Value.absent(),
                Value<Map<String, dynamic>> readHadithsMap =
                    const Value.absent(),
                Value<double> readingTime = const Value.absent(),
                Value<double> listeningMinutes = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> bestStreak = const Value.absent(),
                required Map<String, dynamic> likedAyahs,
                Value<int> totalSurahsRead = const Value.absent(),
                Value<int> uniqueSurahsRead = const Value.absent(),
                Value<int> totalAyahsRead = const Value.absent(),
                Value<int> totalReadingMinutes = const Value.absent(),
                Value<int> totalDhikr = const Value.absent(),
                Value<int> totalDuas = const Value.absent(),
                Value<int> challengesCompleted = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<int?> lastActivityDate = const Value.absent(),
                Value<String> timeBasedActions = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProgressTableCompanion.insert(
                userId: userId,
                totalHassanat: totalHassanat,
                ayahsRead: ayahsRead,
                surahsReadIds: surahsReadIds,
                surahsListenedIds: surahsListenedIds,
                surahsListened: surahsListened,
                duasAndAzkar: duasAndAzkar,
                ahadithRead: ahadithRead,
                readHadithsMap: readHadithsMap,
                readingTime: readingTime,
                listeningMinutes: listeningMinutes,
                currentStreak: currentStreak,
                bestStreak: bestStreak,
                likedAyahs: likedAyahs,
                totalSurahsRead: totalSurahsRead,
                uniqueSurahsRead: uniqueSurahsRead,
                totalAyahsRead: totalAyahsRead,
                totalReadingMinutes: totalReadingMinutes,
                totalDhikr: totalDhikr,
                totalDuas: totalDuas,
                challengesCompleted: challengesCompleted,
                longestStreak: longestStreak,
                lastActivityDate: lastActivityDate,
                timeBasedActions: timeBasedActions,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProgressTableTableProcessedTableManager =
    ProcessedTableManager<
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
        BaseReferences<
          _$AppDatabase,
          $UserProgressTableTable,
          UserProgressEntry
        >,
      ),
      UserProgressEntry,
      PrefetchHooks Function()
    >;
typedef $$UserDailyProgressTableTableCreateCompanionBuilder =
    UserDailyProgressTableCompanion Function({
      Value<int> id,
      required String userId,
      required DateTime day,
      Value<int> totalHassanat,
      Value<int> dailyChallengesCompleted,
      required List<int> completedChallengesIds,
      required Map<String, List<int>> ayahsRead,
      required List<int> surahsReadIds,
      required List<int> surahsListenedIds,
      Value<Map<String, List<int>>> surahsListened,
      Value<int> duasAndAzkar,
      Value<int> ahadithRead,
      Value<double> readingTime,
      Value<double> listeningMinutes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$UserDailyProgressTableTableUpdateCompanionBuilder =
    UserDailyProgressTableCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<DateTime> day,
      Value<int> totalHassanat,
      Value<int> dailyChallengesCompleted,
      Value<List<int>> completedChallengesIds,
      Value<Map<String, List<int>>> ayahsRead,
      Value<List<int>> surahsReadIds,
      Value<List<int>> surahsListenedIds,
      Value<Map<String, List<int>>> surahsListened,
      Value<int> duasAndAzkar,
      Value<int> ahadithRead,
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
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalHassanat => $composableBuilder(
    column: $table.totalHassanat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyChallengesCompleted => $composableBuilder(
    column: $table.dailyChallengesCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get completedChallengesIds => $composableBuilder(
    column: $table.completedChallengesIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, List<int>>,
    Map<String, List<int>>,
    String
  >
  get ayahsRead => $composableBuilder(
    column: $table.ayahsRead,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get surahsReadIds => $composableBuilder(
    column: $table.surahsReadIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get surahsListenedIds => $composableBuilder(
    column: $table.surahsListenedIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, List<int>>,
    Map<String, List<int>>,
    String
  >
  get surahsListened => $composableBuilder(
    column: $table.surahsListened,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get duasAndAzkar => $composableBuilder(
    column: $table.duasAndAzkar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ahadithRead => $composableBuilder(
    column: $table.ahadithRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get readingTime => $composableBuilder(
    column: $table.readingTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get listeningMinutes => $composableBuilder(
    column: $table.listeningMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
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
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalHassanat => $composableBuilder(
    column: $table.totalHassanat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyChallengesCompleted => $composableBuilder(
    column: $table.dailyChallengesCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedChallengesIds => $composableBuilder(
    column: $table.completedChallengesIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayahsRead => $composableBuilder(
    column: $table.ayahsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahsReadIds => $composableBuilder(
    column: $table.surahsReadIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahsListenedIds => $composableBuilder(
    column: $table.surahsListenedIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahsListened => $composableBuilder(
    column: $table.surahsListened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duasAndAzkar => $composableBuilder(
    column: $table.duasAndAzkar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ahadithRead => $composableBuilder(
    column: $table.ahadithRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readingTime => $composableBuilder(
    column: $table.readingTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get listeningMinutes => $composableBuilder(
    column: $table.listeningMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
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
    column: $table.totalHassanat,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyChallengesCompleted => $composableBuilder(
    column: $table.dailyChallengesCompleted,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<int>, String>
  get completedChallengesIds => $composableBuilder(
    column: $table.completedChallengesIds,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  get ayahsRead =>
      $composableBuilder(column: $table.ayahsRead, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsReadIds =>
      $composableBuilder(
        column: $table.surahsReadIds,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<int>, String> get surahsListenedIds =>
      $composableBuilder(
        column: $table.surahsListenedIds,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Map<String, List<int>>, String>
  get surahsListened => $composableBuilder(
    column: $table.surahsListened,
    builder: (column) => column,
  );

  GeneratedColumn<int> get duasAndAzkar => $composableBuilder(
    column: $table.duasAndAzkar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ahadithRead => $composableBuilder(
    column: $table.ahadithRead,
    builder: (column) => column,
  );

  GeneratedColumn<double> get readingTime => $composableBuilder(
    column: $table.readingTime,
    builder: (column) => column,
  );

  GeneratedColumn<double> get listeningMinutes => $composableBuilder(
    column: $table.listeningMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserDailyProgressTableTableTableManager
    extends
        RootTableManager<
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
            BaseReferences<
              _$AppDatabase,
              $UserDailyProgressTableTable,
              UserDailyProgressEntry
            >,
          ),
          UserDailyProgressEntry,
          PrefetchHooks Function()
        > {
  $$UserDailyProgressTableTableTableManager(
    _$AppDatabase db,
    $UserDailyProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserDailyProgressTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UserDailyProgressTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserDailyProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<DateTime> day = const Value.absent(),
                Value<int> totalHassanat = const Value.absent(),
                Value<int> dailyChallengesCompleted = const Value.absent(),
                Value<List<int>> completedChallengesIds = const Value.absent(),
                Value<Map<String, List<int>>> ayahsRead = const Value.absent(),
                Value<List<int>> surahsReadIds = const Value.absent(),
                Value<List<int>> surahsListenedIds = const Value.absent(),
                Value<Map<String, List<int>>> surahsListened =
                    const Value.absent(),
                Value<int> duasAndAzkar = const Value.absent(),
                Value<int> ahadithRead = const Value.absent(),
                Value<double> readingTime = const Value.absent(),
                Value<double> listeningMinutes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserDailyProgressTableCompanion(
                id: id,
                userId: userId,
                day: day,
                totalHassanat: totalHassanat,
                dailyChallengesCompleted: dailyChallengesCompleted,
                completedChallengesIds: completedChallengesIds,
                ayahsRead: ayahsRead,
                surahsReadIds: surahsReadIds,
                surahsListenedIds: surahsListenedIds,
                surahsListened: surahsListened,
                duasAndAzkar: duasAndAzkar,
                ahadithRead: ahadithRead,
                readingTime: readingTime,
                listeningMinutes: listeningMinutes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required DateTime day,
                Value<int> totalHassanat = const Value.absent(),
                Value<int> dailyChallengesCompleted = const Value.absent(),
                required List<int> completedChallengesIds,
                required Map<String, List<int>> ayahsRead,
                required List<int> surahsReadIds,
                required List<int> surahsListenedIds,
                Value<Map<String, List<int>>> surahsListened =
                    const Value.absent(),
                Value<int> duasAndAzkar = const Value.absent(),
                Value<int> ahadithRead = const Value.absent(),
                Value<double> readingTime = const Value.absent(),
                Value<double> listeningMinutes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserDailyProgressTableCompanion.insert(
                id: id,
                userId: userId,
                day: day,
                totalHassanat: totalHassanat,
                dailyChallengesCompleted: dailyChallengesCompleted,
                completedChallengesIds: completedChallengesIds,
                ayahsRead: ayahsRead,
                surahsReadIds: surahsReadIds,
                surahsListenedIds: surahsListenedIds,
                surahsListened: surahsListened,
                duasAndAzkar: duasAndAzkar,
                ahadithRead: ahadithRead,
                readingTime: readingTime,
                listeningMinutes: listeningMinutes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserDailyProgressTableTableProcessedTableManager =
    ProcessedTableManager<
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
        BaseReferences<
          _$AppDatabase,
          $UserDailyProgressTableTable,
          UserDailyProgressEntry
        >,
      ),
      UserDailyProgressEntry,
      PrefetchHooks Function()
    >;
typedef $$UserDailyChallengesTableTableCreateCompanionBuilder =
    UserDailyChallengesTableCompanion Function({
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
typedef $$UserDailyChallengesTableTableUpdateCompanionBuilder =
    UserDailyChallengesTableCompanion Function({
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
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get challengeId => $composableBuilder(
    column: $table.challengeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionEn => $composableBuilder(
    column: $table.descriptionEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionAr => $composableBuilder(
    column: $table.descriptionAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reward => $composableBuilder(
    column: $table.reward,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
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
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get challengeId => $composableBuilder(
    column: $table.challengeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionEn => $composableBuilder(
    column: $table.descriptionEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionAr => $composableBuilder(
    column: $table.descriptionAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reward => $composableBuilder(
    column: $table.reward,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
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
    column: $table.challengeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleEn =>
      $composableBuilder(column: $table.titleEn, builder: (column) => column);

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<String> get descriptionEn => $composableBuilder(
    column: $table.descriptionEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get descriptionAr => $composableBuilder(
    column: $table.descriptionAr,
    builder: (column) => column,
  );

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

class $$UserDailyChallengesTableTableTableManager
    extends
        RootTableManager<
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
            BaseReferences<
              _$AppDatabase,
              $UserDailyChallengesTableTable,
              UserDailyChallengeEntry
            >,
          ),
          UserDailyChallengeEntry,
          PrefetchHooks Function()
        > {
  $$UserDailyChallengesTableTableTableManager(
    _$AppDatabase db,
    $UserDailyChallengesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserDailyChallengesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UserDailyChallengesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserDailyChallengesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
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
              }) => UserDailyChallengesTableCompanion(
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
          createCompanionCallback:
              ({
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
              }) => UserDailyChallengesTableCompanion.insert(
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
        ),
      );
}

typedef $$UserDailyChallengesTableTableProcessedTableManager =
    ProcessedTableManager<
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
        BaseReferences<
          _$AppDatabase,
          $UserDailyChallengesTableTable,
          UserDailyChallengeEntry
        >,
      ),
      UserDailyChallengeEntry,
      PrefetchHooks Function()
    >;
typedef $$AchievementsTableTableCreateCompanionBuilder =
    AchievementsTableCompanion Function({
      required String id,
      required int monthNumber,
      required int difficultyRank,
      required String titleEn,
      required String titleAr,
      required String descriptionEn,
      required String descriptionAr,
      required String icon,
      required String unlockRules,
      Value<int> rewardHasanat,
      Value<int> rowid,
    });
typedef $$AchievementsTableTableUpdateCompanionBuilder =
    AchievementsTableCompanion Function({
      Value<String> id,
      Value<int> monthNumber,
      Value<int> difficultyRank,
      Value<String> titleEn,
      Value<String> titleAr,
      Value<String> descriptionEn,
      Value<String> descriptionAr,
      Value<String> icon,
      Value<String> unlockRules,
      Value<int> rewardHasanat,
      Value<int> rowid,
    });

class $$AchievementsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementsTableTable> {
  $$AchievementsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthNumber => $composableBuilder(
    column: $table.monthNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficultyRank => $composableBuilder(
    column: $table.difficultyRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionEn => $composableBuilder(
    column: $table.descriptionEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionAr => $composableBuilder(
    column: $table.descriptionAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unlockRules => $composableBuilder(
    column: $table.unlockRules,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rewardHasanat => $composableBuilder(
    column: $table.rewardHasanat,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementsTableTable> {
  $$AchievementsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthNumber => $composableBuilder(
    column: $table.monthNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficultyRank => $composableBuilder(
    column: $table.difficultyRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionEn => $composableBuilder(
    column: $table.descriptionEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionAr => $composableBuilder(
    column: $table.descriptionAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unlockRules => $composableBuilder(
    column: $table.unlockRules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardHasanat => $composableBuilder(
    column: $table.rewardHasanat,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementsTableTable> {
  $$AchievementsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthNumber => $composableBuilder(
    column: $table.monthNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get difficultyRank => $composableBuilder(
    column: $table.difficultyRank,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleEn =>
      $composableBuilder(column: $table.titleEn, builder: (column) => column);

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<String> get descriptionEn => $composableBuilder(
    column: $table.descriptionEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get descriptionAr => $composableBuilder(
    column: $table.descriptionAr,
    builder: (column) => column,
  );

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get unlockRules => $composableBuilder(
    column: $table.unlockRules,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rewardHasanat => $composableBuilder(
    column: $table.rewardHasanat,
    builder: (column) => column,
  );
}

class $$AchievementsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementsTableTable,
          AchievementEntry,
          $$AchievementsTableTableFilterComposer,
          $$AchievementsTableTableOrderingComposer,
          $$AchievementsTableTableAnnotationComposer,
          $$AchievementsTableTableCreateCompanionBuilder,
          $$AchievementsTableTableUpdateCompanionBuilder,
          (
            AchievementEntry,
            BaseReferences<
              _$AppDatabase,
              $AchievementsTableTable,
              AchievementEntry
            >,
          ),
          AchievementEntry,
          PrefetchHooks Function()
        > {
  $$AchievementsTableTableTableManager(
    _$AppDatabase db,
    $AchievementsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> monthNumber = const Value.absent(),
                Value<int> difficultyRank = const Value.absent(),
                Value<String> titleEn = const Value.absent(),
                Value<String> titleAr = const Value.absent(),
                Value<String> descriptionEn = const Value.absent(),
                Value<String> descriptionAr = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> unlockRules = const Value.absent(),
                Value<int> rewardHasanat = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsTableCompanion(
                id: id,
                monthNumber: monthNumber,
                difficultyRank: difficultyRank,
                titleEn: titleEn,
                titleAr: titleAr,
                descriptionEn: descriptionEn,
                descriptionAr: descriptionAr,
                icon: icon,
                unlockRules: unlockRules,
                rewardHasanat: rewardHasanat,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int monthNumber,
                required int difficultyRank,
                required String titleEn,
                required String titleAr,
                required String descriptionEn,
                required String descriptionAr,
                required String icon,
                required String unlockRules,
                Value<int> rewardHasanat = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsTableCompanion.insert(
                id: id,
                monthNumber: monthNumber,
                difficultyRank: difficultyRank,
                titleEn: titleEn,
                titleAr: titleAr,
                descriptionEn: descriptionEn,
                descriptionAr: descriptionAr,
                icon: icon,
                unlockRules: unlockRules,
                rewardHasanat: rewardHasanat,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementsTableTable,
      AchievementEntry,
      $$AchievementsTableTableFilterComposer,
      $$AchievementsTableTableOrderingComposer,
      $$AchievementsTableTableAnnotationComposer,
      $$AchievementsTableTableCreateCompanionBuilder,
      $$AchievementsTableTableUpdateCompanionBuilder,
      (
        AchievementEntry,
        BaseReferences<
          _$AppDatabase,
          $AchievementsTableTable,
          AchievementEntry
        >,
      ),
      AchievementEntry,
      PrefetchHooks Function()
    >;
typedef $$UnlockedAchievementsTableTableCreateCompanionBuilder =
    UnlockedAchievementsTableCompanion Function({
      Value<int> id,
      required String achievementId,
      required int unlockedAt,
      Value<String?> triggerEvent,
      Value<String?> triggerValue,
    });
typedef $$UnlockedAchievementsTableTableUpdateCompanionBuilder =
    UnlockedAchievementsTableCompanion Function({
      Value<int> id,
      Value<String> achievementId,
      Value<int> unlockedAt,
      Value<String?> triggerEvent,
      Value<String?> triggerValue,
    });

class $$UnlockedAchievementsTableTableFilterComposer
    extends Composer<_$AppDatabase, $UnlockedAchievementsTableTable> {
  $$UnlockedAchievementsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerEvent => $composableBuilder(
    column: $table.triggerEvent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerValue => $composableBuilder(
    column: $table.triggerValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnlockedAchievementsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UnlockedAchievementsTableTable> {
  $$UnlockedAchievementsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerEvent => $composableBuilder(
    column: $table.triggerEvent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerValue => $composableBuilder(
    column: $table.triggerValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnlockedAchievementsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnlockedAchievementsTableTable> {
  $$UnlockedAchievementsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triggerEvent => $composableBuilder(
    column: $table.triggerEvent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triggerValue => $composableBuilder(
    column: $table.triggerValue,
    builder: (column) => column,
  );
}

class $$UnlockedAchievementsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnlockedAchievementsTableTable,
          UnlockedAchievementEntry,
          $$UnlockedAchievementsTableTableFilterComposer,
          $$UnlockedAchievementsTableTableOrderingComposer,
          $$UnlockedAchievementsTableTableAnnotationComposer,
          $$UnlockedAchievementsTableTableCreateCompanionBuilder,
          $$UnlockedAchievementsTableTableUpdateCompanionBuilder,
          (
            UnlockedAchievementEntry,
            BaseReferences<
              _$AppDatabase,
              $UnlockedAchievementsTableTable,
              UnlockedAchievementEntry
            >,
          ),
          UnlockedAchievementEntry,
          PrefetchHooks Function()
        > {
  $$UnlockedAchievementsTableTableTableManager(
    _$AppDatabase db,
    $UnlockedAchievementsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnlockedAchievementsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UnlockedAchievementsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UnlockedAchievementsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> achievementId = const Value.absent(),
                Value<int> unlockedAt = const Value.absent(),
                Value<String?> triggerEvent = const Value.absent(),
                Value<String?> triggerValue = const Value.absent(),
              }) => UnlockedAchievementsTableCompanion(
                id: id,
                achievementId: achievementId,
                unlockedAt: unlockedAt,
                triggerEvent: triggerEvent,
                triggerValue: triggerValue,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String achievementId,
                required int unlockedAt,
                Value<String?> triggerEvent = const Value.absent(),
                Value<String?> triggerValue = const Value.absent(),
              }) => UnlockedAchievementsTableCompanion.insert(
                id: id,
                achievementId: achievementId,
                unlockedAt: unlockedAt,
                triggerEvent: triggerEvent,
                triggerValue: triggerValue,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnlockedAchievementsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnlockedAchievementsTableTable,
      UnlockedAchievementEntry,
      $$UnlockedAchievementsTableTableFilterComposer,
      $$UnlockedAchievementsTableTableOrderingComposer,
      $$UnlockedAchievementsTableTableAnnotationComposer,
      $$UnlockedAchievementsTableTableCreateCompanionBuilder,
      $$UnlockedAchievementsTableTableUpdateCompanionBuilder,
      (
        UnlockedAchievementEntry,
        BaseReferences<
          _$AppDatabase,
          $UnlockedAchievementsTableTable,
          UnlockedAchievementEntry
        >,
      ),
      UnlockedAchievementEntry,
      PrefetchHooks Function()
    >;
typedef $$AchievementStateTableTableCreateCompanionBuilder =
    AchievementStateTableCompanion Function({
      Value<int> id,
      Value<int> currentMonth,
      Value<int?> monthCompletedAt,
      Value<int?> lastCheckAt,
    });
typedef $$AchievementStateTableTableUpdateCompanionBuilder =
    AchievementStateTableCompanion Function({
      Value<int> id,
      Value<int> currentMonth,
      Value<int?> monthCompletedAt,
      Value<int?> lastCheckAt,
    });

class $$AchievementStateTableTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementStateTableTable> {
  $$AchievementStateTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentMonth => $composableBuilder(
    column: $table.currentMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthCompletedAt => $composableBuilder(
    column: $table.monthCompletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCheckAt => $composableBuilder(
    column: $table.lastCheckAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementStateTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementStateTableTable> {
  $$AchievementStateTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentMonth => $composableBuilder(
    column: $table.currentMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthCompletedAt => $composableBuilder(
    column: $table.monthCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckAt => $composableBuilder(
    column: $table.lastCheckAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementStateTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementStateTableTable> {
  $$AchievementStateTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentMonth => $composableBuilder(
    column: $table.currentMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthCompletedAt => $composableBuilder(
    column: $table.monthCompletedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCheckAt => $composableBuilder(
    column: $table.lastCheckAt,
    builder: (column) => column,
  );
}

class $$AchievementStateTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementStateTableTable,
          AchievementStateEntry,
          $$AchievementStateTableTableFilterComposer,
          $$AchievementStateTableTableOrderingComposer,
          $$AchievementStateTableTableAnnotationComposer,
          $$AchievementStateTableTableCreateCompanionBuilder,
          $$AchievementStateTableTableUpdateCompanionBuilder,
          (
            AchievementStateEntry,
            BaseReferences<
              _$AppDatabase,
              $AchievementStateTableTable,
              AchievementStateEntry
            >,
          ),
          AchievementStateEntry,
          PrefetchHooks Function()
        > {
  $$AchievementStateTableTableTableManager(
    _$AppDatabase db,
    $AchievementStateTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementStateTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AchievementStateTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AchievementStateTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentMonth = const Value.absent(),
                Value<int?> monthCompletedAt = const Value.absent(),
                Value<int?> lastCheckAt = const Value.absent(),
              }) => AchievementStateTableCompanion(
                id: id,
                currentMonth: currentMonth,
                monthCompletedAt: monthCompletedAt,
                lastCheckAt: lastCheckAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentMonth = const Value.absent(),
                Value<int?> monthCompletedAt = const Value.absent(),
                Value<int?> lastCheckAt = const Value.absent(),
              }) => AchievementStateTableCompanion.insert(
                id: id,
                currentMonth: currentMonth,
                monthCompletedAt: monthCompletedAt,
                lastCheckAt: lastCheckAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementStateTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementStateTableTable,
      AchievementStateEntry,
      $$AchievementStateTableTableFilterComposer,
      $$AchievementStateTableTableOrderingComposer,
      $$AchievementStateTableTableAnnotationComposer,
      $$AchievementStateTableTableCreateCompanionBuilder,
      $$AchievementStateTableTableUpdateCompanionBuilder,
      (
        AchievementStateEntry,
        BaseReferences<
          _$AppDatabase,
          $AchievementStateTableTable,
          AchievementStateEntry
        >,
      ),
      AchievementStateEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProgressTableTableTableManager get userProgressTable =>
      $$UserProgressTableTableTableManager(_db, _db.userProgressTable);
  $$UserDailyProgressTableTableTableManager get userDailyProgressTable =>
      $$UserDailyProgressTableTableTableManager(
        _db,
        _db.userDailyProgressTable,
      );
  $$UserDailyChallengesTableTableTableManager get userDailyChallengesTable =>
      $$UserDailyChallengesTableTableTableManager(
        _db,
        _db.userDailyChallengesTable,
      );
  $$AchievementsTableTableTableManager get achievementsTable =>
      $$AchievementsTableTableTableManager(_db, _db.achievementsTable);
  $$UnlockedAchievementsTableTableTableManager get unlockedAchievementsTable =>
      $$UnlockedAchievementsTableTableTableManager(
        _db,
        _db.unlockedAchievementsTable,
      );
  $$AchievementStateTableTableTableManager get achievementStateTable =>
      $$AchievementStateTableTableTableManager(_db, _db.achievementStateTable);
}
