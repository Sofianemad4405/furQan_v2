// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/themes/emerald_colors.dart';
// import 'package:furqan/features/home/presentation/cubit/user_progress_cubit.dart';
// import 'package:furqan/features/user_data/models/user_daily_challenge.dart';

// class ChallengeSyncedCard extends StatelessWidget {
//   final ChallengeProgress challengeProgress;
//   final bool isArabic;
//   final bool isDark;
//   final VoidCallback onChallengeCompleted;

//   const ChallengeSyncedCard({
//     super.key,
//     required this.challengeProgress,
//     required this.isArabic,
//     required this.isDark,
//     required this.onChallengeCompleted,
//   });

//   Color _getIconColor() {
//     final challenge = challengeProgress.challenge;
//     // Map based on challenge type/id
//     if (challenge.title.toLowerCase().contains('surah') ||
//         challenge.title.toLowerCase().contains('read')) {
//       return isDark ? const Color(0xFF143236) : const Color(0xFFC8F0DC);
//     } else if (challenge.title.toLowerCase().contains('dhikr')) {
//       return isDark ? const Color(0xFF1C2B4E) : const Color(0xFFD2E1F4);
//     } else if (challenge.title.toLowerCase().contains('dua')) {
//       return isDark ? const Color(0xFF2D224D) : const Color(0xFFE9DFF5);
//     } else if (challenge.title.toLowerCase().contains('prayer')) {
//       return isDark ? const Color(0xFF2D3B22) : const Color(0xFFD5F0C8);
//     }
//     return isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
//   }

//   Future<void> _updateProgress(BuildContext context, int amount) async {
//     final cubit = context.read<UserProgressCubit>();
//     final newCompleted = (challengeProgress.completed + amount).clamp(
//       0,
//       challengeProgress.challenge.target,
//     );

//     // Update in Supabase
//     await cubit.updateChallengeProgress(
//       challengeProgress.challengeId,
//       newCompleted,
//     );

//     // Check if just completed
//     if (newCompleted >= challengeProgress.challenge.target &&
//         challengeProgress.completed < challengeProgress.challenge.target) {
//       onChallengeCompleted();

//       // Show completion message
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               'challenges_challenge_completed'.tr(
//                 namedArgs: {
//                   'title': isArabic
//                       ? challengeProgress.challenge.titleAr
//                       : challengeProgress.challenge.title,
//                 },
//               ),
//             ),
//             backgroundColor: Colors.green,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       }
//     }
//   }

//   void _showProgressDialog(BuildContext context) {
//     final remaining =
//         challengeProgress.challenge.target - challengeProgress.completed;
//     if (remaining <= 0) return;

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('challenges_update_progress'.tr()),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'challenges_remaining'.tr(
//                 namedArgs: {'count': remaining.toString()},
//               ),
//             ),
//             const SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _buildProgressButton(context, 1),
//                 if (remaining >= 5) _buildProgressButton(context, 5),
//                 if (remaining >= 10) _buildProgressButton(context, 10),
//                 _buildProgressButton(
//                   context,
//                   remaining,
//                   label: 'challenges_complete_all'.tr(),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('common_cancel'.tr()),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildProgressButton(
//     BuildContext context,
//     int amount, {
//     String? label,
//   }) {
//     return ElevatedButton(
//       onPressed: () {
//         Navigator.pop(context);
//         _updateProgress(context, amount);
//       },
//       style: ElevatedButton.styleFrom(
//         backgroundColor: EmeraldColors.emerald,
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       ),
//       child: Text(
//         label ?? '+$amount',
//         style: const TextStyle(color: Colors.white),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final challenge = challengeProgress.challenge;
//     final isCompleted = challengeProgress.completed >= challenge.target;
//     final progress = challengeProgress.completed / challenge.target;

//     return Container(
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1F2937) : Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isCompleted
//               ? EmeraldColors.emerald
//               : (isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB)),
//           width: isCompleted ? 2 : 1,
//         ),
//         boxShadow: [
//           if (!isDark)
//             BoxShadow(
//               color: Colors.black.withValues(alpha: 0.05),
//               blurRadius: 10,
//               offset: const Offset(0, 2),
//             ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 // Challenge Icon
//                 Container(
//                   height: 48,
//                   width: 48,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(12),
//                     color: _getIconColor(),
//                   ),
//                   child: Center(
//                     child: Text(
//                       challenge.icon,
//                       style: const TextStyle(fontSize: 24),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 // Title and Progress
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         isArabic ? challenge.titleAr : challenge.title,
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: isDark ? Colors.white : Colors.black87,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         '${challengeProgress.completed}/${challenge.target}',
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: isDark
//                               ? const Color(0xFF9CA3AF)
//                               : const Color(0xFF6B7280),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Action Button
//                 if (isCompleted)
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: EmeraldColors.emerald.withValues(alpha: 0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(
//                       Icons.check_circle,
//                       color: EmeraldColors.emerald,
//                       size: 24,
//                     ),
//                   )
//                 else
//                   IconButton(
//                     onPressed: () => _showProgressDialog(context),
//                     icon: const Icon(
//                       Icons.add_circle_outline,
//                       color: EmeraldColors.emerald,
//                       size: 28,
//                     ),
//                   ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             // Description
//             Text(
//               isArabic ? challenge.descriptionAr : challenge.description,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: isDark
//                     ? const Color(0xFF9CA3AF)
//                     : const Color(0xFF6B7280),
//               ),
//             ),
//             const SizedBox(height: 12),
//             // Progress Bar
//             ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: LinearProgressIndicator(
//                 value: progress.clamp(0.0, 1.0),
//                 minHeight: 8,
//                 backgroundColor: isDark
//                     ? const Color(0xFF374151)
//                     : const Color(0xFFE5E7EB),
//                 valueColor: AlwaysStoppedAnimation<Color>(
//                   isCompleted ? EmeraldColors.emerald : Colors.blue,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
