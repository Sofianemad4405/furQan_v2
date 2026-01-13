import 'dart:developer';

import 'package:furqan/core/dumb/home/data/data_sources/daily_challenges_cache.dart';
import 'package:furqan/core/dumb/home/data/models/daily_challenge_view.dart';
import 'package:furqan/core/dumb/home/data/models/user_daily_progress.dart';
import 'package:furqan/core/dumb/home/data/repo/home_repo_abstract.dart';
import 'package:furqan/core/failures/home_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeRepositoryImpl implements HomeRepository {
  final SupabaseClient _supabase;
  final DailyChallengesCache _cache;

  HomeRepositoryImpl(this._supabase, this._cache);

  @override
  Future<UserDailyProgress> getTodayDailyProgress() async {
    try {
      final res = await _supabase.rpc('get_today_stats');

      final data = (res as List).first as Map<String, dynamic>;

      return UserDailyProgress.fromJson(data);
    } catch (e) {
      log("Error getting today daily progress: ${e.toString()}");
      throw HomeFailure('Failed to load daily progress $e');
    }
  }

  @override
  Future<List<DailyChallengeView>> getTodayDailyChallenges() async {
    try {
      // Check cache first
      final cachedChallenges = await _cache.getCachedChallenges();
      if (cachedChallenges != null) {
        log('📦 [getTodayDailyChallenges] Using cached challenges');
        return cachedChallenges;
      }

      // Cache miss - fetch from Supabase
      log('🌐 [getTodayDailyChallenges] Cache miss - fetching from Supabase');
      return await _fetchAndCacheChallenges();
    } catch (e) {
      log("Error getting today daily challenges: ${e.toString()}");
      throw HomeFailure('Failed to load daily challenges $e');
    }
  }

  @override
  Future<List<DailyChallengeView>> refreshDailyChallenges() async {
    try {
      log('🔄 [refreshDailyChallenges] Force refreshing from Supabase');
      await _cache.clearCache();
      return await _fetchAndCacheChallenges();
    } catch (e) {
      log("🔴 [refreshDailyChallenges] Error: ${e.toString()}");
      throw HomeFailure('Failed to refresh daily challenges $e');
    }
  }

  /// Fetch challenges from Supabase and cache them
  Future<List<DailyChallengeView>> _fetchAndCacheChallenges() async {
    final res = await _supabase.rpc('get_or_create_today_daily_challenges');

    final list = res as List;

    final challenges = list
        .map((e) => DailyChallengeView.fromJson(e as Map<String, dynamic>))
        .take(6) // Limit to 6 challenges as requested
        .toList();

    // Cache the fetched challenges
    await _cache.cacheChallenges(challenges);
    log('💾 [_fetchAndCacheChallenges] Cached ${challenges.length} challenges');

    return challenges;
  }

  @override
  Future<void> applyUserActivity({
    required String activityType,
    required Map<String, dynamic> payload,
  }) async {
    try {
      log(
        "🟡 [applyUserActivity] Calling RPC with type: $activityType, payload: $payload",
      );
      await _supabase.rpc(
        'apply_user_activity',
        params: {'activity_type': activityType, 'payload': payload},
      );
      log("🟢 [applyUserActivity] RPC completed successfully");
    } catch (e) {
      log("🔴 [applyUserActivity] Error: ${e.toString()}");
      throw HomeFailure('Failed to apply activity $e');
    }
  }

  @override
  Future<void> updateDailyChallengeProgress({
    required int challengeId,
    required int newProgress,
  }) async {
    // Update cache first for instant UI feedback
    await _cache.updateChallengeProgress(challengeId, newProgress);

    await _supabase.rpc(
      'update_daily_challenge_progress',
      params: {'p_challenge_id': challengeId, 'p_progress': newProgress},
    );
  }

  @override
  Stream<UserDailyProgress> watchTodayProgress() {
    return Stream.fromFuture(getTodayDailyProgress());
  }

  @override
  Stream<List<DailyChallengeView>> watchTodayChallenges() {
    return Stream.fromFuture(getTodayDailyChallenges());
  }
}
