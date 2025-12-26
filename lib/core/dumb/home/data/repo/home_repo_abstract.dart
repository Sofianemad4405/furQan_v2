import 'package:furqan/core/dumb/home/data/models/daily_challenge_view.dart';
import 'package:furqan/core/dumb/home/data/models/user_daily_progress.dart';

abstract class HomeRepository {
  Future<UserDailyProgress> getTodayDailyProgress();
  Future<List<DailyChallengeView>> getTodayDailyChallenges();
  Future<void> updateDailyChallengeProgress({
    required int challengeId,
    required int newProgress,
  });
  Future<void> applyUserActivity({required String type, required int amount});
}
