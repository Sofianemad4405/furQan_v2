// import 'dart:async';

// import '../models/daily_challenge_meta.dart';
// import '../models/daily_challenge_progress.dart';
// import '../models/daily_challenge_view.dart';
// import '../models/user_progress.dart';
// import 'home_repository.dart';

// class HomeRepositoryMock implements HomeRepository {
//   @override
//   Future<UserProgress> getUserProgress() async {
//     await Future.delayed(const Duration(milliseconds: 400));

//     return UserProgress(
//       userId: 'mock-user',
//       totalHassanat: 1200,
//       surahsRead: 8,
//       readingMinutes: 45,
//       duasRecited: 12,
//       zikrCount: 300,
//       ayahsRead: 120,
//       currentStreak: 5,
//       bestStreak: 12,
//       surahsReadIds: const [1, 2, 18],
//       likedAyahs: const {},
//       createdAt: DateTime.now(),
//       updatedAt: DateTime.now(),
//     );
//   }

//   @override
//   Future<List<DailyChallengeView>> getTodayDailyChallenges() async {
//     await Future.delayed(const Duration(milliseconds: 500));

//     return [
//       DailyChallengeView(
//         meta: DailyChallengeMeta(
//           id: 1,
//           title: '100 Dhikr',
//           titleAr: '100 تسبيحة',
//           description: 'Say SubhanAllah 100 times',
//           descriptionAr: 'قل سبحان الله 100 مرة',
//           icon: '✨',
//           target: 100,
//           type: 'dhikr',
//         ),
//         progress: DailyChallengeProgress(
//           challengeId: 1,
//           progress: 40,
//           target: 100,
//           completed: false,
//         ),
//       ),
//       DailyChallengeView(
//         meta: DailyChallengeMeta(
//           id: 2,
//           title: 'Read Quran',
//           titleAr: 'قراءة القرآن',
//           description: 'Read 2 pages',
//           descriptionAr: 'اقرأ صفحتين',
//           icon: '📖',
//           target: 2,
//           type: 'read_quran',
//         ),
//         progress: DailyChallengeProgress(
//           challengeId: 2,
//           progress: 2,
//           target: 2,
//           completed: true,
//         ),
//       ),
//     ];
//   }

//   @override
//   Future<void> applyUserActivity({
//     required String type,
//     required int amount,
//   }) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//   }
// }
