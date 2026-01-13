// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:furqan/core/di/get_it_service.dart';
// import 'package:furqan/core/services/achievement_engine.dart';
// import 'package:furqan/data/local/databases/app_data_base.dart';

// /// Simple Achievements Page
// /// Displays current month achievements and their unlock status
// class AchievementsPage extends StatefulWidget {
//   const AchievementsPage({super.key});

//   @override
//   State<AchievementsPage> createState() => _AchievementsPageState();
// }

// class _AchievementsPageState extends State<AchievementsPage> {
//   late AchievementEngine _achievementEngine;
//   Map<String, dynamic>? _monthlyView;
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _achievementEngine = AchievementEngine(sl<AppDatabase>());
//     _loadAchievements();
//   }

//   Future<void> _loadAchievements() async {
//     setState(() => _isLoading = true);

//     try {
//       final view = await _achievementEngine.getMonthlyAchievementsView();
//       if (mounted) {
//         setState(() {
//           _monthlyView = view;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Error loading achievements: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final isArabic = context.locale.languageCode == 'ar';

//     return Scaffold(
//       backgroundColor: isDark ? Colors.black : Colors.white,
//       appBar: AppBar(
//         title: Text(
//           'Achievements',
//           style: TextStyle(
//             fontFamily: 'IBM Plex Sans Arabic',
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _monthlyView == null
//           ? Center(child: Text('No achievements loaded'))
//           : RefreshIndicator(
//               onRefresh: _loadAchievements,
//               child: ListView(
//                 padding: const EdgeInsets.all(16),
//                 children: [
//                   // Header Card
//                   Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [
//                           const Color(0xFF10B981),
//                           const Color(0xFF059669),
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Column(
//                       children: [
//                         Text(
//                           'Month ${_monthlyView!['month']}',
//                           style: const TextStyle(
//                             fontFamily: 'IBM Plex Sans Arabic',
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           '${_monthlyView!['unlockedCount']}/${_monthlyView!['totalCount']} Unlocked',
//                           style: const TextStyle(
//                             fontFamily: 'IBM Plex Sans Arabic',
//                             fontSize: 16,
//                             color: Colors.white70,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // Achievements List
//                   ...(_monthlyView!['achievements'] as List).map((item) {
//                     final achievement = item['achievement'] as AchievementEntry;
//                     final isUnlocked = item['isUnlocked'] as bool;
//                     final unlockedAt = item['unlockedAt'] as int?;

//                     return _buildAchievementCard(
//                       achievement: achievement,
//                       isUnlocked: isUnlocked,
//                       unlockedAt: unlockedAt,
//                       isDark: isDark,
//                       isArabic: isArabic,
//                     );
//                   }).toList(),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildAchievementCard({
//     required AchievementEntry achievement,
//     required bool isUnlocked,
//     required int? unlockedAt,
//     required bool isDark,
//     required bool isArabic,
//   }) {
//     final title = isArabic ? achievement.titleAr : achievement.titleEn;
//     final description = isArabic
//         ? achievement.descriptionAr
//         : achievement.descriptionEn;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isUnlocked
//             ? (isDark ? Colors.green.withValues(alpha: 0.1) : Colors.green.shade50)
//             : (isDark ? Colors.grey.shade900 : Colors.grey.shade100),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isUnlocked
//               ? Colors.green
//               : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
//           width: isUnlocked ? 2 : 1,
//         ),
//       ),
//       child: Row(
//         children: [
//           // Icon
//           Container(
//             width: 56,
//             height: 56,
//             decoration: BoxDecoration(
//               color: isUnlocked ? Colors.green : Colors.grey,
//               shape: BoxShape.circle,
//             ),
//             child: Center(
//               child: Text(
//                 achievement.icon,
//                 style: const TextStyle(fontSize: 28),
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),

//           // Content
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         title,
//                         style: TextStyle(
//                           fontFamily: 'IBM Plex Sans Arabic',
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: isDark ? Colors.white : Colors.black,
//                         ),
//                       ),
//                     ),
//                     if (isUnlocked)
//                       const Icon(
//                         Icons.check_circle,
//                         color: Colors.green,
//                         size: 20,
//                       ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   description,
//                   style: TextStyle(
//                     fontFamily: 'IBM Plex Sans Arabic',
//                     fontSize: 12,
//                     color: isDark ? Colors.white70 : Colors.black54,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF10B981).withValues(alpha: 0.2),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Text(
//                         '+${achievement.rewardHasanat} حسنة',
//                         style: const TextStyle(
//                           fontFamily: 'IBM Plex Sans Arabic',
//                           fontSize: 10,
//                           color: Color(0xFF10B981),
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     const Spacer(),
//                     Text(
//                       'Difficulty: ${achievement.difficultyRank}/8',
//                       style: TextStyle(
//                         fontFamily: 'IBM Plex Sans Arabic',
//                         fontSize: 10,
//                         color: isDark ? Colors.white54 : Colors.black45,
//                       ),
//                     ),
//                   ],
//                 ),
//                 if (isUnlocked && unlockedAt != null) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     'Unlocked: ${_formatUnlockDate(unlockedAt)}',
//                     style: TextStyle(
//                       fontFamily: 'IBM Plex Sans Arabic',
//                       fontSize: 10,
//                       color: isDark
//                           ? Colors.green.shade300
//                           : Colors.green.shade700,
//                       fontStyle: FontStyle.italic,
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatUnlockDate(int timestamp) {
//     final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
//     final now = DateTime.now();
//     final diff = now.difference(date);

//     if (diff.inDays == 0) return 'Today';
//     if (diff.inDays == 1) return 'Yesterday';
//     if (diff.inDays < 7) return '${diff.inDays} days ago';
//     return DateFormat('MMM dd').format(date);
//   }
// }
