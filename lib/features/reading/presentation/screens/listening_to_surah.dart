// import 'dart:math' hide log;
// import 'dart:ui' as ui;

// import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:furqan/core/themes/cubit/locale_cubit.dart';
// import 'package:furqan/core/utils/number_formatter.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:furqan/core/entities/surah_entity.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:furqan/core/themes/cubit/theme_cubit.dart';
// import 'package:furqan/core/utils/constants.dart';
// import 'package:furqan/features/home/presentation/widgets/custom_container.dart';
// import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
// import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
// import 'package:gap/gap.dart';
// import 'package:iconsax/iconsax.dart';
// import 'package:just_audio/just_audio.dart';

// class ListeningToSurah extends StatefulWidget {
//   const ListeningToSurah({super.key, required this.surah});
//   final SurahEntity surah;

//   @override
//   State<ListeningToSurah> createState() => _ListeningToSurahState();
// }

// class _ListeningToSurahState extends State<ListeningToSurah>
//     with TickerProviderStateMixin {
//   //audio player
//   final player = AudioPlayer();

//   ///Current Playing Surah
//   SurahEntity? currentPlayingSurah;

//   ///current reciter
//   String currentReciter = "";
//   bool hasChangedReciter = false;

//   ///current surah duration
//   Duration? currentSurahDuration;

//   ///All Surahs
//   List<SurahBaseEntity> surahs = [];

//   ///All reciters
//   Map<String, String> reciters = {};

//   int reciterId = 1;

//   ///Animation for surahNo
//   late AnimationController _surahNoAnimationController;
//   late Animation<double> _surahNoSlideAnimation;
//   @override
//   void initState() {
//     super.initState();
//     currentPlayingSurah = widget.surah;

//     // Initialize animation controller for surahNo slide animation
//     _surahNoAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 1500),
//       vsync: this,
//     );

//     _surahNoSlideAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
//       CurvedAnimation(
//         parent: _surahNoAnimationController,
//         curve: Curves.easeInOut,
//       ),
//     );

//     _surahNoAnimationController.repeat(reverse: true);

//     _loadRecitersAndSurahs();
//     // _initializeAudio is called inside _loadRecitersAndSurahs now
//     player.playerStateStream.listen((state) {
//       if (state.processingState == ProcessingState.completed) {
//         nextSurah();
//       }
//     });

//     player.playbackEventStream.listen(
//       null,
//       onError: (Object e, StackTrace st) {
//         if (mounted) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
//         }
//       },
//     );
//   }

//   Future<void> _initializeAudio({Duration? startPosition}) async {
//     try {
//       final url =
//           currentPlayingSurah?.surahAudio[reciterId.toString()]?.url ??
//           currentPlayingSurah?.surahAudio["1"]?.url;

//       if (url != null && url.isNotEmpty) {
//         await player.setUrl(url);
//         if (startPosition != null) {
//           await player.seek(startPosition);
//         }
//         await getCurrentSurahDuration(currentPlayingSurah!.surahNo);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to load audio: $e')));
//       }
//     }
//   }

//   Future<void> _loadRecitersAndSurahs() async {
//     reciters = await context.read<ReadingCubit>().getAvailableReciters();
//     surahs = await context.read<ReadingCubit>().getAllSurahs();

//     final prefs = await SharedPreferences.getInstance();
//     final savedReciterId = prefs.getInt('last_reciter_id');
//     final savedPosition = prefs.getInt(
//       'surah_${currentPlayingSurah!.surahNo}_position',
//     );

//     // Do NOT override currentPlayingSurah with a globally saved one.
//     // We stick to widget.surah (which is already assigned to currentPlayingSurah in initState).

//     if (reciters.isNotEmpty) {
//       if (savedReciterId != null &&
//           reciters.containsKey(savedReciterId.toString())) {
//         reciterId = savedReciterId;
//         currentReciter = reciters[reciterId.toString()] ?? "";
//       } else {
//         String firstReciterId = reciters.keys.first;
//         currentReciter = reciters[firstReciterId] ?? "";
//         reciterId = int.tryParse(firstReciterId) ?? 0;
//       }
//       hasChangedReciter = true;

