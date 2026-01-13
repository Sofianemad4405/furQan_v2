// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/themes/cubit/theme_cubit.dart';
// import 'package:furqan/core/themes/emerald_colors.dart';
// import 'package:furqan/features/home/presentation/models/challenge_model.dart';
// import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/all_completed_card.dart';
// import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/challenge_card.dart';
// import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/challenges_header.dart';
// import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/stat_card.dart';
// import 'package:furqan/features/home/presentation/screens/today_challenges/widgets/tips_card.dart';
// import 'package:gap/gap.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:convert';

// class DailyChallengesScreen extends StatefulWidget {
//   const DailyChallengesScreen({super.key});

//   @override
//   State<DailyChallengesScreen> createState() => _DailyChallengesScreenState();
// }

// class _DailyChallengesScreenState extends State<DailyChallengesScreen>
//     with SingleTickerProviderStateMixin {
//   List<Challenge> _challenges = [];
//   int _totalHasanat = 0;
//   int _currentStreak = 0;
//   int _completedChallengesTotal = 0;
//   String? _completingChallengeId;
//   late AnimationController _animationController;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _initializeChallenges();
//     _loadUserData();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   void _initializeChallenges() {
//     _challenges = [
//       Challenge(
//         id: 'reading-1',
//         type: ChallengeType.reading,
//         title: 'challenges.readOneSurah',
//         description: 'challenges.descriptions.readOneSurah',
//         current: 0,
//         target: 1,
//         reward: 50,
//         completed: false,
//       ),
//       Challenge(
//         id: 'duas-1',
//         type: ChallengeType.duas,
//         title: 'challenges.reciteDuas',
//         description: 'challenges.descriptions.reciteDuas',
//         current: 0,
//         target: 5,
//         reward: 30,
//         completed: false,
//       ),
//       Challenge(
//         id: 'dhikr-1',
//         type: ChallengeType.dhikr,
//         title: 'challenges.completeDhikr',
//         description: 'challenges.descriptions.completeDhikr',
//         current: 0,
//         target: 100,
//         reward: 40,
//         completed: false,
//       ),
//       Challenge(
//         id: 'charity-1',
//         type: ChallengeType.charity,
//         title: 'challenges.actOfKindness',
//         description: 'challenges.descriptions.actOfKindness',
//         current: 0,
//         target: 1,
//         reward: 75,
//         completed: false,
//       ),
//       Challenge(
//         id: 'prayer-1',
//         type: ChallengeType.prayer,
//         title: 'challenges.prayFiveTimes',
//         description: 'challenges.descriptions.prayFiveTimes',
//         current: 0,
//         target: 5,
//         reward: 100,
//         completed: false,
//       ),
//     ];
//   }

//   Future<void> _loadUserData() async {
//     final prefs = await SharedPreferences.getInstance();
//     final today = DateTime.now().toString().split(' ')[0];

//     final challengesJson = prefs.getString('daily-challenges-$today');
//     if (challengesJson != null) {
//       final List<dynamic> decoded = json.decode(challengesJson);
//       setState(() {
//         _challenges = decoded.map((c) => Challenge.fromJson(c)).toList();
//       });
//     }

//     setState(() {
//       _totalHasanat = prefs.getInt('total_hasanat') ?? 0;
//       _currentStreak = prefs.getInt('current_streak') ?? 0;
//       _completedChallengesTotal =
//           prefs.getInt('completed_challenges_total') ?? 0;
//     });
//   }

//   Future<void> _saveChallenges() async {
//     final prefs = await SharedPreferences.getInstance();
//     final today = DateTime.now().toString().split(' ')[0];
//     final challengesJson = json.encode(
//       _challenges.map((c) => c.toJson()).toList(),
//     );
//     await prefs.setString('daily-challenges-$today', challengesJson);
//   }

//   Future<void> _updateUserStats() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('total_hasanat', _totalHasanat);
//     await prefs.setInt('current_streak', _currentStreak);
//     await prefs.setInt('completed_challenges_total', _completedChallengesTotal);
//   }

//   void _updateChallengeProgress(String challengeId, int amount) {
//     setState(() {
//       final index = _challenges.indexWhere((c) => c.id == challengeId);
//       if (index != -1) {
//         final challenge = _challenges[index];
//         challenge.current = (challenge.current + amount).clamp(
//           0,
//           challenge.target,
//         );

