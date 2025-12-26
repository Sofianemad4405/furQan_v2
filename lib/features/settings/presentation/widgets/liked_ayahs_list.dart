// import 'package:easy_localization/easy_localization.dart';
// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';
// import 'package:furqan/core/models/external_models/verse_model.dart';
// import 'package:furqan/core/themes/cubit/locale_cubit.dart';
// import 'package:iconsax/iconsax.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/dumb/home/presentation/cubit/user_progress_cubit.dart';

// class LikedAyahsList extends StatefulWidget {
//   const LikedAyahsList({super.key, required this.likedAyahs});
//   final Map<String, dynamic> likedAyahs;

//   @override
//   State<LikedAyahsList> createState() => _LikedAyahsListState();
// }

// class _LikedAyahsListState extends State<LikedAyahsList> {
//   List<VerseModel> _likedAyahs = [];
//   String? _expandedAyahId;
//   bool _showClearDialog = false;

//   @override
//   void initState() {
//     super.initState();
//     _parseLikedAyahs();
//   }

//   @override
//   void didUpdateWidget(covariant LikedAyahsList oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.likedAyahs != widget.likedAyahs) {
//       _parseLikedAyahs();
//     }
//   }

//   void _parseLikedAyahs() {
//     final List<VerseModel> ayahs = [];
//     widget.likedAyahs.forEach((surahKey, surahData) {
//       if (surahData is Map && surahData.containsKey('liked_ayahs')) {
//         final list = surahData['liked_ayahs'];
//         if (list is List) {
//           for (var item in list) {
//             try {
//               if (item is Map<String, dynamic>) {
//                 ayahs.add(VerseModel.fromJson(item));
//               } else if (item is Map) {
//                 ayahs.add(VerseModel.fromJson(Map<String, dynamic>.from(item)));
//               }
//             } catch (e) {
//               // Handle parsing error
//               debugPrint("Error parsing ayah: $e");
//             }
//           }
//         }
//       }
//     });

//     setState(() {
//       _likedAyahs = ayahs;
//     });
//   }

//   String _formatDate(DateTime date, bool isArabic) {
//     final now = DateTime.now();
//     final difference = now.difference(date).inDays;

//     if (difference == 0) return 'date_today'.tr();
//     if (difference == 1) return 'date_yesterday'.tr();
//     if (difference < 7) {
//       return 'date_days_ago'.tr(namedArgs: {'count': difference.toString()});
//     }
//     return '${date.day}/${date.month}/${date.year}';
//   }

//   // Note: This only removes from local view.
//   // Real removal should happen via a callback or Cubit method if we want it to persist/propagate up.
//   // However, since the parent passes the map, we can't easily modify it here without a callback.
//   // For now, we assume the user will implement the removal logic in the parent or we just hide it.
//   void _removeAyah(VerseModel verse) {
//     context.read<UserProgressCubit>().toggleAyahLike(verse);
//   }

//   void _clearAll() {
//     setState(() {
//       _likedAyahs.clear();
//       _showClearDialog = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     if (_likedAyahs.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: 80,
//               height: 80,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0x4DEC4899), Color(0x4DF43F5E)],
//                 ),
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.favorite, size: 40, color: Colors.pink),
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'settings_liked_ayahs_empty_title'.tr(),
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'settings_liked_ayahs_empty_message'.tr(),
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: isDark
//                     ? const Color(0xFF9CA3AF)
//                     : const Color(0xFF6B7280),
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Iconsax.heart5, color: Colors.pink, size: 20),
//                   const SizedBox(width: 8),
//                   Text(
//                     '${'settings_quick_actions_liked_ayahs'.tr()} (${_likedAyahs.length})',
//                   ),
//                 ],
//               ),
//               if (_likedAyahs.isNotEmpty)
//                 TextButton.icon(
//                   onPressed: () => setState(() => _showClearDialog = true),
//                   icon: const Icon(Icons.delete, size: 16, color: Colors.red),
//                   label: Text(
//                     'settings_liked_ayahs_clear_all'.tr(),
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: _likedAyahs.length,
//             itemBuilder: (context, index) {
//               final ayah = _likedAyahs[index];
//               final ayahId = "${ayah.surahNo}-${ayah.ayahNo}";
//               final isExpanded = _expandedAyahId == ayahId;

