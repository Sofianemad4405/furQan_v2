// // GENERATED CODE - DO NOT MODIFY BY HAND

// part of 'user_progress.dart';

// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************

// UserProgress _$UserProgressFromJson(Map<String, dynamic> json) => UserProgress(
//       userId: json['user_id'] as String? ?? "",
//       totalHassanat: (json['total_hassanat'] as num?)?.toInt() ?? 0,
//       surahsRead: (json['surahs_read'] as num?)?.toInt() ?? 0,
//       readingMinutes: (json['reading_minutes'] as num?)?.toInt() ?? 0,
//       duasRecited: (json['duas_recited'] as num?)?.toInt() ?? 0,
//       zikrCount: (json['zikr_count'] as num?)?.toInt() ?? 0,
//       ayahsRead: (json['ayahs_read'] as num?)?.toInt() ?? 0,
//       currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
//       bestStreak: (json['best_streak'] as num?)?.toInt() ?? 0,
//       surahsReadIds: (json['surahs_read_ids'] as List<dynamic>?)
//               ?.map((e) => (e as num).toInt())
//               .toList() ??
//           const [],
//       dailyChallenges: json['today_challenges'] == null
//           ? const {}
//           : UserProgress._parseDailyChallenges(json['today_challenges']),
//       weeklyHassanat: json['weekly_hassanat'] == null
//           ? const {}
//           : UserProgress._parseWeeklyHassanat(json['weekly_hassanat']),
//       likedAyahs: json['liked_ayahs'] as Map<String, dynamic>? ?? const {},
//       createdAt: json['created_at'] == null
//           ? null
//           : DateTime.parse(json['created_at'] as String),
//       updatedAt: json['updated_at'] == null
//           ? null
//           : DateTime.parse(json['updated_at'] as String),
//     );

// Map<String, dynamic> _$UserProgressToJson(UserProgress instance) =>
//     <String, dynamic>{
//       'user_id': instance.userId,
//       'total_hassanat': instance.totalHassanat,
//       'surahs_read': instance.surahsRead,
//       'reading_minutes': instance.readingMinutes,
//       'duas_recited': instance.duasRecited,
//       'zikr_count': instance.zikrCount,
//       'ayahs_read': instance.ayahsRead,
//       'current_streak': instance.currentStreak,
//       'best_streak': instance.bestStreak,
//       'surahs_read_ids': instance.surahsReadIds,
//       'today_challenges':
//           UserProgress._dailyChallengesToJson(instance.dailyChallenges),
//       'weekly_hassanat':
//           UserProgress._weeklyHassanatToJson(instance.weeklyHassanat),
//       'liked_ayahs': instance.likedAyahs,
//       'created_at': instance.createdAt.toIso8601String(),
//       'updated_at': instance.updatedAt.toIso8601String(),
//     };
