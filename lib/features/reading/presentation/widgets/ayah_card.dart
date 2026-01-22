import 'dart:developer';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/features/reading/presentation/widgets/verse_audio_highlight.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_state.dart';
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/core/widgets/offline_action_dialog.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';
import 'package:just_audio/just_audio.dart';
import 'package:like_button/like_button.dart';

class AyahCard extends StatefulWidget {
  const AyahCard({
    super.key,
    this.openSheet,
    this.toggleAyahToLikes,
    required this.verseNumber,
    required this.player,
    required this.surahIndex,
    this.localizedSurahName,
  });
  final int verseNumber;
  final Function()? openSheet;
  final Function()? toggleAyahToLikes;
  final AudioPlayer player;
  final int surahIndex;
  final String? localizedSurahName;

  @override
  State<AyahCard> createState() => _AyahCardState();
}

class _AyahCardState extends State<AyahCard> {
  List<TafsirProviderEntity> tafsirProviders = [];
  VerseTafsirEntity? verseTafsir;
  Map<String, String> reciters = {};
  String currentReciter = "";
  int reciterId = 1;
  bool hasChangedReciter = false;

  // Download state
  bool _isDownloading = false;
  bool _isDownloaded = false;

  // Share card key for capturing
  final GlobalKey _shareCardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Check if audio is already cached (without downloading)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkIfAudioCached();
    });
  }

  @override
  void didUpdateWidget(AyahCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Check cache status when verse changes
    if (oldWidget.verseNumber != widget.verseNumber) {
      setState(() {
        _isDownloading = false;
        _isDownloaded = false;
      });
      _checkIfAudioCached();
    }
  }

  /// Check if audio is cached locally (without downloading)
  Future<void> _checkIfAudioCached() async {
    try {
      final cacheDataSource = sl<ReadingCacheDataSource>();
      final cubit = context.read<ReadingCubit>();
      if (cubit.state.surah == null) return;

      // Get the verse's canonical verseNumber
      final verseIndex =
          widget.verseNumber - 1; // widget.verseNumber is 1-indexed for display
      if (verseIndex < 0 || verseIndex >= cubit.state.surah!.verses.length) {
        return;
      }

      final verse = cubit.state.surah!.verses[verseIndex];
      // Use the verse's actual verseNumber for audio file lookup
      final audioVerseNumber = verse.verseNumber;
      
      // Include reciter ID in cache key
      final reciterId = cubit.state.currentReciterId;
      final cacheKey = '${reciterId}_${cubit.state.surah!.index}';

      final isCached = await cacheDataSource.isVerseCached(
        surahIndex: cacheKey,
        verseNumber: audioVerseNumber,
      );

      if (mounted) {
        setState(() {
          _isDownloaded = isCached;
        });
      }
    } catch (e) {
      log("Error checking cache: $e");
    }
  }

  Future<void> _downloadAudio() async {
    if (_isDownloading) return;

    setState(() {
      _isDownloading = true;
    });

    final cubit = context.read<ReadingCubit>();
    if (cubit.state.surah == null) {
      setState(() {
        _isDownloading = false;
      });
      return;
    }

    // Get the verse's canonical verseNumber for audio file lookup
    final verseIndex =
        widget.verseNumber - 1; // widget.verseNumber is 1-indexed for display
    if (verseIndex < 0 || verseIndex >= cubit.state.surah!.verses.length) {
      setState(() {
        _isDownloading = false;
      });
      return;
    }

    final verse = cubit.state.surah!.verses[verseIndex];
    final audioVerseNumber = verse.verseNumber;

    try {
      log(
        "📥 Downloading audio for verse $audioVerseNumber (display: ${widget.verseNumber})...",
      );
      final audio = await cubit.getVerseAudio(
        cubit.state.surah!.index,
        audioVerseNumber,
      );

      if (mounted) {
        setState(() {
          _isDownloading = false;
          _isDownloaded = audio != null && audio.path.isNotEmpty;
        });
        log("📥 Download complete: ${audio?.path}");
      }
    } catch (e) {
      log("📥 Download failed: $e");
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _isDownloaded = false;
        });
        OfflineActionDialog.show(
          onRetry: () => _downloadAudio(),
          onGoToDownloads: () {
            // Navigate to Settings - Downloaded tab
          },
        );
      }
    }
  }

  /// Show share bottom sheet with beautifully designed verse card
  void _showShareSheet(BuildContext context, dynamic surah, dynamic verse) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Determine if this is basmala (verse number 0)
    final isBasmala = verse.verseNumber == 0;
    // Display verse number: for basmala show as special, otherwise show canonical number
    final displayVerseNumber = isBasmala ? 0 : verse.verseNumber;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1a1a2e) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                // Title
                Text(
                  'reading_share_verse'.tr(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                // The shareable card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ShareableVerseCard(
                    verse: verse,
                    surah: surah,
                    displayVerseNumber: displayVerseNumber,
                    isBasmala: isBasmala,
                    repaintBoundaryKey: _shareCardKey,
                    isArabic: context.locale.languageCode == 'ar',
                  ),
                ),
                const SizedBox(height: 24),
                // Share button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await VerseShareUtils.shareVerse(
                            repaintBoundaryKey: _shareCardKey,
                            surah: surah,
                            verseNumber: displayVerseNumber,
                            isBasmala: isBasmala,
                          );
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error sharing: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.share_rounded),
                      label: Text(
                        'reading_share_as_image'.tr(),
                        style: const TextStyle(
                          fontFamily: "IBM Plex Sans Arabic",
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show Islamic-styled Tafsir dialog
  void _showTafsirDialog(BuildContext context, dynamic surah, dynamic verse) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final readingRepo = sl<ReadingRepo>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.75,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [const Color(0xFF0A2E2E), const Color(0xFF0F3D3E)]
                    : [Colors.white, const Color(0xFFF0F9FF)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFFD4AF37,
                      ).withValues(alpha: isDark ? 0.2 : 0.1),
                      border: Border(
                        bottom: BorderSide(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_stories_rounded,
                            color: Color(0xFFD4AF37),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تفسير الآية',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Amiri',
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Text(
                                'Verse ${verse.verseNumber == 0 ? "Basmala" : verse.verseNumber} - ${surah.name}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(dialogContext),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white10
                                  : Colors.black.withValues(alpha: 0.05),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: isDark ? Colors.white60 : Colors.black45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Flexible(
                    child: FutureBuilder<List<TafsirProviderEntity>>(
                      future: readingRepo.getTafsirProviders(),
                      builder: (context, providersSnapshot) {
                        if (providersSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isDark
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0xFF059669),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Loading Tafsir...',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        if (providersSnapshot.hasError ||
                            !providersSnapshot.hasData) {
                          return Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 48,
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black26,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Unable to load tafsir',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final providers = providersSnapshot.data!;
                        if (providers.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(40),
                            child: Text(
                              'No tafsir available',
                              style: TextStyle(
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          itemCount: providers.length,
                          itemBuilder: (context, index) {
                            final provider = providers[index];
                            return _TafsirProviderCard(
                              provider: provider,
                              surahNo: int.parse(surah.index),
                              ayahNo: verse.verseNumber,
                              isDark: isDark,
                              readingRepo: readingRepo,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> setCurrentReciter(String reciter) async {
    currentReciter = reciter;
    setState(() {});
  }

  ///get tafsir providers
  // Future<void> getTafsirProviders() async {
  //   try {
  //     final providers = await context.read<ReadingCubit>().getTafsirProviders();
  //     setState(() {
  //       tafsirProviders = providers;
  //     });
  //     if (providers.isNotEmpty) {
  //       getVerseTafsir(providers[0].id);
  //     }
  //   } on Exception catch (e) {
  //     log("Error getting tafsir providers: ${e.toString()}");
  //   }
  // }

  ///get verse tafsir
  // Future<VerseTafsirEntity> getVerseTafsir(int tafseerId) async {
  //   final verseTafsir = await context.read<ReadingCubit>().getVerseTafsir(
  //     tafseerId,
  //     widget.verse.,
  //     widget.ayahNumber,
  //   );
  //   return verseTafsir;
  // }

  // void _showReciterSheet(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     isScrollControlled: true,
  //     builder: (context) {
  //       return ClipRRect(
  //         borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
  //         child: BackdropFilter(
  //           filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
  //           child: Container(
  //             height: MediaQuery.of(context).size.height * 0.6,
  //             decoration: BoxDecoration(
  //               color: Theme.of(
  //                 context,
  //               ).colorScheme.inverseSurface.withValues(alpha: 0.9),
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(32),
  //               ),
  //               border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
  //             ),
  //             child: Column(
  //               children: [
  //                 const Gap(20),
  //                 Text(
  //                   "reading_select_reciter".tr(),
  //                   style: Theme.of(context).textTheme.titleLarge,
  //                 ),
  //                 const Gap(20),
  //                 Expanded(
  //                   child: ListView.builder(
  //                     shrinkWrap: true,
  //                     itemCount: reciters.length,
  //                     itemBuilder: (context, index) {
  //                       bool isThisSheikhPlaying =
  //                           currentReciter == reciters.values.toList()[index];
  //                       return Container(
  //                         margin: const EdgeInsets.symmetric(
  //                           horizontal: 16,
  //                           vertical: 4,
  //                         ),
  //                         decoration: BoxDecoration(
  //                           border: isThisSheikhPlaying
  //                               ? Border.all(color: const Color(0xff005C42))
  //                               : null,
  //                           borderRadius: BorderRadius.circular(12),
  //                           color: isThisSheikhPlaying
  //                               ? const Color(0xff005C42).withValues(alpha: 0.1)
  //                               : null,
  //                         ),
  //                         child: ListTile(
  //                           onTap: () {
  //                             setCurrentReciter(
  //                               reciters.values.toList()[index],
  //                             );
  //                             sl<Prefs>().saveReadingModeDefaultReciter(index);
  //                             bool isDifferent = reciterId != index;
  //                             reciterId = index;
  //                             hasChangedReciter = isDifferent;
  //                             Navigator.pop(context);
  //                           },
  //                           leading: Container(
  //                             width: 48,
  //                             height: 48,
  //                             decoration: BoxDecoration(
  //                               shape: BoxShape.circle,
  //                               color: Colors.white,
  //                               border: Border.all(
  //                                 color: Colors.grey,
  //                                 width: 2,
  //                               ),
  //                             ),
  //                             child: ClipOval(
  //                               child: Image.asset(
  //                                 recitersImgs[index]!,
  //                                 fit: BoxFit.cover,
  //                               ),
  //                             ),
  //                           ),
  //                           title: Text(
  //                             reciters.values.toList()[index],
  //                             style: Theme.of(context).textTheme.titleMedium,
  //                           ),
  //                           trailing: Text(
  //                             getReciterStyle(
  //                               reciters.values.toList()[index],
  //                               context.watch<LocaleCubit>().isArabic,
  //                             ),
  //                             style: Theme.of(context).textTheme.bodyMedium
  //                                 ?.copyWith(fontFamily: "Amiri"),
  //                           ),
  //                         ),
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  // void _showTafsirDialog(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return Dialog(
  //         backgroundColor: Colors.transparent,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(32),
  //         ),
  //         child: ClipRRect(
  //           borderRadius: BorderRadius.circular(32),
  //           child: BackdropFilter(
  //             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
  //             child: Container(
  //               height: 500,
  //               width: double.infinity,
  //               decoration: BoxDecoration(
  //                 color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
  //                 borderRadius: BorderRadius.circular(32),
  //                 border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
  //               ),
  //               child: Padding(
  //                 padding: const EdgeInsets.all(16.0),
  //                 child: Column(
  //                   children: [
  //                     Row(
  //                       children: [
  //                         SvgPicture.asset(
  //                           "assets/svgs/bookopen-icon.svg",
  //                           height: 24,
  //                           width: 24,
  //                           colorFilter: const ColorFilter.mode(
  //                             Color(0xff72C1A6),
  //                             BlendMode.srcIn,
  //                           ),
  //                         ),
  //                         const Gap(5),
  //                         Text(
  //                           "reading_tafsir_ayah".tr(
  //                             namedArgs: {'ayah': widget.verse.surahIndex},
  //                           ),
  //                           style: Theme.of(context).textTheme.headlineSmall,
  //                         ),
  //                         const Spacer(),
  //                         GestureDetector(
  //                           onTap: () {
  //                             Navigator.pop(context);
  //                           },
  //                           child: const Icon(Icons.close, size: 16),
  //                         ),
  //                       ],
  //                     ),
  //                     const Gap(5),
  //                     Text(
  //                       "reading_explore_tafsir".tr(),
  //                       style: Theme.of(context).textTheme.bodySmall,
  //                       textAlign: TextAlign.center,
  //                     ),
  //                     const Gap(5),
  //                     Container(
  //                       decoration: BoxDecoration(
  //                         color: Theme.of(
  //                           context,
  //                         ).colorScheme.surfaceContainerHighest,
  //                         borderRadius: const BorderRadius.all(
  //                           Radius.circular(8),
  //                         ),
  //                       ),
  //                       child: Padding(
  //                         padding: const EdgeInsets.all(8.0),
  //                         child: Text(
  //                           "reading_tafsirs_available".tr(
  //                             namedArgs: {
  //                               'count': tafsirProviders.length.toString(),
  //                             },
  //                           ),
  //                           style: Theme.of(context).textTheme.titleSmall,
  //                         ),
  //                       ),
  //                     ),
  //                     const Gap(5),
  //                     Expanded(
  //                       child: ListView.builder(
  //                         shrinkWrap: true,
  //                         itemCount: tafsirProviders.length,
  //                         itemBuilder: (context, index) {
  //                           final tafsirProvider = tafsirProviders[index];
  //                           return Padding(
  //                             padding: const EdgeInsets.all(4.0),
  //                             child: BlocBuilder<ThemeCubit, ThemeMode>(
  //                               builder: (context, state) {
  //                                 return TafsirProviderTile(
  //                                   tafsirProvider: tafsirProvider,
  //                                   isDark: state == ThemeMode.dark,
  //                                   children: [
  //                                     FutureBuilder(
  //                                       future: getVerseTafsir(
  //                                         tafsirProvider.id,
  //                                       ),
  //                                       builder: (context, snapshot) {
  //                                         if (snapshot.connectionState ==
  //                                             ConnectionState.waiting) {
  //                                           return const Center(
  //                                             child:
  //                                                 CircularProgressIndicator(),
  //                                           );
  //                                         } else if (snapshot.hasError) {
  //                                           return Text(
  //                                             "Error: ${snapshot.error}",
  //                                           );
  //                                         } else if (!snapshot.hasData) {
  //                                           return Text(
  //                                             "reading_no_tafsir".tr(),
  //                                           );
  //                                         }
  //                                         final verseTafsir = snapshot.data!;
  //                                         return Container(
  //                                           decoration: BoxDecoration(
  //                                             color: state == ThemeMode.dark
  //                                                 ? QuranAppTheme
  //                                                       .tafsirSecondContainerBorderDark
  //                                                 : Colors.transparent,
  //                                             border: Border.all(
  //                                               width: 0.2,
  //                                               color: const Color(0xff9EEAC7),
  //                                             ),
  //                                             borderRadius:
  //                                                 const BorderRadius.all(
  //                                                   Radius.circular(8),
  //                                                 ),
  //                                           ),
  //                                           child: Padding(
  //                                             padding: const EdgeInsets.all(16),
  //                                             child: Column(
  //                                               children: [
  //                                                 Row(
  //                                                   children: [
  //                                                     Container(
  //                                                       decoration: BoxDecoration(
  //                                                         borderRadius:
  //                                                             const BorderRadius.all(
  //                                                               Radius.circular(
  //                                                                 8,
  //                                                               ),
  //                                                             ),
  //                                                         color: const Color(
  //                                                           0xff00B578,
  //                                                         ).withValues(alpha: 0.05),
  //                                                         border: Border.all(
  //                                                           width: 0.2,
  //                                                           color: const Color(
  //                                                             0xff9EEAC7,
  //                                                           ),
  //                                                         ),
  //                                                       ),
  //                                                       child: Padding(
  //                                                         padding:
  //                                                             const EdgeInsets.symmetric(
  //                                                               horizontal: 12,
  //                                                               vertical: 4,
  //                                                             ),
  //                                                         child: Text(
  //                                                           "${'quran_ayah'.tr()} ${widget.ayahNumber}",
  //                                                           style: Theme.of(context)
  //                                                               .textTheme
  //                                                               .bodySmall
  //                                                               ?.copyWith(
  //                                                                 color: const Color(
  //                                                                   0xff00B578,
  //                                                                 ),
  //                                                               ),
  //                                                         ),
  //                                                       ),
  //                                                     ),
  //                                                     const Spacer(),
  //                                                     Text(
  //                                                       "Tafseer ID: ${tafsirProvider.id}",
  //                                                       style: Theme.of(context)
  //                                                           .textTheme
  //                                                           .bodySmall
  //                                                           ?.copyWith(
  //                                                             color:
  //                                                                 const Color(
  //                                                                   0xff00B578,
  //                                                                 ),
  //                                                           ),
  //                                                     ),
  //                                                   ],
  //                                                 ),
  //                                                 const Gap(10),
  //                                                 Text(
  //                                                   verseTafsir.text,
  //                                                   style: Theme.of(context)
  //                                                       .textTheme
  //                                                       .bodyLarge
  //                                                       ?.copyWith(
  //                                                         fontFamily: "Amiri",
  //                                                       ),
  //                                                   // textDirection:
  //                                                   //     TextDirection.,
  //                                                 ),
  //                                               ],
  //                                             ),
  //                                           ),
  //                                         );
  //                                       },
  //                                     ),
  //                                   ],
  //                                 );
  //                               },
  //                             ),
  //                           );
  //                         },
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  // Widget _buildReciterAvatar() {
  //   if (reciters.isEmpty) {
  //     return const SizedBox(width: 48, height: 48);
  //   }
  //   return GestureDetector(
  //     onTap: () {},
  //     child: Container(
  //       width: 48,
  //       height: 48,
  //       decoration: BoxDecoration(
  //         shape: BoxShape.circle,
  //         color: Colors.white,
  //         border: Border.all(color: const Color(0xFF059669), width: 2),
  //         boxShadow: [
  //           BoxShadow(
  //             color: const Color(0xFF059669).withValues(alpha: 0.3),
  //             blurRadius: 8,
  //           ),
  //         ],
  //       ),
  //       child: ClipOval(
  //         child: Image.asset(
  //           recitersImgs[reciterId] ?? recitersImgs[1]!,
  //           fit: BoxFit.cover,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<ReadingCubit, ReadingState>(
      builder: (context, state) {
        log(
          '🟡 AyahCard build: verseNumber=${widget.verseNumber}, surah=${state.surah?.index}, verses=${state.surah?.verses.length}',
        );

        if (state.surah == null ||
            widget.verseNumber < 1 || // verseNumber is 1-indexed
            widget.verseNumber > state.surah!.verses.length) {
          log(
            '🔴 AyahCard: Invalid index! verseNumber=${widget.verseNumber}, length=${state.surah?.verses.length}',
          );
          return const SizedBox.shrink();
        }

        final surah = state.surah!;
        // Use 0-based index since verseNumber is 1-indexed (for display)
        final verse = surah.verses[widget.verseNumber - 1];
        // Detect if this is Basmala (verse number 0) - hide like/download for Basmala
        final isBasmala = verse.verseNumber == 0;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * 0.4,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.white,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => _showShareSheet(context, surah, verse),
                          child: Icon(
                            Icons.share_outlined,
                            color: isDark ? Colors.white54 : Colors.black45,
                          ),
                        ),
                        GestureDetector(
                          onTap: widget.openSheet,
                          child: Row(
                            children: [
                              Text(
                                widget.localizedSurahName ?? surah.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? const Color(0xff56D4A6)
                                      : const Color(0xff1D6E58),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF059669),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "${widget.surahIndex}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Hide like button for Basmala (verse 0)
                        if (!isBasmala)
                          LikeButton(
                            size: 28,
                            isLiked: verse.isLiked,
                            circleColor: const CircleColor(
                              start: Color(0xFFFF5722),
                              end: Color(0xFFE91E63),
                            ),
                            bubblesColor: const BubblesColor(
                              dotPrimaryColor: Color(0xFFE91E63),
                              dotSecondaryColor: Color(0xFFFF5722),
                            ),
                            likeBuilder: (bool isLiked) {
                              return Icon(
                                isLiked ? Iconsax.heart5 : Iconsax.heart,
                                color: isLiked
                                    ? Colors.red
                                    : (isDark ? Colors.white54 : Colors.black45),
                                size: 24,
                              );
                            },
                            onTap: (isLiked) async {
                              // Call the toggle function and return the new state
                              widget.toggleAyahToLikes?.call();
                              return !isLiked;
                            },
                          )
                        else
                          const SizedBox(width: 28), // Placeholder to maintain layout
                      ],
                    ),
                    const Gap(20),
                    // Verse Text with Animated Audio Sync
                    VerseAudioHighlight(
                      player: widget.player,
                      verseText: verse.text,
                      isDark: isDark,
                    ),
                    const Gap(20),
                    // Controls - Order: Reciter | Download | PLAY/PAUSE (center) | Translate
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Download button (LEFT of play) - Hidden for Basmala
                        if (!isBasmala)
                          GestureDetector(
                            onTap: _isDownloading ? null : _downloadAudio,
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: _isDownloaded
                                    ? const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.2)
                                    : (isDark
                                          ? Colors.white.withValues(alpha: 0.1)
                                          : Colors.grey.shade200),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _isDownloaded
                                      ? const Color(0xFF10B981)
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: _isDownloading
                                  ? const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Color(0xFF059669),
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      _isDownloaded
                                          ? Icons.download_done_rounded
                                          : Icons.download_rounded,
                                      color: _isDownloaded
                                          ? const Color(0xFF10B981)
                                          : (isDark
                                                ? Colors.white54
                                                : Colors.black45),
                                      size: 22,
                                    ),
                            ),
                          )
                        else
                          const SizedBox(width: 42), // Placeholder for Basmala
                        const SizedBox(width: 16),
                        // Play/Pause button (CENTER)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            // Use the verse's canonical verseNumber for audio file lookup
                            final audioVerseNumber = verse.verseNumber;

                            // Get audio from cubit using the canonical verseNumber
                            final verseAudio = await context
                                .read<ReadingCubit>()
                                .getVerseAudio(surah.index, audioVerseNumber);

                            if (verseAudio == null || verseAudio.path.isEmpty) {
                              log("No audio available for this verse");
                              return;
                            }

                            // Use tag to identify the current source
                            final myTag =
                                'verse_${surah.index}_$audioVerseNumber';
                            final currentSource = widget.player.audioSource;
                            final currentTag = currentSource is UriAudioSource
                                ? currentSource.tag
                                : null;

                            // If different verse is loaded, load this one
                            if (currentTag != myTag) {
                              log("🎵 Loading audio for $myTag");
                              await widget.player.setAudioSource(
                                AudioSource.uri(
                                  Uri.file(verseAudio.path),
                                  tag: myTag,
                                ),
                              );
                              await widget.player.play();
                            } else {
                              // Same verse loaded - toggle play/pause
                              final state = widget.player.playerState;
                              if (state.processingState ==
                                  ProcessingState.completed) {
                                await widget.player.seek(Duration.zero);
                                await widget.player.play();
                              } else if (widget.player.playing) {
                                await widget.player.pause();
                              } else {
                                await widget.player.play();
                              }
                            }
                          },
                          child: StreamBuilder<PlayerState>(
                            stream: widget.player.playerStateStream,
                            builder: (context, snapshot) {
                              final state = snapshot.data;
                              final playing = state?.playing ?? false;
                              final completed =
                                  state?.processingState ==
                                  ProcessingState.completed;

                              return Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF059669),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF059669,
                                      ).withValues(alpha: 0.4),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  (playing && !completed)
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Tafsir button (RIGHT of play)
                        GestureDetector(
                          onTap: () => _showTafsirDialog(context, surah, verse),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.grey.shade200,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.auto_stories_rounded,
                              color: isDark ? Colors.white54 : Colors.black45,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(color: isDark ? Colors.white10 : Colors.black12),
                    const SizedBox(height: 16),
                    // Translation
                    BlocBuilder<UserProgressCubit, UserProgressState>(
                      builder: (context, state) {
                        bool showTranslation = true;
                        if (!state.isLoading) {
                          showTranslation = sl<Prefs>().showTranslation;
                        }
                        if (!showTranslation) return const SizedBox.shrink();

                        return Text(
                          verse.translation, // Display English translation
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? Colors.blueGrey[200]
                                : Colors.blueGrey[600],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Expandable Tafsir Provider Card
class _TafsirProviderCard extends StatefulWidget {
  final TafsirProviderEntity provider;
  final int surahNo;
  final int ayahNo;
  final bool isDark;
  final ReadingRepo readingRepo;

  const _TafsirProviderCard({
    required this.provider,
    required this.surahNo,
    required this.ayahNo,
    required this.isDark,
    required this.readingRepo,
  });

  @override
  State<_TafsirProviderCard> createState() => _TafsirProviderCardState();
}

class _TafsirProviderCardState extends State<_TafsirProviderCard> {
  bool _isExpanded = false;
  VerseTafsirEntity? _tafsir;
  bool _isLoading = false;
  String? _error;

  Future<void> _loadTafsir() async {
    if (_tafsir != null || _isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final tafsir = await widget.readingRepo.getVerseTafsir(
        widget.provider.id,
        widget.surahNo,
        widget.ayahNo,
      );
      setState(() {
        _tafsir = tafsir;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
        if (_isExpanded) {
          _loadTafsir();
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isExpanded
                ? const Color(0xFFD4AF37).withValues(alpha: 0.4)
                : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            // Provider Header (tappable)
            GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
                if (_isExpanded) {
                  _loadTafsir();
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: Color(0xFF10B981),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.provider.name ?? 'Tafsir',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          Text(
                            widget.provider.language ?? '',
                            style: TextStyle(
                              fontSize: 11,
                              color: widget.isDark
                                  ? Colors.white54
                                  : Colors.black45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: widget.isDark ? Colors.white38 : Colors.black38,
                    ),
                  ],
                ),
              ),
            ),

            // Expandable Content
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: _isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFD4AF37),
                              ),
                            ),
                          ),
                        ),
                      )
                    : _error != null
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Error loading tafsir',
                          style: TextStyle(
                            color: widget.isDark
                                ? Colors.white54
                                : Colors.black45,
                          ),
                        ),
                      )
                    : _tafsir != null
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: widget.isDark
                              ? Colors.black.withValues(alpha: 0.2)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          _tafsir!.text,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16,
                            height: 1.8,
                            color: widget.isDark
                                ? Colors.white
                                : Colors.black87,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