//       if (mounted) {
//         setState(() {});
//       }

//       // Initialize audio with saved position if available for THIS surah
//       if (savedPosition != null) {
//         await _initializeAudio(startPosition: Duration(seconds: savedPosition));
//       } else {
//         await _initializeAudio();
//       }
//     }
//   }

//   Future<void> _saveProgress() async {
//     final prefs = await SharedPreferences.getInstance();
//     if (currentPlayingSurah != null) {
//       // Save position specifically for this surah
//       await prefs.setInt(
//         'surah_${currentPlayingSurah!.surahNo}_position',
//         player.position.inSeconds,
//       );
//     }
//     // Save global reciter preference
//     await prefs.setInt('last_reciter_id', reciterId);
//   }

//   Future<void> setCurrentReciter(String reciter, String reciterId) async {
//     currentReciter = reciter;
//     this.reciterId = int.tryParse(reciterId) ?? 0;
//     hasChangedReciter = true;
//     if (mounted) {
//       setState(() {});
//     }
//   }

//   Future<void> setCurrentSurah(SurahEntity surah) async {
//     currentPlayingSurah = surah;
//     setState(() {});
//   }

//   Future<void> controlSurah() async {
//     try {
//       if (player.playing) {
//         await player.pause();
//       } else {
//         if (player.audioSource == null || hasChangedReciter) {
//           // Use reciterId directly since it's now properly initialized
//           final url =
//               currentPlayingSurah?.surahAudio[reciterId.toString()]?.url;
//           print('Debug - Audio URL: $url'); // Add debug print
//           if (url != null && url.isNotEmpty) {
//             await player.setUrl(url);
//             hasChangedReciter = false;
//           } else {
//             throw Exception('Invalid audio URL');
//           }
//         }
//         await player.play();
//       }
//     } catch (e) {
//       print('Debug - Audio error: $e'); // Add debug print
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to play audio: $e')));
//       }
//     }
//   }

//   Future<void> getCurrentSurahDuration(int surahNo) async {
//     currentPlayingSurah = await context.read<ReadingCubit>().getSurah(surahNo);
//     final surahAudio =
//         currentPlayingSurah?.surahAudio[reciterId.toString()]!.url;
//     await player.setUrl(surahAudio!);
//     await player.play();
//     final duration = await player.durationStream.firstWhere((d) => d != null);
//     setState(() {
//       currentSurahDuration = duration;
//     });
//   }

//   Future<void> previousSurah() async {
//     player.stop();
//     currentPlayingSurah = await context.read<ReadingCubit>().getSurah(
//       currentPlayingSurah!.surahNo - 1,
//     );
//     getCurrentSurahDuration(currentPlayingSurah!.surahNo);
//     player.setUrl(currentPlayingSurah!.surahAudio[reciterId.toString()]!.url);
//     player.play();
//     setState(() {});
//   }

//   Future<void> nextSurah() async {
//     player.stop();
//     currentPlayingSurah = await context.read<ReadingCubit>().getSurah(
//       currentPlayingSurah!.surahNo + 1,
//     );
//     getCurrentSurahDuration(currentPlayingSurah!.surahNo);
//     player.setUrl(currentPlayingSurah!.surahAudio[reciterId.toString()]!.url);
//     player.play();
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     _saveProgress();
//     _surahNoAnimationController.dispose();
//     player.stop();
//     player.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ///Heading
//           const Gap(16),
//           Row(
//             children: [
//               IconButton(
//                 onPressed: () {
//                   context.read<ReadingCubit>().toggleToSurahSelectionMode();
//                 },
//                 icon: const Icon(Icons.arrow_back),
//               ),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xff00B590).withValues(alpha: 0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Icon(
//                   Icons.headphones_rounded,
//                   color: Color(0xff00B590),
//                   size: 32,
//                 ),
//               ),
//               const Gap(12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "reading_listening_mode".tr(),
//                       style: Theme.of(context).textTheme.headlineLarge
//                           ?.copyWith(color: const Color(0xff00B590)),
//                     ),
//                     const Gap(5),
//                     Text(
//                       "reading_immerse".tr(),
//                       style: Theme.of(context).textTheme.bodySmall,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const Gap(30),

