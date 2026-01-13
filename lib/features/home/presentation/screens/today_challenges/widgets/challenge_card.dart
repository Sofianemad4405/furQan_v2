// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/themes/cubit/locale_cubit.dart';
// import 'package:furqan/core/themes/emerald_colors.dart';
// import 'package:furqan/features/user_data/models/user_daily_challenge.dart';
// import 'package:furqan/features/home/presentation/widgets/custom_container.dart';

// class ChallengeCard extends StatelessWidget {
//   final ChallengeProgress challengeProgress;
//   final VoidCallback onComplete;
//   final Function(int) onAddProgress;
//   final bool isCompleting;
//   final bool isDark;

//   const ChallengeCard({
//     super.key,
//     required this.challengeProgress,
//     required this.onComplete,
//     required this.onAddProgress,
//     required this.isCompleting,
//     required this.isDark,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isArabic = context.watch<LocaleCubit>().isArabic;
//     final challenge = challengeProgress.challenge;
//     final isCompleted = challengeProgress.completed >= challenge.target;
//     final progressPercentage =
//         (challengeProgress.completed / challenge.target * 100).clamp(
//           0.0,
//           100.0,
//         );

//     return CustomContainer(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header with Emoji Icon
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF667eea), Color(0xFF764ba2)],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     challenge.icon, // Emoji from database
//                     style: const TextStyle(fontSize: 28),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         isArabic ? challenge.titleAr : challenge.title,
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: isDark ? Colors.white : Colors.grey.shade900,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         isArabic
//                             ? challenge.descriptionAr
//                             : challenge.description,
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: isDark
//                               ? Colors.grey.shade400
//                               : Colors.grey.shade600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 if (isCompleted)
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: isDark
//                           ? EmeraldColors.emerald900
//                           : EmeraldColors.emerald100,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: const Icon(
//                       Icons.check_circle,
//                       color: EmeraldColors.emerald,
//                       size: 20,
//                     ),
//                   ),
//               ],
//             ),
//             const SizedBox(height: 16),

//             // Progress
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       '${'challenges_progress'.tr()}: ${challengeProgress.completed}/${challenge.target}',
//                       style: TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w500,
//                         color: isDark
//                             ? Colors.grey.shade300
//                             : Colors.grey.shade700,
//                       ),
//                     ),
//                     Text(
//                       '${progressPercentage.round()}%',
//                       style: TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.bold,
//                         color: isDark
//                             ? EmeraldColors.emerald400
//                             : EmeraldColors.emerald600,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(6),
//                   child: LinearProgressIndicator(
//                     value: progressPercentage / 100,
//                     minHeight: 12,
//                     backgroundColor: isDark
//                         ? Colors.grey.shade700
//                         : Colors.grey.shade200,
//                     valueColor: AlwaysStoppedAnimation<Color>(
//                       isCompleted
//                           ? EmeraldColors.emerald
//                           : const Color(0xFF667eea),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),

//             // Action Buttons
//             if (!isCompleted)
//               Row(
//                 children: [
//                   // +1 Button
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       onPressed: isCompleting ? null : () => onAddProgress(1),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: isDark
//                             ? Colors.grey.shade800
//                             : Colors.grey.shade200,
//                         foregroundColor: isDark
//                             ? Colors.white
//                             : Colors.grey.shade900,
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: const Icon(Icons.add, size: 20),
//                       label: const Text(
//                         '+1',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   // Mark Complete Button
//                   Expanded(
//                     flex: 2,
//                     child: ElevatedButton.icon(
//                       onPressed: isCompleting ? null : onComplete,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: EmeraldColors.emerald,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         elevation: 2,
//                       ),
//                       icon: const Icon(Icons.check_circle_outline, size: 20),
//                       label: Text(
//                         isCompleting
//                             ? 'common_completing'.tr()
//                             : 'challenges_mark_complete'.tr(),
//                         style: const TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               )
//             else
//               // Completed Badge
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 decoration: BoxDecoration(
//                   color: isDark
//                       ? EmeraldColors.emerald900.withValues(alpha: 0.3)
//                       : EmeraldColors.emerald100,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: EmeraldColors.emerald, width: 1),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(
//                       Icons.check_circle,
//                       color: EmeraldColors.emerald,
//                       size: 20,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'common_completed'.tr(),
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: isDark
//                             ? EmeraldColors.emerald300
//                             : EmeraldColors.emerald800,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
