// import 'dart:async';
// import 'dart:developer' as logger;
// import 'dart:math';

// import 'package:confetti/confetti.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import 'package:furqan/core/entities/audio_entity.dart';
// import 'package:furqan/core/entities/surah_entity.dart';
// import 'package:furqan/core/themes/cubit/theme_cubit.dart';
// import 'package:furqan/features/home/presentation/cubit/user_progress_cubit.dart';
// import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
// import 'package:furqan/features/reading/presentation/widgets/all_session_stats.dart';
// import 'package:furqan/features/reading/presentation/widgets/verse_card.dart';
// import 'package:furqan/core/models/main_models/user_progress.dart';
// import 'package:furqan/core/models/external_models/verse_model.dart';
// import 'package:gap/gap.dart';
// import 'package:just_audio/just_audio.dart';

// class ReadingSurah extends StatefulWidget {
//   const ReadingSurah({super.key, required this.surah});

//   final SurahEntity surah;

//   @override
//   State<ReadingSurah> createState() => _ReadingSurahState();
// }

// class _ReadingSurahState extends State<ReadingSurah> {
//   int ayahNumber = 1;
//   final player = AudioPlayer();
//   int ayahsRead = 0;
//   int surahsRead = 0;

//   List<AudioEntity> verseAudios = [];
//   late Timer _timer;
//   int _seconds = 0;

//   late ConfettiController _confettiController;

//   @override
//   void initState() {
//     getVersesAudios();
//     _handleTimer();
//     _confettiController = ConfettiController(
//       duration: const Duration(seconds: 2),
//     );
//     super.initState();
//   }

//   Future<void> _handleTimer() async {
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
//       setState(() {
//         _seconds++;
//       });
//       if (_seconds % 60 == 0) {
//         // final minutes = _seconds ~/ 60;
//         final userProgressCubit = context.read<UserProgressCubit>();
//         final currentProgress = userProgressCubit.state is UserProgressLoaded
//             ? (userProgressCubit.state as UserProgressLoaded).userProgress
//             : null;
//         final currentTotal = currentProgress?.readingMinutes ?? 0;

//         await userProgressCubit.updateUserData({
//           'reading_minutes': currentTotal + 1,
//         });

//         logger.log("✅ Updated minutes in Supabase: ${currentTotal + 1}");
//       }
//     });
//   }

//   int verseHassanat(String verse) {
//     return verse.length * 10;
//   }

//   Future<void> getVersesAudios() async {
//     final audios = await context.read<ReadingCubit>().getVerseAudios(
//       widget.surah.surahNo,
//       ayahNumber,
//     );
//     verseAudios = audios;
//   }

//   void _onSurahCompleted() {
//     setState(() {
//       _confettiController.play();
//     });
//     final userProgressCubit = context.read<UserProgressCubit>();
//     //update user data
//     final currentProgress = userProgressCubit.state is UserProgressLoaded
//         ? (userProgressCubit.state as UserProgressLoaded).userProgress
//         : null;
//     final currentTotal = currentProgress?.surahsRead ?? 0;

//     //update user data
//     context.read<UserProgressCubit>().updateUserData({
//       'surahs_read': currentTotal + 1,
//     });
//   }

//   void _previousAyahHandler() {
//     if (ayahNumber > 1) {
//       setState(() {
//         ayahNumber--;
//       });
//     } else if (ayahNumber == 1) {
//       context.read<ReadingCubit>().toggleToSurahSelectionMode();
//     }
//   }

//   void _nextAyahHandler(
//     int userAyahsRead,
//     UserProgress? currentProgress,
//     ReadingCubit readingCubit,
//   ) async {
//     final userProgressCubit = context.read<UserProgressCubit>();
//     setState(() {
//       if (ayahNumber <= widget.surah.totalAyah) {
//         ayahNumber++;
//         ayahsRead++;
//       }
//     });
//     final currentTotalAyahs = currentProgress?.ayahsRead ?? 0;
//     userProgressCubit.updateUserData({"ayahs_read": currentTotalAyahs + 1});
//     if (ayahNumber == widget.surah.totalAyah) {
//       _onSurahCompleted();
//       if (mounted) {
//         readingCubit.getSurahWithAudioAndTranslation(widget.surah.surahNo + 1);
//       }
//       if (!currentProgress!.surahsReadIds.contains(widget.surah.surahNo)) {
//         final surahsReadIds = currentProgress.surahsReadIds;
//         int surahsRead = currentProgress.surahsRead;
//         surahsReadIds.add(widget.surah.surahNo);
//         surahsRead++;
//         userProgressCubit.updateUserData({
//           'surahs_read': surahsRead,
//           'surahs_read_ids': surahsReadIds,
//         });
//       }
//       if (widget.surah.surahNo == 114) {
//         readingCubit.getSurahWithAudioAndTranslation(1);
//       }
//     }
//     if (currentProgress != null) {
//       final currentHasanat = currentProgress.totalHassanat;
//       final newHasanat =
//           currentHasanat +
//           verseHassanat(widget.surah.arabic1?[ayahNumber - 1] ?? "");
//       userProgressCubit.updateUserData({'total_hassanat': newHasanat});
//     }
//     verseAudios = await readingCubit.getVerseAudios(
//       widget.surah.surahNo,
//       ayahNumber,
//     );
//   }

//   @override
//   void dispose() {
//     _timer.cancel();
//     player.dispose();
//     _confettiController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final readingCubit = context.read<ReadingCubit>();

//     final userProgressCubit = context.read<UserProgressCubit>();
//     final currentProgress = (userProgressCubit.state is UserProgressLoaded)
//         ? (userProgressCubit.state as UserProgressLoaded).userProgress
//         : null;

