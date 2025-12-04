import 'dart:developer';
import 'dart:io';
import 'dart:math' hide log;

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/home/presentation/models/today_stats.dart';
import 'package:furqan/features/stats/data/models/achievement.dart';
import 'package:furqan/features/stats/data/models/user_achievement.dart';
import 'package:furqan/features/stats/data/models/weekly_progress.dart';
import 'package:furqan/features/stats/data/utils/helpers.dart';
import 'package:furqan/features/user_data/models/daily_challenge_model.dart';
import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/features/user_data/services/user_progress_service_abstract.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProgressService implements UserProgressServiceAbstract {
  final supabase = sl<SupabaseClient>();

  @override
  Future<void> updateUserProgress(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    await supabase.from('user_progress').update(updates).eq('user_id', userId);
  }

  @override
  Future<UserProgress> fetchUserProgress(String userId) async {
    final result = await supabase
        .from('user_progress')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    // Fetch profile image from users table
    final userResult = await supabase
        .from('users')
        .select('profile_image')
        .eq('id', userId)
        .maybeSingle();

    String? profileImage;
    if (userResult != null && userResult['profile_image'] != null) {
      final String path = userResult['profile_image'];
      if (!path.startsWith('http')) {
        profileImage = supabase.storage.from('avatars').getPublicUrl(path);
      } else {
        profileImage = path;
      }
    }

    if (result == null) {
      final defaultProgress = UserProgress(userId: userId).toJson();

      final inserted = await supabase
          .from('user_progress')
          .insert(defaultProgress)
          .select()
          .maybeSingle();
      // log('inserted: $inserted');

      final data = Map<String, dynamic>.from(inserted!);
      if (profileImage != null) {
        data['profile_image'] = profileImage;
      }
      return UserProgress.fromJson(data);
    }

    final data = Map<String, dynamic>.from(result);
    if (profileImage != null) {
      data['profile_image'] = profileImage;
    }
    return UserProgress.fromJson(data);
  }

  @override
  Future<List<UserDailyChallenge>> fetchUserDailyChallengesProgress(
    String userId,
  ) async {
    final result = await supabase
        .from('user_daily_challenges')
        .select()
        .eq('user_id', userId);
    return result.map((e) => UserDailyChallenge.fromJson(e)).toList();
  }

  Future<void> updateUserDailyChallengeProgress(
    String challengeId,
    int newCompleted,
  ) async {
    await supabase
        .from('user_daily_challenges')
        .update({'completed': newCompleted})
        .eq('id', challengeId);
  }

  @override
  Future<List<DailyChallengeModel>> fetchDailyChallenges() async {
    // 1. هات كل التشالنجز
    final result = await supabase.from('daily_challenges').select();
    final all = result.map((e) => DailyChallengeModel.fromJson(e)).toList();

    // 2. seed ثابت لكل يوم
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final random = Random(seed);

    // 3. shuffle ثابت
    all.shuffle(random);
    log("my dailies ${all.toString()}");
    log(all.length.toString());

    // 4. رجّع 3 فقط
    final count = all.length >= 3 ? 3 : all.length;
    return all.take(count).toList();
  }

  @override
  Future<List<Achievement>> fetchAchievements() async {
    final result = await supabase.from('achievements').select();
    return result.map((e) => Achievement.fromJson(e)).toList();
  }

  @override
  Future<List<UserAchievement>> fetchUserAchievements(String userId) async {
    final result = await supabase
        .from('user_achievements')
        .select()
        .eq('user_id', userId);
    return result.map((e) => UserAchievement.fromJson(e)).toList();
  }

  @override
  Future<void> unlockAchievement(String userId, int achievementId) async {
    // Check if already unlocked
    final existing = await supabase
        .from('user_achievements')
        .select()
        .eq('user_id', userId)
        .eq('achievement_id', achievementId)
        .maybeSingle();

    if (existing != null && existing['unlocked'] == true) {
      // Already unlocked, do nothing
      return;
    }

    if (existing != null) {
      // Update existing record
      await supabase
          .from('user_achievements')
          .update({
            'unlocked': true,
            'unlocked_at': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId)
          .eq('achievement_id', achievementId);
    } else {
      // Insert new record
      await supabase.from('user_achievements').insert({
        'user_id': userId,
        'achievement_id': achievementId,
        'unlocked': true,
        'unlocked_at': DateTime.now().toIso8601String(),
      });
    }
  }

  @override
  Future<List<WeeklyProgress>> fetchUserWeeklyProgress(String userId) async {
    try {
      final response = await supabase
          .from('user_progress')
          .select('weekly_hassanat')
          .eq('user_id', userId)
          .single();

      final Map<String, dynamic> weeklyData = response['weekly_hassanat'] ?? {};

      List<WeeklyProgress> weeklyProgress = [];

      for (int i = 6; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i));
        final formattedDate =
            "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";

        final data = weeklyData[formattedDate];

        weeklyProgress.add(
          WeeklyProgress(
            day: data?['day_name'] ?? _getDayName(date),
            hasanat: data?['hassanat'] ?? 0,
            time: data?['time'] ?? 0,
          ),
        );
      }

      return weeklyProgress;
    } catch (e) {
      print("Error fetching weekly progress: $e");
      return [];
    }
  }

  String _getDayName(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  @override
  Future<TodayStats> fetchUserTodayStats(String userId) async {
    final response = await supabase
        .from('user_progress')
        .select('weekly_hassanat')
        .eq('user_id', userId)
        .single();

    final Map<String, dynamic> weeklyData = response['weekly_hassanat'] ?? {};
    final todayKey = getTodayKey();
    final todayData = weeklyData[todayKey] ?? {};

    return TodayStats.fromJson({
      'hassanat': todayData['hassanat'] ?? 0,
      'reading_minutes': todayData['reading_minutes'] ?? 0,
      'surahs_read': todayData['surahs_read'] ?? 0,
    });
  }

  Future<String> uploadProfileImage(String userId, File imageFile) async {
    final fileExt = imageFile.path.split('.').last;
    final fileName =
        '$userId/profile_image_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final filePath = fileName;

    await supabase.storage
        .from('avatars')
        .upload(
          filePath,
          imageFile,
          fileOptions: const FileOptions(upsert: true),
        );
    await supabase
        .from('users')
        .update({'profile_image': filePath})
        .eq('id', userId);

    // Use getPublicUrl for public buckets
    final imageUrl = supabase.storage.from('avatars').getPublicUrl(filePath);
    return imageUrl;
  }

  Future<void> updateUserProfileImage(String userId, String imageUrl) async {
    await supabase
        .from('users')
        .update({'profile_image': imageUrl})
        .eq('id', userId);
  }
}
