import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/widgets/resume_journey_scope.dart';
import '../widgets/sheets/reading_preferences.dart';
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/features/reading/presentation/widgets/ayah_card.dart';
import 'package:furqan/features/reading/presentation/widgets/sheets/surah_selection_sheet.dart';
import 'package:furqan/features/reading/presentation/reading_clock.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/arabic_letter_counter.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';

part 'reading_activity.dart';

class ReadingSessionScreen extends StatefulWidget {
  const ReadingSessionScreen({
    super.key,
    required this.surahIndex,
    this.initialAyahNumber,
  });
  final int surahIndex;
  final int? initialAyahNumber;

  @override
  State<ReadingSessionScreen> createState() => _ReadingSessionScreenState();
}

class _ReadingSessionScreenState extends State<ReadingSessionScreen> {
  late final ReadingClock _clock;
  late final AudioPlayer _player;
  late int _currentSurahIndex;
  List<SurahMeta> _surahs = [];
  late PageController _pageController;
  bool _surahWasChanged = false; // Track if surah was changed
  final Set<int> _readVerseIndices = {};

  int _sessionAyahs = 0;
  bool _surahCompleted = false;
  bool _hasNavigatedVerses =
      false; // Track if user has navigated between verses
  StreamSubscription<PlayerState>? _playerStateSubscription;
  // Track current verse locally so dispose() never reads from a possibly-disposed cubit
  int _lastKnownVerseIndex = 0;

  void _updateState(VoidCallback change) {
    if (mounted) setState(change);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.update(context);
  }

  late final ResumeJourneyService _resumeService;

  @override
  void initState() {
    super.initState();
    _resumeService = ResumeJourneyScope.read(context);
    final progress = context.read<UserProgressCubit>();
    _clock = ReadingClock(
      saveMinutes: (minutes) => progress.recordReadingTime(minutes: minutes),
      onSecond: _onReadingSecond,
    );

    // Stop any playing audio from AudioCubit (listening/tafsir) before starting reading session
    final audioCubit = context.read<AudioCubit>();
    audioCubit.stop();

    _player = AudioPlayer();
    _currentSurahIndex = widget.surahIndex;
    _pageController = PageController(
      initialPage: (widget.initialAyahNumber ?? 1) - 1,
    );

    // Always load the target surah for direct-entry flows (for example resume journey).
    // Without this, the screen can stay in loading when no surah was preloaded upstream.
    final formattedIndex = _currentSurahIndex.toString().padLeft(3, '0');
    context.read<ReadingCubit>().loadSurah(formattedIndex);

    _loadSurahs();
    _setupAutoPlayListener();
    GlobalAudioManager().registerPlayer(_player, 'reading_session');
    // Initialise with the starting ayah so dispose() always has a value
    _lastKnownVerseIndex = (widget.initialAyahNumber ?? 1) - 1;
  }

  Future<void> _openSurahSelectionSheet() async {
    if (_surahs.isEmpty) return;

    final selectedSurahIndex = await showSurahSelectionSheet(
      context: context,
      surahs: _surahs,
      currentSurahIndex: _currentSurahIndex,
    );

    if (selectedSurahIndex != null &&
        selectedSurahIndex != _currentSurahIndex) {
      // User selected a different surah
      setState(() {
        _currentSurahIndex = selectedSurahIndex;
        _surahWasChanged = true; // Mark that surah was changed
      });

      // Reset all counters and timer
      _resetSession();

      // Load the new surah
      if (mounted) {
        final formattedIndex = selectedSurahIndex.toString().padLeft(3, '0');
        context.read<ReadingCubit>().loadSurah(formattedIndex);
      }
    }
  }

