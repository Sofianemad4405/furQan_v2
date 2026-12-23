import 'package:furqan/features/home/domain/entities/daily_challenge_view.dart';
import 'package:furqan/features/home/data/models/user_daily_progress.dart';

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

  /// Mark a challenge as completed and increment the challengesCompleted counter
  Future<void> markChallengeCompleted({
    required int challengeId,
    required int reward,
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