//           ///Main Card
//           CustomContainer(
//             child: Padding(
//               padding: const EdgeInsets.all(24.0),
//               child: Column(
//                 children: [
//                   ///Surah ,Like & options
//                   Row(
//                     children: [
//                       // Text(
//                       //   surahIcons[(currentPlayingSurah?.surahNo ?? 1) - 1],
//                       //   style: const TextStyle(fontSize: 18),
//                       // ),
//                       const Gap(10),
//                       GestureDetector(
//                         onTap: () {
//                           showModalBottomSheet(
//                             context: context,
//                             backgroundColor: Colors.transparent,
//                             isScrollControlled: true,
//                             builder: (context) {
//                               return buildBlurredSheet(
//                                 color: Theme.of(
//                                   context,
//                                 ).colorScheme.inverseSurface,
//                                 list: surahs,
//                                 child: Column(
//                                   children: [
//                                     const Gap(10),
//                                     Text(
//                                       "reading_select_surah".tr(),
//                                       style: Theme.of(
//                                         context,
//                                       ).textTheme.titleLarge,
//                                     ),
//                                     const Gap(10),
//                                     Expanded(
//                                       child: ListView.builder(
//                                         shrinkWrap: true,
//                                         itemCount: surahs.length,
//                                         itemBuilder: (context, index) {
//                                           bool isThisSurahPlaying =
//                                               currentPlayingSurah?.surahNo ==
//                                               index + 1;
//                                           return Container(
//                                             decoration: BoxDecoration(
//                                               border: isThisSurahPlaying
//                                                   ? Border.all(
//                                                       color: const Color(
//                                                         0xff005C42,
//                                                       ),
//                                                     )
//                                                   : null,
//                                               borderRadius: isThisSurahPlaying
//                                                   ? BorderRadius.circular(12)
//                                                   : null,
//                                               color: isThisSurahPlaying
//                                                   ? const Color(
//                                                       0xff005C42,
//                                                     ).withValues(alpha: 0.1)
//                                                   : null,
//                                             ),
//                                             child: ListTile(
//                                               onTap: () async {
//                                                 final newSurah = await context
//                                                     .read<ReadingCubit>()
//                                                     .getSurah(index + 1);
//                                                 setCurrentSurah(newSurah);
//                                                 getCurrentSurahDuration(
//                                                   newSurah.surahNo,
//                                                 );
//                                                 Navigator.pop(context);
//                                                 await controlSurah();
//                                               },
//                                               leading: Text(
//                                                 "${index + 1}",
//                                                 style: const TextStyle(
//                                                   fontSize: 18,
//                                                   fontWeight: FontWeight.bold,
//                                                 ),
//                                               ),
//                                               title: Text(
//                                                 surahs[index].surahName,
//                                               ),
//                                               subtitle: Row(
//                                                 children: [
//                                                   Text(
//                                                     "reading_ayah_count".tr(
//                                                       namedArgs: {
//                                                         "count":
//                                                             context
//                                                                 .watch<
//                                                                   LocaleCubit
//                                                                 >()
//                                                                 .isArabic
//                                                             ? NumberFormatter.toArabicNumbers(
//                                                                 surahs[index]
//                                                                     .totalAyah
//                                                                     .toString(),
//                                                               )
//                                                             : surahs[index]
//                                                                   .totalAyah
//                                                                   .toString(),
//                                                       },
//                                                     ),
//                                                   ),
//                                                   const Text("  •  "),
//                                                   Text(
//                                                     _getRevelationPlaceText(
//                                                       surahs[index]
//                                                           .revelationPlace,
//                                                       context
//                                                           .watch<LocaleCubit>()
//                                                           .isArabic,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                               trailing: Text(
//                                                 surahs[index].surahNameArabic,
//                                                 style: Theme.of(
//                                                   context,
//                                                 ).textTheme.bodyLarge,
//                                               ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             },
//                           );
//                         },
//                         child: Row(
//                           children: [
//                             AnimatedBuilder(
//                               animation: _surahNoSlideAnimation,
//                               builder: (context, child) {
//                                 return Transform.translate(
//                                   offset: ui.Offset(
//                                     _surahNoSlideAnimation.value,
//                                     0,
//                                   ),
//                                   child: child,
//                                 );
//                               },
//                               child: Text(
//                                 context.watch<LocaleCubit>().isArabic
//                                     ? NumberFormatter.toArabicNumbers(
//                                         currentPlayingSurah!.surahNo.toString(),
//                                       )
//                                     : currentPlayingSurah!.surahNo.toString(),
//                                 style: const TextStyle(
//                                   fontSize: 32,
//                                   fontWeight: FontWeight.bold,
//                                   color: Color(0xff00B590),
//                                 ),
//                               ),
//                             ),
//                             const Gap(20),
//                             Builder(
//                               builder: (context) {
//                                 final isArabic = context
//                                     .watch<LocaleCubit>()
//                                     .isArabic;
//                                 return Column(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   children: [
//                                     Text(
//                                       isArabic
//                                           ? currentPlayingSurah!
//                                                 .surahNameArabicLong
//                                           : currentPlayingSurah!.surahName,
//                                       style: Theme.of(
//                                         context,
//                                       ).textTheme.titleMedium,
//                                     ),
//                                     Text(
//                                       isArabic
//                                           ? currentPlayingSurah!.surahName
//                                           : currentPlayingSurah!
//                                                 .surahNameArabicLong,
//                                       style: Theme.of(
//                                         context,
//                                       ).textTheme.bodyMedium,
//                                     ),
//                                   ],
//                                 );
//                               },
//                             ),
//                             const Gap(10),
//                             const Icon(Icons.keyboard_arrow_down_rounded),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const Gap(10),