  @override
  void dispose() {
    // Save Reading Progress using the locally-tracked verse index.
    // We deliberately avoid context.read<ReadingCubit>() here because the cubit
    // tree may already be detaching and accessing it throws.
    try {
      _resumeService.saveReadingProgress(
        _currentSurahIndex,
        _lastKnownVerseIndex + 1, // ayah is 1-indexed
      );
    } catch (e) {
      debugPrint('⚠️ Failed to save reading progress on dispose: $e');
    }

    _clock.dispose();
    _playerStateSubscription?.cancel();
    GlobalAudioManager().unregisterPlayer('reading_session');
    _player.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    // Use fixed smaller values in landscape to prevent scaling
    final horizontalPadding = isLandscape ? 12.0 : responsive.sp(20);
    final verticalPadding = isLandscape ? 6.0 : responsive.sp(10);
    final titleFontSize = isLandscape ? 10.0 : responsive.fontSize(12);
    final surahFontSize = isLandscape ? 14.0 : responsive.fontSize(16);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        // Report the current verse before leaving
        final currentIndex = context
            .read<ReadingCubit>()
            .state
            .currentVerseIndex;
        _reportActivity(currentIndex);

        if (_surahWasChanged) {
          // Pop both ReadingSession and ModeSelection to avoid stale UI
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Stack(
          children: [
            const Positioned.fill(child: AnimatedBackground()),
            BlocBuilder<ReadingCubit, ReadingState>(
              // Only rebuild when surah, verse index, or status changes
              buildWhen: (previous, current) =>
                  previous.surah?.index != current.surah?.index ||
                  previous.surah?.verses.length !=
                      current.surah?.verses.length ||
                  previous.currentVerseIndex != current.currentVerseIndex ||
                  previous.status != current.status,
              builder: (context, state) {
                // Since data is local, show immediately if surah exists
                if (state.surah == null) {
                  return const Center(
                    child: CircularProgressIndicator(color: FurqanColors.emerald),
                  );
                }

                final surah = state.surah!;
                // Safety: Clamp index to valid range
                final currentVerseIndex = state.currentVerseIndex.clamp(
                  0,
                  surah.verses.length - 1,
                );
                // Always keep the local tracker up to date so dispose() is safe
                _lastKnownVerseIndex = currentVerseIndex;

                // Sync PageController with cubit state
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_pageController.hasClients) {
                    // If we have an initialAyahNumber and haven't scrolled yet, use it
                    if (widget.initialAyahNumber != null &&
                        _pageController.page == 0 &&
                        currentVerseIndex == 0) {
                      // The verses array is now DB-aligned:
                      // Ayah 1 is at index 0, ayah 2 at index 1, etc.
                      // initialAyahNumber is passed as 1-indexed ayah number,
                      // so we convert to 0-indexed: index = ayahNumber - 1
                      final targetIndex = (widget.initialAyahNumber! - 1).clamp(
                        0,
                        surah.verses.length - 1,
                      );
                      _pageController.jumpToPage(targetIndex);
                      context.read<ReadingCubit>().goToVerse(targetIndex);
                    } else if (_pageController.page?.round() !=
                        currentVerseIndex) {
                      _pageController.jumpToPage(currentVerseIndex);
                    }
                  }
                });

                return SafeArea(
                  child: Column(
                    children: [
                      // Top Bar
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: verticalPadding,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppBackButton(
                              onPressed: () {
                                if (_surahWasChanged) {
                                  // Pop both ReadingSession and ModeSelection to avoid stale UI
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              contained: true,
                              containerSize: isLandscape
                                  ? 32
                                  : responsive.sp(40),
                              containerBorderRadius: isLandscape ? 16 : 20,
                              size: isLandscape ? 16 : responsive.iconSize(18),
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            Flexible(
                              child: Column(
                                children: [
                                  Text(
                                    'reading_reading_mode'.tr(),
                                    style: TextStyle(
                                      fontSize: titleFontSize,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.black54,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    _getLocalizedSurahName(surah.name),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: surahFontSize,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            _circleBtn(
                              Icons.more_horiz_rounded,
                              isDark,
                              () => showReadingPreferences(
                                context,
                                isDark,
                                prefs: context.read<Prefs>(),
                                onReciterChanged: () {
                                  if (!mounted) return;
                                  _player.stop();
                                  setState(() {});
                                },
                                onPreferencesChanged: () {
                                  if (mounted) setState(() {});
                                },
                              ),
                              responsive,
                              isLandscape: isLandscape,
                            ),
                          ],
                        ),
                      ),

                      // Main Content
                      Expanded(
                        child: isLandscape
                            ? Row(
                                children: [
                                  // Ayah Card (Left)
                                  Expanded(
                                    flex: 3,
                                    child: PageView.builder(
                                      controller: _pageController,
                                      itemCount: surah.verses.length,
                                      onPageChanged: (index) async {
                                        final prevIndex = context
                                            .read<ReadingCubit>()
                                            .state
                                            .currentVerseIndex;
                                        if (index != prevIndex) {
                                          _reportActivity(prevIndex);
                                        }
                                        await _player.stop();
                                        if (context.mounted) {
                                          context
                                              .read<ReadingCubit>()
                                              .goToVerse(index);
                                        }
                                      },
                                      itemBuilder: (context, index) {
                                        return SingleChildScrollView(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 24.0,
                                            ),
                                            child: AyahCard(
                                              verseNumber: index + 1,
                                              player: _player,
                                              openSheet:
                                                  _openSurahSelectionSheet,
                                              toggleAyahBookmark: () {
                                                context
                                                    .read<ReadingCubit>()
                                                    .toggleLike(index);
                                              },
                                              surahIndex: _currentSurahIndex,
                                              localizedSurahName:
                                                  _getLocalizedSurahName(
                                                    surah.name,
                                                  ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  // Stats (Right Side)
                                  Container(
                                    width: 200,
                                    padding: const EdgeInsets.only(
                                      right: 16,
                                      left: 8,
                                      top: 16,
                                    ),
                                    child: SingleChildScrollView(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _timeChip(
                                            isDark,
                                            responsive,
                                            isLandscape,
                                          ),
                                          const SizedBox(height: FurqanSpace.lg),
                                          _statChip(
                                            Icons.menu_book_rounded,
                                            _localizeNumber(
                                              "$_sessionAyahs",
                                              context,
                                            ),
                                            'reading_stat_ayahs'.tr(),
                                            isDark,
                                            responsive,
                                            isLandscape: isLandscape,
                                            useExpanded: false,
                                          ),
                                          const SizedBox(height: FurqanSpace.lg),
                                          Builder(
                                            builder: (context) {
                                              final progress =
                                                  (currentVerseIndex + 1) /
                                                  surah.verses.length;
                                              final isArabic =
                                                  context.locale.languageCode ==
                                                  'ar';
                                              String message;
                                              if (progress >= 1.0) {
                                                message = isArabic
                                                    ? "أتممت السورة"
                                                    : "Completed";
                                              } else if (progress >= 0.8) {
                                                message = isArabic
                                                    ? "انت على وشك الانتهاء"
                                                    : "Almost Done";
                                              } else if (progress >= 0.5) {
                                                message = isArabic
                                                    ? "انتصفت السورة"
                                                    : "Halfway There";
                                              } else if (progress >= 0.2) {
                                                message = isArabic
                                                    ? "استمر في القراءة"
                                                    : "Keep Going";
                                              } else {
                                                message = isArabic
                                                    ? "بداية موفقة"
                                                    : "Good Start";
                                              }

                                              return _statChip(
                                                Icons.trending_up_rounded,
                                                "${(progress * 100).toInt()}%",
                                                message,
                                                isDark,
                                                responsive,
                                                isLandscape: isLandscape,
                                                useExpanded: false,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  // Stats Row
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: responsive.sp(20),
                                      vertical: responsive.sp(10),
                                    ),
                                    child: Row(
                                      children: [
                                        _timeChip(
                                          isDark,
                                          responsive,
                                          isLandscape,
                                        ),
                                        SizedBox(width: responsive.sp(10)),
                                        _statChip(
                                          Icons.menu_book_rounded,
                                          _localizeNumber(
                                            "$_sessionAyahs",
                                            context,
                                          ),
                                          'reading_stat_ayahs'.tr(),
                                          isDark,
                                          responsive,
                                          isLandscape: isLandscape,
                                        ),
                                        SizedBox(width: responsive.sp(10)),
                                        Builder(
                                          builder: (context) {
                                            final progress =
                                                (currentVerseIndex + 1) /
                                                surah.verses.length;
                                            final isArabic =
                                                context.locale.languageCode ==
                                                'ar';
                                            String message;
                                            if (progress >= 1.0) {
                                              message = isArabic
                                                  ? "أتممت السورة"
                                                  : "Completed";
                                            } else if (progress >= 0.8) {
                                              message = isArabic
                                                  ? "انت على وشك الانتهاء"
                                                  : "Almost Done";
                                            } else if (progress >= 0.5) {
                                              message = isArabic
                                                  ? "انتصفت السورة"
                                                  : "Halfway There";
                                            } else if (progress >= 0.2) {
                                              message = isArabic
                                                  ? "استمر في القراءة"
                                                  : "Keep Going";
                                            } else {
                                              message = isArabic
                                                  ? "بداية موفقة"
                                                  : "Good Start";
                                            }

                                            return _statChip(
                                              Icons.trending_up_rounded,
                                              "${(progress * 100).toInt()}%",
                                              message,
                                              isDark,
                                              responsive,
                                              isLandscape: isLandscape,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                  Gap(responsive.sp(20)),

                                  // Swipeable PageView for verses
                                  Expanded(
                                    child: PageView.builder(
                                      controller: _pageController,
                                      itemCount: surah.verses.length,
                                      onPageChanged: (index) async {
                                        final prevIndex = context
                                            .read<ReadingCubit>()
                                            .state
                                            .currentVerseIndex;
                                        if (index != prevIndex) {
                                          _reportActivity(prevIndex);
                                        }
                                        await _player.stop();
                                        if (context.mounted) {
                                          context
                                              .read<ReadingCubit>()
                                              .goToVerse(index);
                                        }
                                      },
                                      itemBuilder: (context, index) {
                                        return SingleChildScrollView(
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: responsive.sp(20),
                                            ),
                                            child: AyahCard(
                                              verseNumber: index + 1,
                                              player: _player,
                                              openSheet:
                                                  _openSurahSelectionSheet,
                                              toggleAyahBookmark: () {
                                                context
                                                    .read<ReadingCubit>()
                                                    .toggleLike(index);
                                              },
                                              surahIndex: _currentSurahIndex,
                                              localizedSurahName:
                                                  _getLocalizedSurahName(
                                                    surah.name,
                                                  ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                      ),

                      // Bottom Nav
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isLandscape ? 20.0 : responsive.sp(40),
                          vertical: isLandscape ? 8.0 : responsive.sp(24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _circleBtn(
                              Icons.arrow_back_rounded,
                              isDark,
                              () async {
                                await _player.stop();
                                if (mounted) {
                                  final newIndex = (currentVerseIndex - 1)
                                      .clamp(0, surah.verses.length - 1);
                                  _pageController.animateToPage(
                                    newIndex,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                }
                              },
                              responsive,
                              isLandscape: isLandscape,
                            ),
                            Flexible(
                              child: Text(
                                'reading_ayah_of'.tr(
                                  namedArgs: {
                                    'ayah': _localizeNumber(
                                      '${currentVerseIndex + 1}',
                                      context,
                                    ),
                                    'total': _localizeNumber(
                                      '${surah.verses.length}',
                                      context,
                                    ),
                                  },
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: isLandscape
                                      ? 12.0
                                      : responsive.fontSize(14),
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _circleBtn(
                              Icons.arrow_forward_rounded,
                              isDark,
                              () async {
                                await _player.stop();
                                if (mounted) {
                                  final newIndex = (currentVerseIndex + 1)
                                      .clamp(0, surah.verses.length - 1);
                                  _pageController.animateToPage(
                                    newIndex,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                }
                              },
                              responsive,
                              isLandscape: isLandscape,
                            ),
                          ],
                        ),
                      ),
                      Gap(isLandscape ? 8.0 : responsive.sp(20)),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

}
