// import 'dart:developer';
// import 'dart:io';

// import 'package:furqan/features/home/presentation/models/today_stats.dart';
// import 'package:furqan/features/stats/data/models/achievement.dart';
// import 'package:furqan/features/stats/data/models/user_achievement.dart';
// import 'package:furqan/features/stats/data/models/weekly_progress.dart';
// import 'package:furqan/features/user_data/controller/user_controller_abstract.dart';
// import 'package:furqan/features/user_data/models/daily_challenge_model.dart';
// import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
// import 'package:furqan/core/models/main_models/user_progress.dart';
// import 'package:furqan/features/user_data/services/user_progress_service.dart';

// class UserDataController implements UserControllerAbstract {
//   final UserProgressService _userProgressService;
//   UserDataController(this._userProgressService);

//   @override
//   Future<void> updateUserProgress(
//     String userId,
//     Map<String, dynamic> updates,
//   ) async {
//     try {
//       log("updating");
//       await _userProgressService.updateUserProgress(userId, updates);
//     } on Exception catch (e) {
//       log("updating failed $e");
//     }
//   }

//   @override
//   Future<UserProgress> getUserProgress(String userId) async {
//     try {
//       return _userProgressService.fetchUserProgress(userId);
//     } on Exception catch (e) {
//       throw Exception('Failed to get user progress: $e');
//     }
//   }

//   @override
//   Future<List<DailyChallengeModel>> getDailyChallenges() async {
//     try {
//       return await _userProgressService.fetchDailyChallenges();
//     } catch (e) {
//       throw Exception('Failed to get daily challenges: $e');
//     }
//   }

//   @override
//   Future<UserDailyChallenge?> getTodayUserChallenges(String userId) async {
//     try {
//       return await _userProgressService.fetchTodayUserChallenges(userId);
//     } on Exception catch (e) {
//       throw Exception('Failed to get today user challenges: $e');
//     }
//   }

//   Future<void> updateChallengeProgress(
//     String userDailyChallengeId,
//     int challengeId,
//     int newCompleted,
//   ) async {
//     try {
//       await _userProgressService.updateChallengeProgress(
//         userDailyChallengeId,
//         challengeId,
//         newCompleted,
//       );
//     } catch (e) {
//       throw Exception('Failed to update challenge progress: $e');
//     }
//   }

//   @override
//   Future<List<UserAchievement>> getUserAchievements(String userId) async {
//     try {
//       return await _userProgressService.fetchUserAchievements(userId);
//     } on Exception catch (e) {
//       throw Exception('Failed to get user achievements: $e');
//     }
//   }

//   @override
//   Future<List<Achievement>> getAchievementsMetaData() async {
//     try {
//       return await _userProgressService.fetchAchievements();
//     } on Exception catch (e) {
//       throw Exception('Failed to get achievements: $e');
//     }
//   }

//   @override
//   Future<void> unlockAchievement(String userId, int achievementId) async {
//     try {
//       await _userProgressService.unlockAchievement(userId, achievementId);
//     } catch (e) {
//       throw Exception('Failed to unlock achievement: $e');
//     }
//   }

//   @override
//   Future<List<WeeklyProgress>> getUserWeeklyProgress(String userId) async {
//     try {
//       return await _userProgressService.fetchUserWeeklyProgress(userId);
//     } on Exception catch (e) {
//       throw Exception('Failed to get user weekly progress: $e');
//     }
//   }

//   @override
//   Future<TodayStats> getUserTodayStats(String userId) async {
//     try {
//       return await _userProgressService.fetchUserTodayStats(userId);
//     } catch (e) {
//       throw Exception('Failed to get user today stats: $e');
//     }
//   }

//   Future<String> uploadProfileImage(String userId, File imageFile) async {
//     try {
//       return await _userProgressService.uploadProfileImage(userId, imageFile);
//     } catch (e) {
//       throw Exception('Failed to upload profile image: $e');
//     }
//   }

//   Future<void> updateUserProfileImage(String userId, String imageUrl) async {
//     try {
//       await _userProgressService.updateUserProfileImage(userId, imageUrl);
//     } catch (e) {
//       throw Exception('Failed to update user profile image: $e');
//     }
//   }
// }
