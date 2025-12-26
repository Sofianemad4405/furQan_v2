import 'dart:developer';

import 'package:furqan/core/dumb/home/data/models/daily_challenge_view.dart';
import 'package:furqan/core/dumb/home/data/models/user_daily_progress.dart';
import 'package:furqan/core/dumb/home/data/repo/home_repo_abstract.dart';
import 'package:furqan/core/failures/home_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeRepositoryImpl implements HomeRepository {
  final SupabaseClient _supabase;

  HomeRepositoryImpl(this._supabase);

  @override
  Future<UserDailyProgress> getTodayDailyProgress() async {
    try {
      final res = await _supabase.rpc('get_today_stats');

      final data = (res as List).first as Map<String, dynamic>;

      return UserDailyProgress.fromJson(data);
    } catch (e) {
      log("koko ${e.toString()}");
      throw HomeFailure('Failed to load daily progress $e');
    }
  }

  @override
  Future<List<DailyChallengeView>> getTodayDailyChallenges() async {
    try {
      final res = await _supabase.rpc('get_or_create_today_daily_challenges');

      final list = res as List;

      return list
          .map((e) => DailyChallengeView.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log("kokooo ${e.toString()}");
      throw HomeFailure('Failed to load daily challenges $e');
    }
  }

  @override
  Future<void> applyUserActivity({
    required String type,
    required int amount,
  }) async {
    try {
      await _supabase.rpc(
        'apply_user_activity',
        params: {'activity_type': type, 'inc': amount},
      );
    } catch (e) {
      log("kokooo ${e.toString()}");
      throw HomeFailure('Failed to apply activity $e');
    }
  }

  @override
  Future<void> updateDailyChallengeProgress({
    required int challengeId,
    required int newProgress,
  }) async {
    await _supabase.rpc(
      'update_daily_challenge_progress',
      params: {'p_challenge_id': challengeId, 'p_progress': newProgress},
    );
  }
}