//         if (challenge.current >= challenge.target && !challenge.completed) {
//           challenge.completed = true;
//           _totalHasanat += challenge.reward;
//           _completedChallengesTotal++;

//           _animationController.forward().then(
//             (_) => _animationController.reverse(),
//           );

//           _showSuccessMessage(
//             'challenges.challengeCompletedMessage'.tr(
//               namedArgs: {
//                 'title': challenge.title.tr(),
//                 'reward': challenge.reward.toString(),
//               },
//             ),
//           );

//           if (_allChallengesCompleted()) {
//             _showAllCompletedDialog();
//             _totalHasanat += 50;
//           }
//         }

//         _saveChallenges();
//         _updateUserStats();
//       }
//     });
//   }

//   void _completeChallenge(String challengeId) {
//     final challenge = _challenges.firstWhere((c) => c.id == challengeId);
//     final remaining = challenge.target - challenge.current;
//     _updateChallengeProgress(challengeId, remaining);
//   }

//   bool _allChallengesCompleted() {
//     return _challenges.every((c) => c.completed);
//   }

//   int _getCompletedCount() {
//     return _challenges.where((c) => c.completed).length;
//   }

//   double _getCompletionRate() {
//     if (_challenges.isEmpty) return 0;
//     return (_getCompletedCount() / _challenges.length) * 100;
//   }

//   void _showSuccessMessage(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.green,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }

//   void _showAllCompletedDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               colors: [EmeraldColors.emerald, Colors.teal],
//             ),
//             borderRadius: BorderRadius.circular(24),
//           ),
//           padding: const EdgeInsets.all(32),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withValues(alpha: 0.2),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.emoji_events,
//                   size: 48,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 'challenges.allCompleteTitle'.tr(),
//                 style: const TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'challenges.allCompleteMessage'.tr(),
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 15,
//                   color: Colors.white.withValues(alpha: 0.9),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withValues(alpha: 0.2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   'challenges.bonusHasanat'.tr(),
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.white,
//                   foregroundColor: EmeraldColors.emerald,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 32,
//                     vertical: 16,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: Text(
//                   'common.alhamdulillah'.tr(),
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeCubit>().isDarkMood();
//     final completedCount = _getCompletedCount();
//     final completionRate = _getCompletionRate();

//     return SafeArea(
//       child: Column(
//         children: [
//           ChallengesHeader(
//             completedCount: completedCount,
//             totalCount: _challenges.length,
//             completionRate: completionRate,
//             isDark: isDark,
//           ),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 // Stats Cards
//                 Row(
//                   children: [
//                     Expanded(
//                       child: StatCard(
//                         icon: Icons.calendar_today,
//                         label: 'challenges.streak'.tr(),
//                         value: '$_currentStreak ${'challenges.days'.tr()}',
//                         color: EmeraldColors.emerald,
//                         isDark: isDark,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: StatCard(
//                         icon: Icons.emoji_events,
//                         label: 'stats.completed'.tr(),
//                         value: '$_completedChallengesTotal',
//                         color: Colors.yellow.shade700,
//                         isDark: isDark,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),

//                 // Today's Challenges Header
//                 Row(
//                   children: [
//                     const Icon(
//                       Icons.access_time,
//                       color: EmeraldColors.emerald,
//                       size: 20,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'challenges.today'.tr(),
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: isDark ? Colors.white : Colors.grey.shade900,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),

//                 // Challenges List
//                 ..._challenges.map(
//                   (challenge) => Padding(
//                     padding: const EdgeInsets.only(bottom: 8.0),
//                     child: ChallengeCard(
//                       challenge: challenge,
//                       onComplete: () => _completeChallenge(challenge.id),
//                       onAddProgress: (amount) =>
//                           _updateChallengeProgress(challenge.id, amount),
//                       isCompleting: _completingChallengeId == challenge.id,
//                       isDark: isDark,
//                       challengeProgress: null,
//                     ),
//                   ),
//                 ),

//                 // All Completed Card
//                 if (_allChallengesCompleted() && _challenges.isNotEmpty)
//                   AllCompletedCard(isDark: isDark),

//                 const SizedBox(height: 16),

//                 // Tips Card
//                 TipsCard(isDark: isDark),
//                 const Gap(100),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
