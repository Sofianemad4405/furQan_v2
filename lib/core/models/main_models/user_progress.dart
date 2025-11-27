import 'package:furqan/features/home/presentation/models/today_stats.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_progress.g.dart';

@JsonSerializable(explicitToJson: true)
class UserProgress {
  @JsonKey(name: 'user_id')
  final String userId;

  @JsonKey(name: 'total_hassanat')
  final int totalHassanat;

  @JsonKey(name: 'surahs_read')
  final int surahsRead;

  @JsonKey(name: 'reading_minutes')
  final int readingMinutes;

  @JsonKey(name: 'duas_recited')
  final int duasRecited;

  @JsonKey(name: 'zikr_count')
  final int zikrCount;

  @JsonKey(name: 'ayahs_read')
  final int ayahsRead;

  @JsonKey(name: 'current_streak')
  final int currentStreak;

  @JsonKey(name: 'best_streak')
  final int bestStreak;

  @JsonKey(name: 'surahs_read_ids')
  final List<int> surahsReadIds;

  @JsonKey(
    name: 'today_challenges',
    fromJson: _parseDailyChallenges,
    toJson: _dailyChallengesToJson,
  )
  final Map<String, Map<String, int>> dailyChallenges;

  @JsonKey(
    name: 'weekly_hassanat',
    fromJson: _parseWeeklyHassanat,
    toJson: _weeklyHassanatToJson,
  )
  final Map<String, TodayStats> weeklyHassanat;

  @JsonKey(name: 'liked_ayahs')
  final Map<String, dynamic> likedAyahs;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  UserProgress({
    this.userId = "",
    this.totalHassanat = 0,
    this.surahsRead = 0,
    this.readingMinutes = 0,
    this.duasRecited = 0,
    this.zikrCount = 0,
    this.ayahsRead = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.surahsReadIds = const [],
    this.dailyChallenges = const {},
    this.weeklyHassanat = const {},
    this.likedAyahs = const {},
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Custom parsers for complex types
  static Map<String, Map<String, int>> _parseDailyChallenges(dynamic raw) {
    final Map<String, Map<String, int>> out = {};
    if (raw is Map) {
      raw.forEach((k, v) {
        if (v is Map) {
          out[k.toString()] = v.map<String, int>((ik, iv) {
            final intVal = (iv is num)
                ? iv.toInt()
                : int.tryParse(iv?.toString() ?? '') ?? 0;
            return MapEntry(ik.toString(), intVal);
          });
        }
      });
    }
    return out;
  }

  static Map<String, dynamic> _dailyChallengesToJson(
    Map<String, Map<String, int>> challenges,
  ) {
    return challenges.map(
      (k, v) => MapEntry(k, v.map((ik, iv) => MapEntry(ik.toString(), iv))),
    );
  }

  static Map<String, TodayStats> _parseWeeklyHassanat(dynamic raw) {
    final Map<String, TodayStats> out = {};
    if (raw is Map) {
      raw.forEach((k, v) {
        if (v is Map) {
          out[k.toString()] = TodayStats.fromJson(v.cast<String, dynamic>());
        } else {
          out[k.toString()] = TodayStats.fromJson({});
        }
      });
    }
    return out;
  }

  static Map<String, dynamic> _weeklyHassanatToJson(
    Map<String, TodayStats> weekly,
  ) {
    return weekly.map((k, v) => MapEntry(k, v.toJson()));
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) =>
      _$UserProgressFromJson(json);

  Map<String, dynamic> toJson() => _$UserProgressToJson(this);

  UserProgress copyWith({
    String? userId,
    int? totalHassanat,
    int? surahsRead,
    int? readingMinutes,
    int? duasRecited,
    int? zikrCount,
    int? ayahsRead,
    int? currentStreak,
    int? bestStreak,
    List<int>? surahsReadIds,
    Map<String, Map<String, int>>? dailyChallenges,
    Map<String, TodayStats>? weeklyHassanat,
    Map<String, dynamic>? likedAyahs,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProgress(
      userId: userId ?? this.userId,
      totalHassanat: totalHassanat ?? this.totalHassanat,
      surahsRead: surahsRead ?? this.surahsRead,
      readingMinutes: readingMinutes ?? this.readingMinutes,
      duasRecited: duasRecited ?? this.duasRecited,
      zikrCount: zikrCount ?? this.zikrCount,
      ayahsRead: ayahsRead ?? this.ayahsRead,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      surahsReadIds: surahsReadIds ?? this.surahsReadIds,
      dailyChallenges: dailyChallenges ?? this.dailyChallenges,
      weeklyHassanat: weeklyHassanat ?? this.weeklyHassanat,
      likedAyahs: likedAyahs ?? this.likedAyahs,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
