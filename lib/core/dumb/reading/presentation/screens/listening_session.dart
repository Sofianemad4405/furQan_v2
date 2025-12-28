// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:furqan/core/bgs/bgs.dart';
// import 'package:furqan/core/di/get_it_service.dart';
// import 'package:furqan/core/dumb/reading/presentation/view_models/surah_view_model.dart';
// import 'package:furqan/core/entities/surah_entity.dart';
// import 'package:furqan/core/utils/constants.dart';
// import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
// import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
// import 'package:gap/gap.dart';
// import 'package:just_audio/just_audio.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class ListeningSessionScreen extends StatefulWidget {
//   final SurahViewModel surah;
//   const ListeningSessionScreen({super.key, required this.surah});

//   @override
//   State<ListeningSessionScreen> createState() => _ListeningSessionScreenState();
// }

// class _ListeningSessionScreenState extends State<ListeningSessionScreen>
//     with SingleTickerProviderStateMixin {
//   final player = AudioPlayer();

//   ///Current Playing Surah
//   SurahView? currentPlayingSurah;

//   ///current surah duration
//   Duration? _currentSurahDuration;
//   Duration _currentPosition = Duration.zero;

//   ///All Surahs
//   List<SurahBaseEntity> surahs = [];

//   ///current reciter
//   Map<String, String> reciters = {};
//   String currentReciterName = '';
//   int currentReciterId = 1;
//   bool hasChangedReciter = false;

//   final rc = sl<ReadingCubit>();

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

//     player.playerStateStream.listen((state) {
//       if (state.processingState == ProcessingState.completed) {
//         nextSurah();
//       }
//       if (mounted) setState(() {});
//     });

//     player.positionStream.listen((pos) {
//       if (mounted) setState(() => _currentPosition = pos);
//     });

//     player.durationStream.listen((dur) {
//       if (mounted) setState(() => _currentSurahDuration = dur);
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
//           currentPlayingSurah?.surahAudio[currentReciterId.toString()]?.url ??
//           currentPlayingSurah?.surahAudio["1"]?.url;

//       if (url != null && url.isNotEmpty) {
//         await player.setUrl(url);
//         if (startPosition != null) {
//           await player.seek(startPosition);
//         }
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
//     reciters = await rc.getAvailableReciters();
//     surahs = await rc.getAllSurahs();

//     final prefs = await SharedPreferences.getInstance();
//     final savedReciterId = prefs.getInt('last_reciter_id');
//     final savedPosition = prefs.getInt(
//       'surah_${currentPlayingSurah!.surahNo}_position',
//     );

//     if (reciters.isNotEmpty) {
//       if (savedReciterId != null &&
//           reciters.containsKey(savedReciterId.toString())) {
//         currentReciterId = savedReciterId;
//         currentReciterName = reciters[currentReciterId.toString()] ?? "";
//       } else {
//         String firstReciterId = reciters.keys.first;
//         currentReciterName = reciters[firstReciterId] ?? "";
//         currentReciterId = int.tryParse(firstReciterId) ?? 1;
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
//       await prefs.setInt(
//         'surah_${currentPlayingSurah!.surahNo}_position',
//         player.position.inSeconds,
//       );
//     }
//     await prefs.setInt('last_reciter_id', currentReciterId);
//   }

//   Future<void> controlSurah() async {
//     try {
//       if (player.playing) {
//         await player.pause();
//       } else {
//         if (player.audioSource == null || hasChangedReciter) {
//           final url =
//               currentPlayingSurah?.surahAudio[currentReciterId.toString()]?.url;
//           if (url != null && url.isNotEmpty) {
//             await player.setUrl(url);
//             hasChangedReciter = false;
//           } else {
//             throw Exception('Invalid audio URL');
//           }
//         }
//         await player.play();
//       }
//       if (mounted) setState(() {});
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to play audio: $e')));
//       }
//     }
//   }

//   Future<void> previousSurah() async {
//     if (currentPlayingSurah!.surahNo <= 1) return;
//     player.stop();
//     currentPlayingSurah = await rc.getSurah(currentPlayingSurah!.surahNo - 1);
//     await _initializeAudio();
//     player.play();
//     setState(() {});
//   }

//   Future<void> nextSurah() async {
//     if (currentPlayingSurah!.surahNo >= 114) return;
//     player.stop();
//     currentPlayingSurah = await rc.getSurah(currentPlayingSurah!.surahNo + 1);
//     await _initializeAudio();
//     player.play();
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     _saveProgress();
//     player.dispose();
//     _surahNoAnimationController.dispose();
//     super.dispose();
//   }