//               return Container(
//                 margin: const EdgeInsets.only(bottom: 12),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: isDark
//                         ? [const Color(0xFF1F2937), const Color(0x4DEC4899)]
//                         : [const Color(0xFFFFFFFF), const Color(0xFFFCE7F3)],
//                   ),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: isDark
//                         ? const Color(0x33EC4899)
//                         : const Color(0xFFFCE7F3),
//                   ),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFFCE7F3),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Row(
//                               children: [
//                                 const Icon(
//                                   Icons.book,
//                                   size: 12,
//                                   color: Colors.pink,
//                                 ),
//                                 const SizedBox(width: 4),
//                                 Builder(
//                                   builder: (context) {
//                                     final isArabic = context
//                                         .watch<LocaleCubit>()
//                                         .isArabic;
//                                     return Text(
//                                       isArabic
//                                           ? "${ayah.surahNameArabic} • ${ayah.ayahNo}"
//                                           : "${ayah.surahName} • ${ayah.ayahNo}",
//                                       style: const TextStyle(
//                                         fontSize: 11,
//                                         color: Colors.pink,
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                           IconButton(
//                             onPressed: () => _removeAyah(ayah),
//                             icon: const Icon(
//                               Icons.favorite,
//                               color: Colors.pink,
//                             ),
//                             padding: EdgeInsets.zero,
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             _expandedAyahId = isExpanded ? null : ayahId;
//                           });
//                         },
//                         child: Text(
//                           ayah.verseArabic1,
//                           textDirection: ui.TextDirection.rtl,
//                           maxLines: isExpanded ? null : 2,
//                           style: const TextStyle(
//                             fontSize: 16,
//                             height: 1.8,
//                             fontFamily: 'Amiri',
//                           ),
//                         ),
//                       ),
//                       if (isExpanded) ...[
//                         const SizedBox(height: 12),
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFD1FAE5),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Text(
//                             ayah.verseEnglish,
//                             style: const TextStyle(
//                               fontSize: 13,
//                               color: Colors.black,
//                             ),
//                           ),
//                         ),
//                       ],
//                       const SizedBox(height: 12),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           // We don't have likedAt in VerseModel, so we might need to pass it separately or ignore it for now.
//                           // Or we can try to find it in the original map if we really need it.
//                           // For now, just showing "Liked"
//                           Text(
//                             'settings_liked_ayahs_liked'.tr(),
//                             style: const TextStyle(
//                               fontSize: 10,
//                               color: Colors.grey,
//                             ),
//                           ),
//                           TextButton(
//                             onPressed: () {
//                               setState(() {
//                                 _expandedAyahId = isExpanded ? null : ayahId;
//                               });
//                             },
//                             child: Text(
//                               isExpanded
//                                   ? 'settings_liked_ayahs_show_less'.tr()
//                                   : 'settings_liked_ayahs_show_more'.tr(),
//                               style: const TextStyle(
//                                 fontSize: 11,
//                                 color: Colors.pink,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//           if (_showClearDialog)
//             Dialog(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text('settings_liked_ayahs_clear_dialog_title'.tr()),
//                     const SizedBox(height: 16),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: OutlinedButton(
//                             onPressed: () =>
//                                 setState(() => _showClearDialog = false),
//                             child: Text(
//                               'settings_liked_ayahs_clear_dialog_cancel'.tr(),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: ElevatedButton(
//                             onPressed: _clearAll,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.red,
//                             ),
//                             child: Text(
//                               'settings_liked_ayahs_clear_dialog_confirm'.tr(),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
