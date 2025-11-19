import 'package:furqan/features/home/presentation/models/today_stats.dart';

class UserProgress {
  final String userId;
  final int totalHassanat;
  final int surahsRead;
  final int readingMinutes;
  final int duasRecited;
  final int zikrCount;
  final int ayahsRead;
  final int currentStreak;
  final int bestStreak;
  final List<int> surahsReadIds;
  final Map<String, Map<String, int>> dailyChallenges;
  final Map<String, TodayStats> weeklyHassanat;
  final bool showTranslation;
  final String fontSize;
  final String arabicFont;
  final String selectedReciterId;
  final bool autoPlay;
  final bool notificationsPrayer;
  final bool notificationsReading;
  final bool notificationsChallenges;

  final String? userName;
  final String? email;
  final String? bio;
  final Map<String, dynamic> likedAyahs;
  final String? profileImage;
  final DateTime createdAt;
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
    this.profileImage,
    this.userName,
    this.email,
    this.bio,
    this.showTranslation = true,
    this.fontSize = 'medium',
    this.arabicFont = 'amiri',
    this.selectedReciterId = '1',
    this.autoPlay = true,
    this.notificationsPrayer = true,
    this.notificationsReading = true,
    this.notificationsChallenges = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // ---------------------- COPYWITH ----------------------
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
    String? profileImage,
    String? userName,
    String? email,
    String? bio,
    bool? showTranslation,
    String? fontSize,
    String? arabicFont,
    String? selectedReciterId,
    bool? autoPlay,
    bool? notificationsPrayer,
    bool? notificationsReading,
    bool? notificationsChallenges,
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
      profileImage: profileImage ?? this.profileImage,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      showTranslation: showTranslation ?? this.showTranslation,
      fontSize: fontSize ?? this.fontSize,
      arabicFont: arabicFont ?? this.arabicFont,
      selectedReciterId: selectedReciterId ?? this.selectedReciterId,
      autoPlay: autoPlay ?? this.autoPlay,
      notificationsPrayer: notificationsPrayer ?? this.notificationsPrayer,
      notificationsReading: notificationsReading ?? this.notificationsReading,
      notificationsChallenges:
          notificationsChallenges ?? this.notificationsChallenges,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // ---------------------- FROM JSON ----------------------
  factory UserProgress.fromJson(Map<String, dynamic> json) {
    Map<String, Map<String, int>> _parseDaily(dynamic raw) {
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

    Map<String, TodayStats> _parseWeekly(dynamic raw) {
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

    DateTime _parseDate(dynamic raw, DateTime fallback) {
      if (raw == null) return fallback;
      try {
        return DateTime.parse(raw.toString());
      } catch (_) {
        return fallback;
      }
    }

    return UserProgress(
      userId: (json['user_id'] ?? '').toString(),
      totalHassanat: (json['total_hassanat'] is num)
          ? (json['total_hassanat'] as num).toInt()
          : int.tryParse((json['total_hassanat'] ?? '0').toString()) ?? 0,
      surahsRead: (json['surahs_read'] is num)
          ? (json['surahs_read'] as num).toInt()
          : int.tryParse((json['surahs_read'] ?? '0').toString()) ?? 0,
      readingMinutes: (json['reading_minutes'] is num)
          ? (json['reading_minutes'] as num).toInt()
          : int.tryParse((json['reading_minutes'] ?? '0').toString()) ?? 0,
      duasRecited: (json['duas_recited'] is num)
          ? (json['duas_recited'] as num).toInt()
          : int.tryParse((json['duas_recited'] ?? '0').toString()) ?? 0,
      zikrCount: (json['zikr_count'] is num)
          ? (json['zikr_count'] as num).toInt()
          : int.tryParse((json['zikr_count'] ?? '0').toString()) ?? 0,
      ayahsRead: (json['ayahs_read'] is num)
          ? (json['ayahs_read'] as num).toInt()
          : int.tryParse((json['ayahs_read'] ?? '0').toString()) ?? 0,
      currentStreak: (json['current_streak'] is num)
          ? (json['current_streak'] as num).toInt()
          : int.tryParse((json['current_streak'] ?? '0').toString()) ?? 0,
      bestStreak: (json['best_streak'] is num)
          ? (json['best_streak'] as num).toInt()
          : int.tryParse((json['best_streak'] ?? '0').toString()) ?? 0,
      surahsReadIds:
          (json['surahs_read_ids'] as List<dynamic>?)
              ?.map(
                (e) => (e is num)
                    ? e.toInt()
                    : int.tryParse(e?.toString() ?? '') ?? 0,
              )
              .toList() ??
          [],
      dailyChallenges: _parseDaily(json['today_challenges']),
      weeklyHassanat: _parseWeekly(json['weekly_hassanat']),
      likedAyahs: Map<String, dynamic>.from(json['liked_ayahs'] ?? {}),
      profileImage: json['profile_image']?.toString(),
      userName: json['user_name']?.toString(),
      email: json['email']?.toString(),
      bio: json['bio']?.toString(),
      showTranslation: json['show_translation'] ?? true,
      fontSize: json['font_size'] ?? 'medium',
      arabicFont: json['arabic_font'] ?? 'amiri',
      selectedReciterId: json['selected_reciter_id'] ?? '1',
      autoPlay: json['auto_play'] ?? true,
      notificationsPrayer: json['notifications_prayer'] ?? true,
      notificationsReading: json['notifications_reading'] ?? true,
      notificationsChallenges: json['notifications_challenges'] ?? false,
      createdAt: _parseDate(json['created_at'], DateTime.now()),
      updatedAt: _parseDate(json['updated_at'], DateTime.now()),
    );
  }

  // ---------------------- TO JSON ----------------------
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'total_hassanat': totalHassanat,
      'surahs_read': surahsRead,
      'reading_minutes': readingMinutes,
      'duas_recited': duasRecited,
      'zikr_count': zikrCount,
      'ayahs_read': ayahsRead,
      'current_streak': currentStreak,
      'best_streak': bestStreak,
      'surahs_read_ids': surahsReadIds,
      'today_challenges': dailyChallenges.map(
        (k, v) => MapEntry(k, v.map((ik, iv) => MapEntry(ik.toString(), iv))),
      ),
      'weekly_hassanat': weeklyHassanat.map((k, v) => MapEntry(k, v.toJson())),
      'liked_ayahs': likedAyahs,
      'profile_image': profileImage,
      'user_name': userName,
      'email': email,
      'bio': bio,
      'show_translation': showTranslation,
      'font_size': fontSize,
      'arabic_font': arabicFont,
      'selected_reciter_id': selectedReciterId,
      'auto_play': autoPlay,
      'notifications_prayer': notificationsPrayer,
      'notifications_reading': notificationsReading,
      'notifications_challenges': notificationsChallenges,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