//   String _formattedTime(Duration d) {
//     final m = d.inMinutes.toString().padLeft(2, '0');
//     final s = (d.inSeconds % 60).toString().padLeft(2, '0');
//     return "$m:$s";
//   }

//   void _showReciterDialog(bool isDark) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (ctx) => Container(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Select Reciter",
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: isDark ? Colors.white : Colors.black,
//               ),
//             ),
//             const SizedBox(height: 16),
//             ...reciters.entries.map(
//               (r) => ListTile(
//                 onTap: () {
//                   setState(() {
//                     currentReciterName = r.value;
//                     currentReciterId = int.tryParse(r.key) ?? 1;
//                     hasChangedReciter = true;
//                   });
//                   Navigator.pop(ctx);
//                 },
//                 contentPadding: EdgeInsets.zero,
//                 leading: CircleAvatar(
//                   backgroundImage: AssetImage(
//                     recitersImgs[int.tryParse(r.key) ?? 1] ?? recitersImgs[1]!,
//                   ),
//                 ),
//                 title: Text(
//                   r.value,
//                   style: TextStyle(color: isDark ? Colors.white : Colors.black),
//                 ),
//                 trailing: currentReciterName == r.value
//                     ? const Icon(Icons.check, color: Color(0xFF059669))
//                     : null,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       backgroundColor: Colors.transparent,
//       extendBody: true,
//       body: Stack(
//         children: [
//           const Positioned.fill(child: AnimatedBackground()),
//           SafeArea(
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 return SingleChildScrollView(
//                   // physics: const BouncingScrollPhysics(),
//                   child: ConstrainedBox(
//                     constraints: BoxConstraints(
//                       minHeight: constraints.maxHeight,
//                     ),
//                     child: Column(
//                       children: [
//                         // Top Bar
//                         Padding(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 20,
//                             vertical: 10,
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               IconButton(
//                                 icon: Icon(
//                                   Icons.arrow_back_ios_new_rounded,
//                                   color: isDark ? Colors.white : Colors.black,
//                                 ),
//                                 onPressed: () => Navigator.pop(context),
//                               ),
//                               Column(
//                                 children: [
//                                   Text(
//                                     "Listening Mode",
//                                     style: TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.bold,
//                                       color: isDark
//                                           ? Colors.white
//                                           : Colors.black,
//                                     ),
//                                   ),
//                                   Text(
//                                     "Listen to complete Surah",
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: isDark
//                                           ? Colors.white54
//                                           : Colors.black54,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               IconButton(
//                                 icon: Icon(
//                                   Icons.playlist_play_rounded,
//                                   color: isDark ? Colors.white : Colors.black,
//                                 ),
//                                 onPressed: () {},
//                               ), // List placeholder
//                             ],
//                           ),
//                         ),

//                         const Gap(20),

//                         // Main Player Card
//                         Container(
//                           margin: const EdgeInsets.symmetric(horizontal: 24),
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 20,
//                             vertical: 32,
//                           ),
//                           decoration: BoxDecoration(
//                             color: isDark
//                                 ? const Color(0xFF0F172A).withOpacity(0.6)
//                                 : Colors.white.withOpacity(0.9),
//                             borderRadius: BorderRadius.circular(40),
//                             border: Border.all(
//                               color: isDark
//                                   ? Colors.white.withOpacity(0.1)
//                                   : Colors.white,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.15),
//                                 blurRadius: 30,
//                                 offset: const Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             children: [
//                               // Avatar
//                               GestureDetector(
//                                 onTap: () => _showReciterDialog(isDark),
//                                 child: Stack(
//                                   alignment: Alignment.center,
//                                   children: [
//                                     Container(
//                                       width: 140,
//                                       height: 140,
//                                       decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                           color: const Color(
//                                             0xFF059669,
//                                           ).withOpacity(0.3),
//                                           width: 4,
//                                         ),
//                                         boxShadow: [
//                                           BoxShadow(
//                                             color: const Color(
//                                               0xFF059669,
//                                             ).withOpacity(0.2),
//                                             blurRadius: 40,
//                                           ),
//                                         ],
//                                         image: DecorationImage(
//                                           image: AssetImage(
//                                             recitersImgs[currentReciterId] ??
//                                                 recitersImgs[1]!,
//                                           ),
//                                           fit: BoxFit.cover,
//                                         ),
//                                       ),
//                                     ),
//                                     Container(
//                                       width: 140,
//                                       height: 140,
//                                       decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         color: Colors.black.withOpacity(0.3),
//                                       ),
//                                       child: const Icon(
//                                         Icons.edit,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(height: 32),

//                               // Info
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 12,
//                                   vertical: 4,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   border: Border.all(
//                                     color: isDark
//                                         ? Colors.white24
//                                         : Colors.black12,
//                                   ),
//                                   borderRadius: BorderRadius.circular(20),
//                                   color: isDark
//                                       ? Colors.white.withOpacity(0.05)
//                                       : Colors.grey.withOpacity(0.05),
//                                 ),
//                                 child: AnimatedBuilder(
//                                   animation: _surahNoSlideAnimation,
//                                   builder: (context, child) {
//                                     return Transform.translate(
//                                       offset: Offset(
//                                         _surahNoSlideAnimation.value,
//                                         0,
//                                       ),
//                                       child: Text(
//                                         "SURAH ${currentPlayingSurah?.surahNo ?? widget.surah.surahNo}",
//                                         style: const TextStyle(
//                                           fontSize: 10,
//                                           fontWeight: FontWeight.bold,
//                                           color: Color(0xFF059669),
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(height: 12),
//                               Text(
//                                 currentPlayingSurah?.surahName ??
//                                     widget.surah.surahName,
//                                 style: TextStyle(
//                                   fontSize: 28,
//                                   fontWeight: FontWeight.bold,
//                                   color: isDark ? Colors.white : Colors.black,
//                                 ),
//                               ),
//                               Text(
//                                 currentPlayingSurah?.surahNameArabic ??
//                                     widget.surah.surahNameArabic,
//                                 style: const TextStyle(
//                                   fontFamily: 'Amiri',
//                                   fontSize: 22,
//                                   color: Color(0xFF059669),
//                                 ),
//                               ),
//                               const SizedBox(height: 8),

//                               GestureDetector(
//                                 onTap: () => _showReciterDialog(isDark),
//                                 child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Text(
//                                       "Recited by $currentReciterName",
//                                       style: TextStyle(
//                                         fontSize: 14,
//                                         color: isDark
//                                             ? Colors.blueGrey[200]
//                                             : Colors.blueGrey[500],
//                                       ),
//                                     ),
//                                     const Icon(
//                                       Icons.keyboard_arrow_down_rounded,
//                                       size: 16,
//                                       color: Colors.grey,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(height: 32),

//                               // Progress (Above Slider)
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     _formattedTime(_currentPosition),
//                                     style: const TextStyle(
//                                       fontFamily: 'monospace',
//                                       fontSize: 12,
//                                       color: Colors.grey,
//                                     ),
//                                   ),
//                                   Text(
//                                     _formattedTime(
//                                       _currentSurahDuration ?? Duration.zero,
//                                     ),
//                                     style: const TextStyle(
//                                       fontFamily: 'monospace',
//                                       fontSize: 12,
//                                       color: Colors.grey,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 8),
//                               SliderTheme(
//                                 data: SliderThemeData(
//                                   trackHeight: 4,
//                                   thumbShape: const RoundSliderThumbShape(
//                                     enabledThumbRadius: 6,
//                                   ),
//                                   activeTrackColor: const Color(0xFF059669),
//                                   inactiveTrackColor: isDark
//                                       ? Colors.white10
//                                       : Colors.black12,
//                                   thumbColor: const Color(0xFF059669),
//                                   overlayColor: const Color(
//                                     0xFF059669,
//                                   ).withOpacity(0.2),
//                                 ),
//                                 child: Slider(
//                                   value: _currentPosition.inSeconds.toDouble(),
//                                   min: 0,
//                                   max: (_currentSurahDuration?.inSeconds ?? 0)
//                                       .toDouble(),
//                                   onChanged: (v) {
//                                     player.seek(Duration(seconds: v.toInt()));
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(height: 24),

//                               // Controls
//                               FittedBox(
//                                 fit: BoxFit.scaleDown,
//                                 child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     //previous surah
//                                     IconButton(
//                                       padding: EdgeInsets.zero,
//                                       constraints: const BoxConstraints(),
//                                       icon: Icon(
//                                         Icons.skip_previous_rounded,
//                                         size: 28,
//                                         color: isDark
//                                             ? Colors.white
//                                             : Colors.black87,
//                                       ),
//                                       onPressed: previousSurah,
//                                     ),

//                                     const Gap(24),

//                                     //5 seconds back
//                                     IconButton(
//                                       padding: EdgeInsets.zero,
//                                       constraints: const BoxConstraints(),
//                                       icon: Column(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           Icon(
//                                             Icons.replay_5_rounded,
//                                             size: 22,
//                                             color: isDark
//                                                 ? Colors.white54
//                                                 : Colors.black54,
//                                           ),
//                                           const Text(
//                                             "-5s",
//                                             style: TextStyle(fontSize: 9),
//                                           ),
//                                         ],
//                                       ),
//                                       onPressed: () => player.seek(
//                                         Duration(
//                                           seconds:
//                                               (player.position.inSeconds - 5)
//                                                   .clamp(0, 99999),
//                                         ),
//                                       ),
//                                     ),

//                                     const Gap(24),

//                                     //play/pause
//                                     GestureDetector(
//                                       onTap: controlSurah,
//                                       child: Container(
//                                         width: 64,
//                                         height: 64,
//                                         decoration: BoxDecoration(
//                                           color: const Color(0xFF059669),
//                                           shape: BoxShape.circle,
//                                           boxShadow: [
//                                             BoxShadow(
//                                               color: const Color(
//                                                 0xFF059669,
//                                               ).withOpacity(0.4),
//                                               blurRadius: 15,
//                                             ),
//                                           ],
//                                         ),
//                                         child: Icon(
//                                           player.playing
//                                               ? Icons.pause_rounded
//                                               : Icons.play_arrow_rounded,
//                                           color: Colors.white,
//                                           size: 36,
//                                         ),
//                                       ),
//                                     ),

//                                     const Gap(24),

//                                     //5 seconds forward
//                                     IconButton(
//                                       padding: EdgeInsets.zero,
//                                       constraints: const BoxConstraints(),
//                                       icon: Column(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           Icon(
//                                             Icons.forward_5_rounded,
//                                             size: 22,
//                                             color: isDark
//                                                 ? Colors.white54
//                                                 : Colors.black54,
//                                           ),
//                                           const Text(
//                                             "+5s",
//                                             style: TextStyle(fontSize: 9),
//                                           ),
//                                         ],
//                                       ),
//                                       onPressed: () => player.seek(
//                                         Duration(
//                                           seconds:
//                                               player.position.inSeconds + 5,
//                                         ),
//                                       ),
//                                     ),

//                                     const Gap(24),

//                                     //next surah
//                                     IconButton(
//                                       padding: EdgeInsets.zero,
//                                       constraints: const BoxConstraints(),
//                                       icon: Icon(
//                                         Icons.skip_next_rounded,
//                                         size: 28,
//                                         color: isDark
//                                             ? Colors.white
//                                             : Colors.black87,
//                                       ),
//                                       onPressed: nextSurah,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                         const Gap(24),

//                         // Metadata Chips
//                         Padding(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 20,
//                             vertical: 24,
//                           ),
//                           child: Row(
//                             children: [
//                               _metaChip(
//                                 Icons.access_time_rounded,
//                                 "Duration",
//                                 _formattedTime(
//                                   _currentSurahDuration ?? Duration.zero,
//                                 ),
//                                 isDark,
//                               ),
//                               const SizedBox(width: 12),
//                               _metaChip(
//                                 Icons.place_outlined,
//                                 "Type",
//                                 currentPlayingSurah?.revelationPlace ??
//                                     widget.surah.revelationPlace,
//                                 isDark,
//                               ),
//                               const SizedBox(width: 12),
//                               _metaChip(
//                                 Icons.format_list_numbered_rounded,
//                                 "Ayahs",
//                                 "${currentPlayingSurah?.totalAyah ?? widget.surah.totalAyah}",
//                                 isDark,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _metaChip(IconData icon, String label, String value, bool isDark) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//           color: isDark
//               ? const Color(0xFF0F172A).withOpacity(0.5)
//               : Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: isDark
//                 ? Colors.white.withOpacity(0.05)
//                 : Colors.black.withOpacity(0.05),
//           ),
//         ),
//         child: Column(
//           children: [
//             Icon(icon, size: 16, color: const Color(0xFF059669)),
//             const SizedBox(height: 4),
//             Text(
//               label.toUpperCase(),
//               style: const TextStyle(
//                 fontSize: 9,
//                 fontWeight: FontWeight.bold,
//                 letterSpacing: 0.5,
//                 color: Colors.grey,
//               ),
//             ),
//             Text(
//               value,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 12,
//                 color: isDark ? Colors.white : Colors.black,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