//                   ///Reciter
//                   GestureDetector(
//                     onTap: () {
//                       showModalBottomSheet(
//                         context: context,
//                         backgroundColor:
//                             Colors.transparent, // مهم علشان نعمل البلور
//                         isScrollControlled: true,
//                         builder: (context) {
//                           return buildBlurredSheet(
//                             color: Theme.of(context).colorScheme.inverseSurface,
//                             list: reciters.values.toList(),
//                             child: Column(
//                               children: [
//                                 const Gap(20),
//                                 Text(
//                                   "reading_select_reciter".tr(),
//                                   style: Theme.of(context).textTheme.titleLarge,
//                                 ),
//                                 const Gap(20),
//                                 Expanded(
//                                   child: ListView.builder(
//                                     shrinkWrap: true,
//                                     itemCount: reciters.length,
//                                     itemBuilder: (context, index) {
//                                       final reciterName = reciters.values
//                                           .toList()[index];
//                                       bool isThisSheikhPlaying =
//                                           currentReciter == reciterName;
//                                       return Container(
//                                         decoration: BoxDecoration(
//                                           border: isThisSheikhPlaying
//                                               ? Border.all(
//                                                   color: const Color(
//                                                     0xff005C42,
//                                                   ),
//                                                 )
//                                               : null,
//                                           borderRadius: BorderRadius.circular(
//                                             12,
//                                           ),
//                                           color: isThisSheikhPlaying
//                                               ? const Color(
//                                                   0xff005C42,
//                                                 ).withValues(alpha: 0.1)
//                                               : null,
//                                         ),
//                                         child: ListTile(
//                                           onTap: () {
//                                             setCurrentReciter(
//                                               reciters.values.toList()[index],
//                                               reciters.keys.toList()[index],
//                                             );
//                                             getCurrentSurahDuration(
//                                               currentPlayingSurah!.surahNo,
//                                             );
//                                             player.stop();
//                                             Navigator.pop(context);
//                                           },
//                                           leading: Container(
//                                             width: 48,
//                                             height: 48,
//                                             decoration: BoxDecoration(
//                                               shape: BoxShape.circle,
//                                               color: Colors.white,
//                                               border: Border.all(
//                                                 color: Colors.grey,
//                                                 width: 2,
//                                               ),
//                                             ),
//                                             child: ClipOval(
//                                               child: Image.asset(
//                                                 recitersImgs[index],
//                                                 fit: BoxFit.cover,
//                                               ),
//                                             ),
//                                           ),
//                                           title: Text(
//                                             getReciterName(
//                                               reciters.values.toList()[index],
//                                               context
//                                                   .watch<LocaleCubit>()
//                                                   .isArabic,
//                                             ),
//                                             style: Theme.of(
//                                               context,
//                                             ).textTheme.titleMedium,
//                                           ),
//                                           trailing: Text(
//                                             getReciterStyle(
//                                               reciters.values.toList()[index],
//                                               context
//                                                   .watch<LocaleCubit>()
//                                                   .isArabic,
//                                             ),
//                                             style: Theme.of(
//                                               context,
//                                             ).textTheme.bodyMedium,
//                                           ),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       );
//                     },
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: context.watch<ThemeCubit>().isDarkMood()
//                             ? const Color(0xff022525)
//                             : const Color(0xffDBEFEB),
//                         borderRadius: const BorderRadius.all(
//                           Radius.circular(8),
//                         ),
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.all(24),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.max,
//                           children: [
//                             Container(
//                               width: 48,
//                               height: 48,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: Colors.white, // الخلفية البيضا
//                                 border: Border.all(
//                                   color: Theme.of(
//                                     context,
//                                   ).dividerColor, // لون البوردر
//                                   width: 1,
//                                 ),
//                               ),
//                               child: ClipOval(
//                                 child: Image.asset(
//                                   recitersImgs[(reciterId - 1).clamp(
//                                     0,
//                                     recitersImgs.length - 1,
//                                   )],
//                                   fit: BoxFit.cover,
//                                 ),
//                               ),
//                             ),
//                             const Gap(20),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     getReciterName(
//                                       currentReciter,
//                                       context.watch<LocaleCubit>().isArabic,
//                                     ),
//                                     style: Theme.of(context)
//                                         .textTheme
//                                         .titleMedium, // Reduced from labelLarge/headlineSmall
//                                   ),
//                                   Row(
//                                     mainAxisAlignment: MainAxisAlignment.end,
//                                     children: [
//                                       Flexible(
//                                         child: Text(
//                                           getReciterStyle(
//                                             currentReciter,
//                                             context
//                                                 .watch<LocaleCubit>()
//                                                 .isArabic,
//                                           ),
//                                           style: Theme.of(
//                                             context,
//                                           ).textTheme.bodyMedium,
//                                           textDirection: ui.TextDirection.rtl,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ),
//                                       const Gap(5),
//                                       const Icon(
//                                         Icons.keyboard_arrow_down_rounded,
//                                       ),
//                                     ],
//                                   ),
//                                   Text(
//                                     "reading_reciter_style".tr(),
//                                     style: Theme.of(
//                                       context,
//                                     ).textTheme.bodySmall,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                   const Gap(20),

