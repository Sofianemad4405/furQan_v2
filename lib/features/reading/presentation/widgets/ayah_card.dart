import 'package:furqan/core/design/furqan_tokens.dart';
import 'verse_share.dart';
import 'dart:developer';
import 'dart:ui';
import 'package:furqan/features/reading/presentation/widgets/unified_tafsir_dialog.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/features/reading/presentation/widgets/verse_audio_highlight.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/widgets/reciter_selection_sheet.dart';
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

  // Local translation visibility state (replaces global pref)
  bool _showTranslation = true;

  // Share card key for capturing
  final GlobalKey _shareCardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Initialize translation visibility from prefs
    _showTranslation = context.read<Prefs>().showTranslation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchTransliteration();
      _loadSurahMeta();
    });
  }

  @override
  void didUpdateWidget(AyahCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset state when verse changes
    if (oldWidget.verseNumber != widget.verseNumber) {
      setState(() {
        _transliteration = null;
      });
      _fetchTransliteration();
    }
  }

  Future<void> _fetchTransliteration() async {
    try {
      final repo = context.read<VerseResources>();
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

  Future<void> _loadSurahMeta() async {
    try {
      final getAllSurahMetaUseCase = context.read<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted &&
          widget.surahIndex > 0 &&
          widget.surahIndex <= surahs.length) {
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
                const SizedBox(height: FurqanSpace.lg),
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
                    fontSize: FurqanType.stat,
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
                const SizedBox(height: FurqanSpace.xl),
                // Share buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      SizedBox(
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
                                SnackBarHelper.showSnackBarOnce(
                                  context,
                                  'Error sharing: $e',
                                  backgroundColor: Colors.red,
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.image_outlined),
                          label: Text(
                            'reading_share_as_image'.tr(),
                            style: const TextStyle(
                              fontFamily: FurqanType.arabicFamily,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FurqanColors.emerald,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                FurqanRadius.md,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: FurqanSpace.xxl),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show unified Tafsir dialog
  void _showTafsirDialog(BuildContext context, dynamic surah, dynamic verse) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Fallback for surah names
        String surahNameArabic;
        try {
          surahNameArabic = _surahMeta?.titleAr ?? surah.name;
        } catch (_) {
          surahNameArabic = surah.name;
        }

        return UnifiedTafsirDialog(
          surahNumber: int.parse(surah.index.toString()),
          ayahNumber: verse.verseNumber,
          ayahText: verse.text,
          surahNameArabic: surahNameArabic,
          surahNameEnglish: surah.name,
          isDark: isDark,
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
        if (previous.surah?.verses.length != current.surah?.verses.length) {
          return true;
        }
        // Rebuild if this specific verse's bookmark state changed
        if (previous.surah != null &&
            current.surah != null &&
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
              IconButton(
                tooltip: 'reading_share_verse'.tr(),
                onPressed: () => _showShareSheet(context, surah, verse),
                icon: Icon(
                  Icons.share_outlined,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
              Flexible(
                child: GestureDetector(
                  onTap: widget.openSheet,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          widget.localizedSurahName ?? surah.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? const Color(0xff56D4A6)
                                : const Color(0xff1D6E58),
                          ),
                        ),
                      ),
                      const SizedBox(width: FurqanSpace.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: FurqanColors.emerald,
                          borderRadius: BorderRadius.circular(FurqanRadius.sm),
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

        // 3. Controls (Translation toggle, Play, Tafsir)
        Widget buildControls() {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Translation toggle (LEFT of play) - Hidden for Basmala
              if (!isBasmala)
                Semantics(
                  button: true,
                  toggled: _showTranslation,
                  label: 'quran_translation'.tr(),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _showTranslation = !_showTranslation;
                      });
                      // Also save to prefs for persistence
                      context.read<Prefs>().saveShowTranslation(
                        _showTranslation,
                      );
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _showTranslation
                            ? FurqanColors.emerald.withValues(alpha: 0.2)
                            : (isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.grey.shade200),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _showTranslation
                              ? FurqanColors.emerald
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.translate_rounded,
                        color: _showTranslation
                            ? FurqanColors.emerald
                            : (isDark ? Colors.white54 : Colors.black45),
                        size: 22,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(width: 48), // Placeholder for Basmala

              if (!isLandscape) const SizedBox(width: FurqanSpace.lg),

              // Play/Pause button (CENTER)
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    // If already playing the same verse, toggle play/pause
                    final audioVerseNumber = verse.verseNumber;
                    final myTag = 'verse_${surah.index}_$audioVerseNumber';
                    final currentSource = widget.player.audioSource;
                    final currentTag = currentSource is UriAudioSource
                        ? currentSource.tag
                        : null;

                    if (currentTag == myTag) {
                      final state = widget.player.playerState;
                      if (state.processingState == ProcessingState.completed) {
                        await widget.player.seek(Duration.zero);
                        await widget.player.play();
                      } else if (widget.player.playing) {
                        await widget.player.pause();
                      } else {
                        await widget.player.play();
                      }
                      return;
                    }

                    // Prompt reciter selection if not already selected
                    final reciter = await getOrSelectReciter(context);
                    if (reciter == null || !context.mounted) return;

                    // Update cubit with selected reciter
                    context.read<ReadingCubit>().setReciter(reciter.id);

                    // Get audio from cubit
                    final verseAudio = await context
                        .read<ReadingCubit>()
                        .getVerseAudio(surah.index, audioVerseNumber);

                    if (verseAudio == null || verseAudio.path.isEmpty) {
                      log("No audio available for this verse");
                      return;
                    }

                    log("🎵 Loading audio for $myTag");
                    await widget.player.setAudioSource(
                      AudioSource.uri(Uri.file(verseAudio.path), tag: myTag),
                    );
                    await widget.player.play();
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
                          color: FurqanColors.emerald,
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
                          semanticLabel:
                              (playing && !completed
                                      ? 'reading_pause_verse'
                                      : 'reading_play_verse')
                                  .tr(),
                          color: Colors.white,
                          size: 32,
                        ),
                      );
                    },
                  ),
                ),
              ),

              if (!isLandscape) const SizedBox(width: FurqanSpace.lg),

              // Tafsir button (RIGHT of play)
              Semantics(
                button: true,
                label: 'reading_tafsir'.tr(),
                child: GestureDetector(
                  onTap: () => _showTafsirDialog(context, surah, verse),
                  child: Container(
                    width: 48,
                    height: 48,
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
              ),
            ],
          );
        }

        // 4. Translation - uses local state controlled by toggle button
        Widget buildTranslation() {
          if (!_showTranslation) return const SizedBox.shrink();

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
          final showTransliteration = context.read<Prefs>().showTransliteration;
          if (!showTransliteration || _transliteration == null) {
            return const SizedBox.shrink();
          }

          return Text(
            _transliteration!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: FurqanType.label,

              color: isDark
                  ? FurqanColors.emeraldBright
                  : FurqanColors.emeraldInk,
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
                ? FurqanColors.night.withValues(alpha: 0.6)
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
                padding: const EdgeInsets.all(FurqanSpace.lg),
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
                                  const Gap(FurqanSpace.lg),
                                  Divider(
                                    color: isDark
                                        ? Colors.white10
                                        : Colors.black12,
                                  ),
                                  const Gap(FurqanSpace.lg),
                                  buildTransliteration(),
                                  if (context
                                          .read<Prefs>()
                                          .showTransliteration &&
                                      _transliteration != null)
                                    const Gap(FurqanSpace.sm),
                                  buildTranslation(),
                                  const Gap(FurqanSpace.xl),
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
                          const SizedBox(height: FurqanSpace.lg),
                          Divider(
                            color: isDark ? Colors.white10 : Colors.black12,
                          ),
                          const SizedBox(height: FurqanSpace.lg),
                          buildTransliteration(),
                          if (context.read<Prefs>().showTransliteration &&
                              _transliteration != null)
                            const SizedBox(height: FurqanSpace.sm),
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
  State<_AnimatedBookmarkButton> createState() =>
      _AnimatedBookmarkButtonState();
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
    return Semantics(
      toggled: widget.isBookmarked,
      child: IconButton(
        tooltip: 'mushaf_bookmark'.tr(),
        onPressed: () {
          widget.onTap();
          // Always animate on tap for feedback
          _controller.forward(from: 0);
        },
        icon: ScaleTransition(
          scale: _scaleAnimation,
          child: Icon(
            widget.isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            color: widget.isBookmarked
                ? FurqanColors.emerald
                : (widget.isDark ? Colors.white54 : Colors.black45),
            size: 24,
          ),
        ),
      ),
    );
  }
}
