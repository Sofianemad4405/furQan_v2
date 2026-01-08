import 'package:furqan/core/dumb/home/data/models/daily_challenge_view.dart';
import 'package:furqan/core/dumb/home/data/models/user_daily_progress.dart';

abstract class HomeRepository {
  Future<UserDailyProgress> getTodayDailyProgress();

  /// Get today's daily challenges (uses cache if available)
  Future<List<DailyChallengeView>> getTodayDailyChallenges();

  /// Force refresh daily challenges from server (bypasses cache)
  Future<List<DailyChallengeView>> refreshDailyChallenges();

  Future<void> updateDailyChallengeProgress({
    required int challengeId,
    required int newProgress,
  });

  /// Apply user activity using the new payload-based RPC
  /// activityType: 'read_ayah', 'finish_surah', 'zikr', 'dua', 'reading_time', 'listening_time'
  Future<void> applyUserActivity({
    required String activityType,
    required Map<String, dynamic> payload,
  });

  Stream<UserDailyProgress> watchTodayProgress();
  Stream<List<DailyChallengeView>> watchTodayChallenges();
}