//     return BlocListener<UserProgressCubit, UserProgressState>(
//       listener: (context, state) {
//         if (state is UserProgressError) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text(state.message)));
//         }
//       },
//       child: BlocBuilder<ThemeCubit, ThemeMode>(
//         builder: (context, state) {
//           return SingleChildScrollView(
//             child: Column(
//               children: [
//                 const Gap(10),
//                 AppBar(
//                   backgroundColor: Colors.transparent,
//                   elevation: 0,
//                   titleSpacing: 0,
//                   title: Row(
//                     children: [
//                       IconButton(
//                         iconSize: 18,
//                         icon: const Icon(Icons.arrow_back),
//                         onPressed: () {
//                           context
//                               .read<ReadingCubit>()
//                               .toggleToSurahSelectionMode();
//                         },
//                       ),
//                       const SizedBox(width: 8),
//                       Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: const Color(0xff00B590).withValues(alpha: 0.1),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: const Icon(
//                           Icons.menu_book_rounded,
//                           color: Color(0xff00B590),
//                           size: 32,
//                         ),
//                       ),
//                       const Gap(12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "reading_reading_mode".tr(),
//                               style: Theme.of(context).textTheme.headlineLarge
//                                   ?.copyWith(color: const Color(0xff00B590)),
//                             ),
//                             Text(
//                               "reading_read_complete_surah".tr(),
//                               style: Theme.of(context).textTheme.bodySmall,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const Gap(20),

//                 ///El headar bta3 elPage
//                 AllSessionStats(seconds: _seconds, ayahsRead: ayahsRead),
//                 const Gap(30),

//                 ///ELcard ely feh elAyah
//                 BlocBuilder<UserProgressCubit, UserProgressState>(
//                   builder: (context, state) {
//                     bool isLiked = false;
//                     if (state is UserProgressLoaded) {
//                       final likes = state.userProgress.likedAyahs;
//                       final surahKey = widget.surah.surahNo.toString();
//                       final surahData = likes[surahKey];

//                       if (surahData != null && surahData is Map) {
//                         final likedAyahs = surahData['liked_ayahs'];
//                         if (likedAyahs is List) {
//                           isLiked = likedAyahs.any((element) {
//                             if (element is Map) {
//                               return element['ayahNo'] == ayahNumber;
//                             }
//                             return false;
//                           });
//                         }
//                       }
//                     }
//                     return VerseCard(
//                       openSheet: () {},
//                       surah: widget.surah,
//                       ayahNumber: ayahNumber,
//                       player: player,
//                       verseAudios: verseAudios,
//                       isLiked: isLiked,
//                       toggleAyahToLikes: () {
//                         logger.log("toggling like for $ayahNumber");

//                         final verse = VerseModel(
//                           surahName: widget.surah.surahName,
//                           surahNameArabic: widget.surah.surahNameArabic,
//                           surahNameArabicLong: widget.surah.surahNameArabicLong,
//                           surahNameTranslation:
//                               widget.surah.surahNameTranslation,
//                           revelationPlace: widget.surah.revelationPlace,
//                           verseEnglish:
//                               widget.surah.english?[ayahNumber - 1] ?? "",
//                           verseArabic1:
//                               widget.surah.arabic1?[ayahNumber - 1] ?? "",
//                           verseArabic2:
//                               widget.surah.arabic2?[ayahNumber - 1] ?? "",
//                           totalAyah: widget.surah.totalAyah,
//                           ayahNo: ayahNumber,
//                           surahNo: widget.surah.surahNo,
//                           verseAudio: {}, // Audio not needed for likes
//                         );

//                         context.read<UserProgressCubit>().toggleAyahLike(verse);
//                       },
//                     );
//                   },
//                 ),
//                 const Gap(20),

//                 ///Previous w Next Ayah
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     ///Previous Ayah
//                     _buildNextOrPrevious(
//                       context: context,
//                       onTap: _previousAyahHandler,
//                       isPrevious: true,
//                     ),
//                     Text(
//                       "reading_ayah_of".tr(
//                         namedArgs: {
//                           'ayah': ayahNumber.toString(),
//                           'total': widget.surah.totalAyah.toString(),
//                         },
//                       ),
//                     ),

//                     ///Next Ayah
//                     _buildNextOrPrevious(
//                       context: context,
//                       onTap: () => _nextAyahHandler(
//                         ayahsRead,
//                         currentProgress,
//                         readingCubit,
//                       ),
//                       isPrevious: false,
//                     ),
//                   ],
//                 ),
//                 const Gap(20),

//                 ///Celebration When achieving target
//                 ConfettiWidget(
//                   confettiController: _confettiController,
//                   blastDirectionality: BlastDirectionality.explosive,
//                   blastDirection: -pi / 2,
//                   emissionFrequency: .2,
//                   numberOfParticles: 25,
//                   gravity: 0.2,
//                   colors: const [
//                     Colors.red,
//                     Colors.blue,
//                     Colors.green,
//                     Colors.orange,
//                     Colors.purple,
//                   ],
//                 ),
//                 const Gap(200),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// Widget _buildNextOrPrevious({
//   required BuildContext context,
//   required GestureTapCallback? onTap,
//   required bool isPrevious,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: Container(
//       decoration: BoxDecoration(
//         color: !isPrevious
//             ? Colors.green
//             : Theme.of(context).colorScheme.onPrimary,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         child: Row(
//           children: [
//             Icon(
//               isPrevious ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
//               size: 12,
//               color: isPrevious
//                   ? Theme.of(context).colorScheme.onSurface
//                   : Colors.white,
//             ),
//             const Gap(10),
//             Text(
//               isPrevious ? "reading_previous".tr() : "reading_next".tr(),
//               style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                 color: isPrevious
//                     ? Theme.of(context).colorScheme.onSurface
//                     : Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }
