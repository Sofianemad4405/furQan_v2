import 'dart:developer';
import 'dart:ui';
import 'package:furqan/features/reading/presentation/widgets/tafsir_provider_card.dart';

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
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/core/widgets/offline_action_dialog.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';

class AyahCard extends StatefulWidget {
  const AyahCard({
    super.key,
    this.openSheet,
    this.toggleAyahBookmark,
    required this.verseNumber,
    required this.player,
    required this.surahIndex,
    this.localizedSurahName,
  });
  final int verseNumber;
  final Function()? openSheet;
  final Function()? toggleAyahBookmark;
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
  String? _transliteration;
  SurahMeta? _surahMeta;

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
      _fetchTransliteration();
      _loadSurahMeta();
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
        _transliteration = null;
      });
      _checkIfAudioCached();
      _fetchTransliteration();
    }
  }

  Future<void> _fetchTransliteration() async {
    try {
      final repo = sl<ReadingRepo>();
      final transliteration = await repo.getTransliteration(
        widget.surahIndex,
        widget.verseNumber,
      );
      if (mounted) {
        setState(() {
          _transliteration = transliteration;
        });
      }
    } catch (e) {
      log("Error fetching transliteration: $e");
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

  Future<void> _loadSurahMeta() async {
    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted && widget.surahIndex > 0 && widget.surahIndex <= surahs.length) {
        setState(() {
          _surahMeta = surahs[widget.surahIndex - 1];
        });
      }
    } catch (e) {
      log('Error loading surah meta: $e');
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
                    isDarkMode: isDark,
                    surahNameArabic: _surahMeta?.titleAr,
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
                            return TafsirProviderCard(
                              provider: provider,
                              surahNo: int.parse(surah.index.toString()),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return BlocBuilder<ReadingCubit, ReadingState>(
      // Only rebuild when surah or bookmark state changes
      buildWhen: (previous, current) {
        // Always rebuild if surah changed
        if (previous.surah?.index != current.surah?.index) return true;
        // Rebuild if verse count changed
        if (previous.surah?.verses.length != current.surah?.verses.length) return true;
        // Rebuild if this specific verse's bookmark state changed
        if (previous.surah != null && current.surah != null &&
            widget.verseNumber > 0 && 
            widget.verseNumber <= current.surah!.verses.length) {
          final prevVerse = previous.surah!.verses[widget.verseNumber - 1];
          final currVerse = current.surah!.verses[widget.verseNumber - 1];
          return prevVerse.isLiked != currVerse.isLiked;
        }
        return false;
      },
      builder: (context, state) {
        if (state.surah == null ||
            widget.verseNumber < 1 || // verseNumber is 1-indexed
            widget.verseNumber > state.surah!.verses.length) {
          return const SizedBox.shrink();
        }

        final surah = state.surah!;
        // Use 0-based index since verseNumber is 1-indexed (for display)
        final verse = surah.verses[widget.verseNumber - 1];
        // Detect if this is Basmala (verse number 0) - hide like/download for Basmala
        final isBasmala = verse.verseNumber == 0;

        // --- Reusable Content Blocks ---

        // 1. Header (Share, Title, Like)
        Widget buildHeader() {
          return Row(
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
                  mainAxisSize: MainAxisSize.min,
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
              // Hide bookmark button for Basmala (verse 0)
              if (!isBasmala)
                _AnimatedBookmarkButton(
                  isBookmarked: verse.isLiked,
                  isDark: isDark,
                  onTap: () {
                    widget.toggleAyahBookmark?.call();
                  },
                )
              else
                const SizedBox(width: 28), // Placeholder to maintain layout
            ],
          );
        }

        // 2. Verse Audio Highlight
        Widget buildVerseText() {
          return VerseAudioHighlight(
            player: widget.player,
            verseText: verse.text,
            isDark: isDark,
          );
        }

        // 3. Controls (Download, Play, Tafsir)
        Widget buildControls() {
          return Row(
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
                          ? const Color(0xFF10B981).withValues(alpha: 0.2)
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
                                : (isDark ? Colors.white54 : Colors.black45),
                            size: 22,
                          ),
                  ),
                )
              else
                const SizedBox(width: 42), // Placeholder for Basmala

              if (!isLandscape) const SizedBox(width: 16),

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
                  final myTag = 'verse_${surah.index}_$audioVerseNumber';
                  final currentSource = widget.player.audioSource;
                  final currentTag = currentSource is UriAudioSource
                      ? currentSource.tag
                      : null;

                  // If different verse is loaded, load this one
                  if (currentTag != myTag) {
                    log("🎵 Loading audio for $myTag");
                    await widget.player.setAudioSource(
                      AudioSource.uri(Uri.file(verseAudio.path), tag: myTag),
                    );
                    await widget.player.play();
                  } else {
                    // Same verse loaded - toggle play/pause
                    final state = widget.player.playerState;
                    if (state.processingState == ProcessingState.completed) {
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
                        state?.processingState == ProcessingState.completed;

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

              if (!isLandscape) const SizedBox(width: 16),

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
          );
        }

        // 4. Translation - read directly from prefs (no state dependency)
        Widget buildTranslation() {
          final showTranslation = sl<Prefs>().showTranslation;
          if (!showTranslation) return const SizedBox.shrink();

          return Text(
            verse.translation, // Display English translation
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.blueGrey[200] : Colors.blueGrey[600],
            ),
          );
        }

        // 5. Transliteration - read directly from prefs (no state dependency)
        Widget buildTransliteration() {
          final showTransliteration = sl<Prefs>().showTransliteration;
          if (!showTransliteration || _transliteration == null) {
            return const SizedBox.shrink();
          }

          return Text(
            _transliteration!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: isDark
                  ? const Color(0xFF10B981).withValues(alpha: 0.7)
                  : const Color(0xFF0D9488),
              fontFamily: 'Outfit',
            ),
          );
        }

        return Container(
          margin: EdgeInsets.symmetric(horizontal: isLandscape ? 0 : 8),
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
                child: isLandscape
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Left Side: Verse Text (Scrollable)
                          Expanded(
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 16.0,
                                ),
                                child: buildVerseText(),
                              ),
                            ),
                          ),
                          // Vertical Divider
                          Container(
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            color: isDark ? Colors.white10 : Colors.black12,
                          ),
                          // Right Side: Info & Controls
                          SizedBox(
                            width: 220,
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  buildHeader(),
                                  const Gap(16),
                                  Divider(
                                    color: isDark
                                        ? Colors.white10
                                        : Colors.black12,
                                  ),
                                  const Gap(16),
                                  buildTransliteration(),
                                  if (sl<Prefs>().showTransliteration &&
                                      _transliteration != null)
                                    const Gap(8),
                                  buildTranslation(),
                                  const Gap(24),
                                  buildControls(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          buildHeader(),
                          const Gap(20),
                          buildVerseText(),
                          const Gap(20),
                          buildControls(),
                          const SizedBox(height: 16),
                          Divider(
                            color: isDark ? Colors.white10 : Colors.black12,
                          ),
                          const SizedBox(height: 16),
                          buildTransliteration(),
                          if (sl<Prefs>().showTransliteration &&
                              _transliteration != null)
                            const SizedBox(height: 8),
                          buildTranslation(),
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

/// Animated bookmark button with scale and color animation
class _AnimatedBookmarkButton extends StatefulWidget {
  const _AnimatedBookmarkButton({
    required this.isBookmarked,
    required this.isDark,
    required this.onTap,
  });

  final bool isBookmarked;
  final bool isDark;
  final VoidCallback onTap;

  @override
  State<_AnimatedBookmarkButton> createState() => _AnimatedBookmarkButtonState();
}

class _AnimatedBookmarkButtonState extends State<_AnimatedBookmarkButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_AnimatedBookmarkButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Animate when bookmark state changes to true
    if (widget.isBookmarked && !oldWidget.isBookmarked) {
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onTap();
        // Always animate on tap for feedback
        _controller.forward(from: 0);
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Icon(
          widget.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: widget.isBookmarked
              ? const Color(0xFF059669)
              : (widget.isDark ? Colors.white54 : Colors.black45),
          size: 24,
        ),
      ),
    );
  }
}
