// import 'package:furqan/features/stats/data/models/achievement.dart';
// import 'package:furqan/features/stats/data/models/user_achievement.dart';
// import 'package:furqan/core/models/main_models/user_progress.dart';
// import 'package:furqan/features/user_data/services/user_progress_service.dart';

// class AchievementTracker {
//   final UserProgressService _userProgressService;

//   AchievementTracker(this._userProgressService);

//   /// Check user progress against achievement criteria and unlock achievements
//   /// Returns list of newly unlocked achievement IDs
//   Future<List<int>> checkAndUnlockAchievements(
//     UserProgress userProgress,
//     List<Achievement> achievements,
//     List<UserAchievement> userAchievements,
//   ) async {
//     final List<int> newlyUnlocked = [];

//     // Create a map of achievement IDs to their unlock status
//     final Map<int, bool> unlockedMap = {};
//     for (var userAchievement in userAchievements) {
//       unlockedMap[userAchievement.achievementId] = userAchievement.unlocked;
//     }

//     // Check each achievement
//     for (var achievement in achievements) {
//       // Skip if already unlocked
//       if (unlockedMap[achievement.id] == true) {
//         continue;
//       }

//       // Check if achievement criteria is met
//       if (_checkAchievementCriteria(achievement, userProgress)) {
//         // Unlock the achievement
//         await _userProgressService.unlockAchievement(
//           userProgress.userId,
//           achievement.id,
//         );
//         newlyUnlocked.add(achievement.id);
//       }
//     }

//     return newlyUnlocked;
//   }

//   /// Check if a specific achievement's criteria is met based on the achievement table
//   bool _checkAchievementCriteria(
//     Achievement achievement,
//     UserProgress userProgress,
//   ) {
//     final title = achievement.title.toLowerCase();
//     final description = achievement.description.toLowerCase();

//     // 1. First Steps - "Read your first surah"
//     if (title.contains('first steps') || description.contains('first surah')) {
//       return userProgress.surahsRead >= 1;
//     }

//     // 2. Consistent Reader - "7 day reading surahs"
//     if (title.contains('consistent reader') ||
//         description.contains('7 day reading')) {
//       // This likely means reading for 7 consecutive days
//       return userProgress.currentStreak >= 7;
//     }

//     // 3. Surah Master - "Complete 20 Surahs"
//     if (title.contains('surah master') ||
//         description.contains('complete 20 surahs')) {
//       return userProgress.surahsRead >= 20;
//     }

//     // 4. Night Reader - "Read after Isha prayer"
//     // This would require tracking reading time/prayer time correlation
//     // For now, we can't determine this from current user progress data
//     // You would need to add a field like 'night_readings' to track this
//     if (title.contains('night reader')) {
//       // TODO: Implement when night reading tracking is added
//       return false;
//     }

//     // 5. Challenge Champion - "Complete 50 challenges"
//     if (title.contains('challenge champion') ||
//         description.contains('50 challenges')) {
//       // Count completed daily challenges
//       int completedChallenges = 0;
//       userProgress.dailyChallenges.forEach((date, challenges) {
//         challenges.forEach((challengeId, status) {
//           if (status == 1) {
//             // Assuming 1 means completed
//             completedChallenges++;
//           }
//         });
//       });
//       return completedChallenges >= 50;
//     }

//     // 6. Duas Master - "Recite 100 Duas"
//     if (title.contains('duas master') || description.contains('100 duas')) {
//       return userProgress.duasRecited >= 100;
//     }

//     // 7. Dhikr Champion - "Complete 1000 Dhikr"
//     if (title.contains('dhikr champion') ||
//         title.contains('dhikr champion') ||
//         description.contains('1000 dhikr')) {
//       return userProgress.zikrCount >= 1000;
//     }

//     // 8. Devoted Reader - "30 day streak"
//     if (title.contains('devoted reader') ||
//         description.contains('30 day streak')) {
//       return userProgress.currentStreak >= 30;
//     }

//     // Fallback: Try to parse numbers from description for generic matching
//     return _tryGenericMatch(description, userProgress);
//   }

//   /// Generic fallback matcher for achievements with numeric criteria
//   bool _tryGenericMatch(String description, UserProgress userProgress) {
//     // Surah reading
//     if (description.contains('surah')) {
//       final match = RegExp(r'(\d+)\s+surah').firstMatch(description);
//       if (match != null) {
//         final required = int.parse(match.group(1)!);
//         return userProgress.surahsRead >= required;
//       }
//     }

//     // Streak
//     if (description.contains('streak') || description.contains('day')) {
//       final match = RegExp(r'(\d+)\s+day').firstMatch(description);
//       if (match != null) {
//         final required = int.parse(match.group(1)!);
//         return userProgress.currentStreak >= required;
//       }
//     }

//     // Duas
//     if (description.contains('dua')) {
//       final match = RegExp(r'(\d+)\s+dua').firstMatch(description);
//       if (match != null) {
//         final required = int.parse(match.group(1)!);
//         return userProgress.duasRecited >= required;
//       }
//     }

//     // Dhikr/Zikr
//     if (description.contains('dhikr') || description.contains('zikr')) {
//       final match = RegExp(r'(\d+)\s+(?:dhikr|zikr)').firstMatch(description);
//       if (match != null) {
//         final required = int.parse(match.group(1)!);
//         return userProgress.zikrCount >= required;
//       }
//     }

//     // Challenges
//     if (description.contains('challenge')) {
//       final match = RegExp(r'(\d+)\s+challenge').firstMatch(description);
//       if (match != null) {
//         final required = int.parse(match.group(1)!);
//         int completedChallenges = 0;
//         userProgress.dailyChallenges.forEach((date, challenges) {
//           challenges.forEach((challengeId, status) {
//             if (status == 1) {
//               completedChallenges++;
//             }
//           });
//         });
//         return completedChallenges >= required;
//       }
//     }

//     return false;
//   }
// }