//                   ///timeline
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Row(
//                         children: [
//                           const Icon(Iconsax.clock, size: 16),
//                           const Gap(5),
//                           StreamBuilder(
//                             stream: player.positionStream,
//                             builder: (context, asyncSnapshot) {
//                               final position =
//                                   asyncSnapshot.data ?? Duration.zero;
//                               final formattedDuration = formatDuration(
//                                 position,
//                               );
//                               return Text(
//                                 context.watch<LocaleCubit>().isArabic
//                                     ? NumberFormatter.toArabicNumbers(
//                                         formattedDuration,
//                                       )
//                                     : formattedDuration,
//                               );
//                             },
//                           ),
//                         ],
//                       ),
//                       Container(
//                         decoration: BoxDecoration(
//                           color: context.watch<ThemeCubit>().isDarkMood()
//                               ? const Color(0xff022525)
//                               : const Color(0xffDBEFEB),
//                           border: Border.all(color: const Color(0xff5AE0AE)),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 4,
//                             vertical: 2,
//                           ),
//                           child: StreamBuilder(
//                             stream: player.positionStream,
//                             builder: (context, asyncSnapshot) {
//                               final position =
//                                   asyncSnapshot.data ?? Duration.zero;
//                               final percentage = max(
//                                 0,
//                                 ((position.inSeconds /
//                                         (currentSurahDuration?.inSeconds ??
//                                             1)) *
//                                     100),
//                               ).toStringAsFixed(2);
//                               return Text(
//                                 context.watch<LocaleCubit>().isArabic
//                                     ? "${NumberFormatter.toArabicNumbers(percentage)}٪"
//                                     : "$percentage%",
//                               );
//                             },
//                           ),
//                         ),
//                       ),
//                       Builder(
//                         builder: (context) {
//                           final formattedDuration = formatDuration(
//                             currentSurahDuration ?? Duration.zero,
//                           );
//                           return Text(
//                             context.watch<LocaleCubit>().isArabic
//                                 ? NumberFormatter.toArabicNumbers(
//                                     formattedDuration,
//                                   )
//                                 : formattedDuration,
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                   const Gap(10),

//                   ///Linear progress indicator
//                   StreamBuilder<Duration>(
//                     stream: player.positionStream,
//                     builder: (context, asyncSnapshot) {
//                       final position = asyncSnapshot.data ?? Duration.zero;
//                       final duration = currentSurahDuration ?? Duration.zero;
//                       // Ensure total is not zero to avoid errors
//                       final total = duration.inMilliseconds > 0
//                           ? duration
//                           : const Duration(seconds: 1);
//                       return ProgressBar(
//                         progress: position,
//                         total: total,
//                         progressBarColor: const Color(0xff007568),
//                         baseBarColor: Colors.grey.shade400,
//                         thumbColor: const Color(0xff007568),
//                         thumbRadius: 6,
//                         thumbGlowRadius: 2,
//                         timeLabelTextStyle: TextStyle(
//                           color: Theme.of(context).colorScheme.onSurface,
//                         ),
//                         timeLabelLocation: TimeLabelLocation.none,
//                         onSeek: (duration) {
//                           player.seek(duration);
//                         },
//                       );
//                     },
//                   ),

//                   const Gap(10),

//                   ///Audio Operations
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       IconButton(
//                         tooltip: "reading_previous_surah".tr(),
//                         onPressed: () {
//                           previousSurah();
//                         },
//                         icon: SvgPicture.asset(
//                           colorFilter: ColorFilter.mode(
//                             Theme.of(context).colorScheme.onSurface,
//                             BlendMode.srcIn,
//                           ),
//                           "assets/svgs/previous-svgrepo-com.svg",
//                         ),
//                       ),
//                       IconButton(
//                         tooltip: "reading_back_15s".tr(),
//                         onPressed: () {
//                           player.seek(
//                             player.position - const Duration(seconds: 15),
//                           );
//                         },
//                         icon: SvgPicture.asset(
//                           colorFilter: ColorFilter.mode(
//                             Theme.of(context).colorScheme.onSurface,
//                             BlendMode.srcIn,
//                           ),
//                           height: 16,
//                           width: 16,
//                           "assets/svgs/previous-svgrepo-com.svg",
//                         ),
//                       ),

//                       ///Stop and play
//                       IconButton(
//                         onPressed: () async {
//                           controlSurah();
//                         },
//                         icon: CircleAvatar(
//                           backgroundColor: const Color(0xff00B590),
//                           radius: 25,
//                           child: StreamBuilder<PlayerState>(
//                             stream: player.playerStateStream,
//                             builder: (context, snapshot) {
//                               final state = snapshot.data;
//                               final playing = state?.playing ?? false;
//                               final completed =
//                                   state?.processingState ==
//                                   ProcessingState.completed;
//                               return state?.processingState ==
//                                       ProcessingState.loading
//                                   ? const Center(
//                                       child: CircularProgressIndicator(
//                                         color: Colors.white,
//                                       ),
//                                     )
//                                   : SvgPicture.asset(
//                                       (playing && !completed)
//                                           ? "assets/svgs/pause-svgrepo-com.svg"
//                                           : "assets/svgs/play-svgrepo-com.svg",
//                                       height: 24,
//                                       width: 24,
//                                       colorFilter: const ColorFilter.mode(
//                                         Colors.white,
//                                         BlendMode.srcIn,
//                                       ),
//                                     );
//                             },
//                           ),
//                         ),
//                       ),

//                       //next
//                       IconButton(
//                         tooltip: "reading_forward_15s".tr(),
//                         onPressed: () {
//                           player.seek(
//                             player.position + const Duration(seconds: 15),
//                           );
//                         },
//                         icon: SvgPicture.asset(
//                           colorFilter: ColorFilter.mode(
//                             Theme.of(context).colorScheme.onSurface,
//                             BlendMode.srcIn,
//                           ),
//                           height: 16,
//                           width: 16,
//                           "assets/svgs/skip-next-svgrepo-com.svg",
//                         ),
//                       ),
//                       IconButton(
//                         tooltip: "reading_next_surah".tr(),
//                         onPressed: () {
//                           nextSurah();
//                         },
//                         icon: SvgPicture.asset(
//                           colorFilter: ColorFilter.mode(
//                             Theme.of(context).colorScheme.onSurface,
//                             BlendMode.srcIn,
//                           ),
//                           "assets/svgs/skip-next-svgrepo-com.svg",
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const Gap(20),
//           SizedBox(
//             height: 100,
//             child: Row(
//               children: [
//                 Expanded(
//                   child: CustomContainer(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Builder(
//                             builder: (context) {
//                               final ayahCount = currentPlayingSurah!.totalAyah
//                                   .toString();
//                               return Text(
//                                 context.watch<LocaleCubit>().isArabic
//                                     ? NumberFormatter.toArabicNumbers(ayahCount)
//                                     : ayahCount,
//                                 style: Theme.of(context).textTheme.bodyLarge
//                                     ?.copyWith(color: const Color(0xff00B590)),
//                               );
//                             },
//                           ),
//                           const Spacer(),
//                           Text(
//                             "reading_ayahs".tr(),
//                             style: Theme.of(context).textTheme.bodyMedium,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 const Gap(10),
//                 Expanded(
//                   child: CustomContainer(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Builder(
//                             builder: (context) {
//                               final formattedDuration = formatDuration(
//                                 currentSurahDuration ?? const Duration(),
//                               );
//                               return Text(
//                                 context.watch<LocaleCubit>().isArabic
//                                     ? NumberFormatter.toArabicNumbers(
//                                         formattedDuration,
//                                       )
//                                     : formattedDuration,
//                                 style: Theme.of(context).textTheme.bodyLarge
//                                     ?.copyWith(color: const Color(0xff00B590)),
//                               );
//                             },
//                           ),
//                           const Spacer(),
//                           Text(
//                             "reading_duration".tr(),
//                             style: Theme.of(context).textTheme.bodyMedium,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 const Gap(10),
//                 Expanded(
//                   child: CustomContainer(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Builder(
//                             builder: (context) {
//                               final isArabic = context
//                                   .watch<LocaleCubit>()
//                                   .isArabic;
//                               return Text(
//                                 _getRevelationPlaceText(
//                                   currentPlayingSurah!.revelationPlace,
//                                   isArabic,
//                                 ),
//                                 style: Theme.of(context).textTheme.bodyLarge
//                                     ?.copyWith(color: const Color(0xff00B590)),
//                               );
//                             },
//                           ),
//                           const Spacer(),
//                           Text(
//                             "reading_type".tr(),
//                             style: Theme.of(context).textTheme.bodyMedium,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Gap(50),
//         ],
//       ),
//     );
//   }
// }

// Widget buildBlurredSheet({
//   required List<dynamic> list,
//   required Widget? child,
//   required Color color,
// }) {
//   return BackdropFilter(
//     filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//     child: Container(
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [SizedBox(height: 400, child: child)],
//       ),
//     ),
//   );
// }

// String formatDuration(Duration d) {
//   d = d.isNegative ? const Duration(seconds: 0) : d;
//   String twoDigits(int n) => n.toString().padLeft(2, '0');
//   final hours = twoDigits(d.inHours);
//   final minutes = twoDigits(d.inMinutes.remainder(60));
//   final seconds = twoDigits(d.inSeconds.remainder(60));
//   return "$hours:$minutes:$seconds";
// }

// final Map<String, Map<String, String>> reciterDetails = {
//   "Mishary Rashid Al Afasy": {
//     "ar_name": "مشاري راشد العفاسي",
//     "en_name": "Mishary Rashid Al Afasy",
//     "ar_style": "الكويت • حفص عن عاصم",
//     "en_style": "Kuwait • Hafs an Asim",
//   },
//   "Abu Bakr Al Shatri": {
//     "ar_name": "أبو بكر الشاطري",
//     "en_name": "Abu Bakr Al Shatri",
//     "ar_style": "السعودية • حفص عن عاصم",
//     "en_style": "Saudi Arabia • Hafs an Asim",
//   },
//   "Nasser Al Qatami": {
//     "ar_name": "ناصر القطامي",
//     "en_name": "Nasser Al Qatami",
//     "ar_style": "السعودية • حفص عن عاصم",
//     "en_style": "Saudi Arabia • Hafs an Asim",
//   },
//   "Yasser Al Dosari": {
//     "ar_name": "ياسر الدوسري",
//     "en_name": "Yasser Al Dosari",
//     "ar_style": "السعودية • حفص عن عاصم",
//     "en_style": "Saudi Arabia • Hafs an Asim",
//   },
//   "Hani Ar Rifai": {
//     "ar_name": "هاني الرفاعي",
//     "en_name": "Hani Ar Rifai",
//     "ar_style": "السعودية • حفص عن عاصم",
//     "en_style": "Saudi Arabia • Hafs an Asim",
//   },
// };

// String getReciterName(String reciterInEng, bool isArabic) {
//   if (reciterDetails.containsKey(reciterInEng)) {
//     return isArabic
//         ? reciterDetails[reciterInEng]!["ar_name"]!
//         : reciterDetails[reciterInEng]!["en_name"]!;
//   }
//   return reciterInEng;
// }

// String getReciterStyle(String reciterInEng, bool isArabic) {
//   if (reciterDetails.containsKey(reciterInEng)) {
//     return isArabic
//         ? reciterDetails[reciterInEng]!["ar_style"]!
//         : reciterDetails[reciterInEng]!["en_style"]!;
//   }
//   return isArabic ? "قارئ" : "Reciter";
// }

// String _getRevelationPlaceText(String place, bool isArabic) {
//   if (!isArabic) return place;

//   final lowerPlace = place.toLowerCase();
//   if (lowerPlace.contains('mecc') || lowerPlace.contains('makk')) {
//     return 'مكة';
//   } else if (lowerPlace.contains('madin') || lowerPlace.contains('medin')) {
//     return 'المدينة';
//   }
//   return place;
// }
