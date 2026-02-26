import 'dart:async';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/features/reading/presentation/widgets/ayah_card.dart';
import 'package:furqan/features/reading/presentation/widgets/sheets/surah_selection_sheet.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/arabic_letter_counter.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';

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
  int _seconds = 0;
  Timer? _timer;
  late final AudioPlayer _player;
  late int _currentSurahIndex;
  List<SurahMeta> _surahs = [];
  late PageController _pageController;
  bool _surahWasChanged = false; // Track if surah was changed
  final Set<int> _readVerseIndices = {};
  int _lastReportedSeconds = 0;

  int _sessionAyahs = 0;
  bool _surahCompleted = false;
  bool _hasNavigatedVerses =
      false; // Track if user has navigated between verses
  StreamSubscription<PlayerState>? _playerStateSubscription;
  // Track current verse locally so dispose() never reads from a possibly-disposed cubit
  int _lastKnownVerseIndex = 0;

  @override
  void initState() {
    super.initState();

    // Stop any playing audio from AudioCubit (listening/tafsir) before starting reading session
    final audioCubit = sl<AudioCubit>();
    audioCubit.stop();

    _player = AudioPlayer();
    _currentSurahIndex = widget.surahIndex;
    _pageController = PageController(
      initialPage: (widget.initialAyahNumber ?? 1) - 1,
    );
    _startTimer();
    _loadSurahs();
    _setupAutoPlayListener();
    GlobalAudioManager().registerPlayer(_player, 'reading_session');
    // Initialise with the starting ayah so dispose() always has a value
    _lastKnownVerseIndex = (widget.initialAyahNumber ?? 1) - 1;
  }

  void _setupAutoPlayListener() {
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handleAudioCompleted();
      }
    });
  }

  Future<void> _handleAudioCompleted() async {
    if (!mounted) return;

    final prefs = sl<Prefs>();
    if (!prefs.autoPlay) return;

    final readingCubit = context.read<ReadingCubit>();
    final currentState = readingCubit.state;
    final surah = currentState.surah;

    if (surah == null) return;

    final currentIndex = currentState.currentVerseIndex;
    final nextIndex = currentIndex + 1;

    // Check if we have more verses
    if (nextIndex < surah.verses.length) {
      // Navigate to next ayah
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      // Play next ayah audio after a short delay
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      final verse = surah.verses[nextIndex];
      final verseAudio = await readingCubit.getVerseAudio(
        surah.index,
        verse.verseNumber,
      );

      if (verseAudio != null && verseAudio.path.isNotEmpty) {
        // Stop all other audio before playing (fire-and-forget)
        GlobalAudioManager().stopAllExcept('reading_session');
        await _player.setAudioSource(
          AudioSource.uri(
            Uri.file(verseAudio.path),
            tag: 'verse_${surah.index}_${verse.verseNumber}',
          ),
        );
        await _player.play();
      }
    }
  }

  Future<void> _loadSurahs() async {
    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted) {
        setState(() {
          _surahs = surahs;
        });
      }
    } catch (e) {
      // Failed to load surahs - sheet will be disabled
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _seconds++);
        // Report time every second to DB
        final currentIndex = context
            .read<ReadingCubit>()
            .state
            .currentVerseIndex;
        _reportActivity(currentIndex);
      }
    });
  }

  void _resetSession() {
    setState(() {
      _seconds = 0;
      _lastReportedSeconds = 0;

      _sessionAyahs = 0;
      _surahCompleted = false;
      _hasNavigatedVerses = false;
      _readVerseIndices.clear();
    });
    // Stop and reset audio player
    _player.stop();
  }

  void _reportActivity(int verseIndex) {
    if (!mounted) return;
    final cubit = context.read<ReadingCubit>();
    final surah = cubit.state.surah;
    if (surah == null) return;

    final userProgressCubit = context.read<UserProgressCubit>();
    final homeCubit = context.read<HomeCubit>();

    // Report reading time every second for real-time updates
    final currentTotalSeconds = _seconds;
    final secondsSinceLastReport = currentTotalSeconds - _lastReportedSeconds;

    if (secondsSinceLastReport >= 1) {
      _lastReportedSeconds = currentTotalSeconds;
      final minutesToAdd = secondsSinceLastReport / 60.0;
      userProgressCubit.recordReadingTime(minutes: minutesToAdd);
    }

    // Report verse completion stats (only once per verse)
    if (!_readVerseIndices.contains(verseIndex)) {
      _readVerseIndices.add(verseIndex);
      final verse = surah.verses[verseIndex];

      // Calculate hassanat based on Arabic letters only
      // The RPC will calculate: letters_count * 10
      final lettersCount = countArabicLetters(verse.text);

      _sessionAyahs += 1;

      // Report ayah read - RPC will update BOTH tables with hassanat
      userProgressCubit.readAyah(
        surahId: _currentSurahIndex,
        ayahId: verseIndex + 1, // ayah numbers are 1-indexed
        lettersCount: lettersCount,
      );

      // Mark that user has navigated between verses (if they've read more than one)
      if (_readVerseIndices.length > 1) {
        _hasNavigatedVerses = true;
      }

      // Check if user completed the entire surah
      // Requirements:
      // 1. User is on the last verse
      // 2. User has actually navigated through verses (not just opened the last verse)
      // 3. User has read ALL verses in the surah
      final isLastVerse = verseIndex == surah.verses.length - 1;
      final allVersesRead = _readVerseIndices.length >= surah.verses.length;

      if (isLastVerse &&
          _hasNavigatedVerses &&
          allVersesRead &&
          !_surahCompleted) {
        _surahCompleted = true;
        // Report surah completion - updates BOTH tables
        userProgressCubit.finishSurah(surahId: _currentSurahIndex);
      }

      // Refresh home screen and stats data to reflect new progress
      homeCubit.loadHome();
    }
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
      sl<ResumeJourneyService>().saveReadingProgress(
        _currentSurahIndex,
        _lastKnownVerseIndex + 1, // ayah is 1-indexed
      );
    } catch (e) {
      debugPrint('⚠️ Failed to save reading progress on dispose: $e');
    }

    _timer?.cancel();
    _playerStateSubscription?.cancel();
    GlobalAudioManager().unregisterPlayer('reading_session');
    _player.dispose();
    _pageController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  String _localizeNumber(String input, BuildContext context) {
    if (context.locale.languageCode != 'ar') return input;
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }

  /// Get localized surah name from _surahs list
  String _getLocalizedSurahName(String fallbackName) {
    if (_surahs.isEmpty ||
        _currentSurahIndex < 1 ||
        _currentSurahIndex > _surahs.length) {
      return fallbackName;
    }
    final surahMeta = _surahs[_currentSurahIndex - 1];
    final isArabic = context.locale.languageCode == 'ar';
    return isArabic ? surahMeta.titleAr : surahMeta.title;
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
                    child: CircularProgressIndicator(color: Color(0xFF059669)),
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
                              () => _showPreferencesSheet(context, isDark),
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
                                        if (mounted) {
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
                                          _statChip(
                                            Icons.timer_outlined,
                                            _localizeNumber(
                                              _formattedTime,
                                              context,
                                            ),
                                            'reading_stat_time'.tr(),
                                            isDark,
                                            responsive,
                                            isLandscape: isLandscape,
                                            useExpanded: false,
                                          ),
                                          const SizedBox(height: 16),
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
                                          const SizedBox(height: 16),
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
                                        _statChip(
                                          Icons.timer_outlined,
                                          _localizeNumber(
                                            _formattedTime,
                                            context,
                                          ),
                                          'reading_stat_time'.tr(),
                                          isDark,
                                          responsive,
                                          isLandscape: isLandscape,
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
                                        if (mounted) {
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
                                      '$currentVerseIndex',
                                      context,
                                    ),
                                    'total': _localizeNumber(
                                      '${surah.verses.length - 1}',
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

  Widget _statChip(
    IconData icon,
    String val,
    String label,
    bool isDark,
    Responsive responsive, {
    bool isLandscape = false,
    bool useExpanded = true,
  }) {
    // Fixed smaller values in landscape
    final verticalPadding = isLandscape ? 6.0 : responsive.sp(12);
    final borderRadius = isLandscape ? 10.0 : responsive.radius(16);
    final iconSize = isLandscape ? 14.0 : responsive.iconSize(18);
    final valFontSize = isLandscape ? 10.0 : responsive.fontSize(13);
    final labelFontSize = isLandscape ? 8.0 : responsive.fontSize(10);
    final spacing = isLandscape ? 2.0 : responsive.sp(4);

    final child = Container(
      width: useExpanded ? null : double.infinity,
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: iconSize, color: const Color(0xFF059669)),
          SizedBox(height: spacing),
          Flexible(
            child: Text(
              val,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: valFontSize,
                color: isDark ? Colors.white : Colors.black,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: labelFontSize,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (useExpanded) {
      return Expanded(child: child);
    }
    return child;
  }

  Widget _circleBtn(
    IconData icon,
    bool isDark,
    VoidCallback onTap,
    Responsive responsive, {
    bool isLandscape = false,
  }) {
    final padding = isLandscape ? 6.0 : responsive.sp(10);
    final iconSize = isLandscape ? 16.0 : responsive.iconSize(20);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  void _showPreferencesSheet(BuildContext context, bool isDark) {
    final prefs = sl<Prefs>();
    final responsive = Responsive(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // Fixed sizes for landscape to prevent scaling up
    final double padding = isLandscape ? 24.0 : responsive.sp(24);
    final double titleSize = isLandscape ? 18.0 : responsive.fontSize(20);
    final double iconContainerSize = isLandscape ? 40.0 : responsive.sp(40);
    final double iconSize = isLandscape ? 20.0 : responsive.iconSize(20);
    final double fontSizeMain = isLandscape ? 14.0 : responsive.fontSize(14);
    final double fontSizeSub = isLandscape ? 12.0 : responsive.fontSize(12);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (sheetContext) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isLandscape ? 600 : double.infinity,
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: StatefulBuilder(
            builder: (sheetContext, setSheetState) {
              // 1. Reciter Card Component
              final reciterWidget = BlocBuilder<ReadingCubit, ReadingState>(
                // Only rebuild when reciter changes
                buildWhen: (previous, current) =>
                    previous.currentReciterId != current.currentReciterId,
                builder: (context, state) {
                  final currentReciter = state.currentReciter;
                  final isArabic = context.locale.languageCode == 'ar';
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showReciterSelectionSheet(context, isDark);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isLandscape ? 16 : responsive.sp(16),
                        vertical: isLandscape ? 12 : responsive.sp(12),
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: iconContainerSize,
                            height: iconContainerSize,
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF059669,
                              ).withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.headphones_outlined,
                              color: const Color(0xFF059669),
                              size: iconSize,
                            ),
                          ),
                          SizedBox(width: isLandscape ? 16 : responsive.sp(16)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'reading_select_reciter'.tr(),
                                  style: TextStyle(
                                    color: isDark ? Colors.white : Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: fontSizeMain,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isArabic
                                      ? (currentReciter?.nameAr ?? 'Unknown')
                                      : (currentReciter?.nameEn ?? 'Unknown'),
                                  style: TextStyle(
                                    fontSize: fontSizeSub,
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.black54,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: isLandscape ? 14 : responsive.iconSize(14),
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );

              // 2. Switches List Component (Translation removed - now on ayah card)
              final switchesList = [
                _buildPreferenceSwitch(
                  icon: Icons.abc_rounded,
                  title: 'settings_show_transliteration'.tr(),
                  value: prefs.showTransliteration,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: isLandscape,
                  onChanged: (val) {
                    prefs.saveShowTransliteration(val);
                    setSheetState(() {});
                    context.read<SettingsCubit>().updatePreferences(
                      showTransliteration: val,
                    );
                    setState(() {});
                  },
                ),
                SizedBox(height: isLandscape ? 10 : responsive.sp(12)),
                _buildPreferenceSwitch(
                  icon: Icons.skip_next_rounded,
                  title: 'settings_auto_play'.tr(),
                  value: prefs.autoPlay,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: isLandscape,
                  onChanged: (val) {
                    prefs.saveAutoPlay(val);
                    setSheetState(() {});
                    context.read<SettingsCubit>().updatePreferences(
                      autoPlay: val,
                    );
                  },
                ),
              ];

              return SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    padding,
                    isLandscape ? 12 : 8,
                    padding,
                    padding + (isLandscape ? 0 : 16),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag Handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white24 : Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        Text(
                          'common_settings'.tr(),
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        SizedBox(height: isLandscape ? 12 : responsive.sp(20)),

                        if (isLandscape)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: reciterWidget),
                              const SizedBox(width: 16),
                              Expanded(child: Column(children: switchesList)),
                            ],
                          )
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              reciterWidget,
                              SizedBox(height: responsive.sp(12)),
                              ...switchesList,
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showReciterSelectionSheet(BuildContext context, bool isDark) {
    const reciters = RecitationLocalDataSource.availableReciters;
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // Fixed sizes for landscape to prevent scaling up
    final double padding = isLandscape ? 24.0 : responsive.sp(16);
    final double titleSize = isLandscape ? 20.0 : responsive.fontSize(20);
    final double avatarSize = isLandscape ? 48.0 : responsive.sp(50);
    final double fontSizeName = isLandscape ? 16.0 : responsive.fontSize(16);
    final double fontSizeStyle = isLandscape ? 12.0 : responsive.fontSize(12);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isLandscape ? 600 : double.infinity,
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(responsive.radius(24)),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E293B).withValues(alpha: 0.95)
                        : Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(responsive.radius(24)),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Handle
                      Container(
                        margin: EdgeInsets.only(
                          top: isLandscape ? 12 : responsive.sp(12),
                        ),
                        width: isLandscape ? 40 : responsive.sp(40),
                        height: isLandscape ? 4 : responsive.sp(4),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(
                            responsive.radius(2),
                          ),
                        ),
                      ),
                      SizedBox(height: isLandscape ? 16 : responsive.sp(16)),
                      // Title
                      Text(
                        'reading_select_reciter'.tr(),
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      SizedBox(height: isLandscape ? 8 : responsive.sp(8)),
                      Text(
                        'reading_reciters_count'.tr(
                          namedArgs: {'count': '${reciters.length}'},
                        ),
                        style: TextStyle(
                          fontSize: isLandscape ? 14 : responsive.fontSize(14),
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                      SizedBox(height: isLandscape ? 16 : responsive.sp(16)),
                      // Reciter list
                      Expanded(
                        child: BlocBuilder<ReadingCubit, ReadingState>(
                          // Only rebuild when selected reciter changes
                          buildWhen: (previous, current) =>
                              previous.currentReciterId !=
                              current.currentReciterId,
                          builder: (context, state) {
                            return ListView.builder(
                              padding: EdgeInsets.symmetric(
                                horizontal: padding,
                              ),
                              itemCount: reciters.length,
                              itemBuilder: (context, index) {
                                final reciter = reciters[index];
                                final isSelected =
                                    state.currentReciterId == reciter.id;

                                return GestureDetector(
                                  onTap: () {
                                    context.read<ReadingCubit>().setReciter(
                                      reciter.id,
                                    );
                                    // Stop current audio when changing reciter
                                    _player.stop();
                                    setState(() {});
                                    Navigator.pop(sheetContext);
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(
                                      bottom: isLandscape
                                          ? 8
                                          : responsive.sp(8),
                                    ),
                                    padding: EdgeInsets.all(
                                      isLandscape ? 12 : responsive.sp(12),
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(
                                              0xFF059669,
                                            ).withValues(alpha: 0.15)
                                          : (isDark
                                                ? Colors.white.withValues(
                                                    alpha: 0.05,
                                                  )
                                                : Colors.grey.shade100),
                                      borderRadius: BorderRadius.circular(
                                        responsive.radius(12),
                                      ),
                                      border: isSelected
                                          ? Border.all(
                                              color: const Color(0xFF059669),
                                              width: 1.5,
                                            )
                                          : null,
                                    ),
                                    child: Row(
                                      children: [
                                        // Avatar
                                        Container(
                                          width: avatarSize,
                                          height: avatarSize,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: _getAvatarColor(index),
                                            border: Border.all(
                                              color: isSelected
                                                  ? const Color(0xFF059669)
                                                  : Colors.grey.withValues(
                                                      alpha: 0.3,
                                                    ),
                                              width: 2,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              isArabic
                                                  ? reciter.nameAr.substring(
                                                      0,
                                                      1,
                                                    )
                                                  : reciter.nameEn.substring(
                                                      0,
                                                      1,
                                                    ),
                                              style: TextStyle(
                                                fontSize: isLandscape
                                                    ? 20
                                                    : responsive.fontSize(20),
                                                fontWeight: FontWeight.bold,
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: isLandscape
                                              ? 16
                                              : responsive.sp(16),
                                        ),
                                        // Name and style
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                isArabic
                                                    ? reciter.nameAr
                                                    : reciter.nameEn,
                                                style: TextStyle(
                                                  fontSize: fontSizeName,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                reciter.style,
                                                style: TextStyle(
                                                  fontSize: fontSizeStyle,
                                                  color: isDark
                                                      ? Colors.white54
                                                      : Colors.black54,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Checkmark
                                        if (isSelected)
                                          Container(
                                            padding: EdgeInsets.all(
                                              isLandscape
                                                  ? 4
                                                  : responsive.sp(4),
                                            ),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF059669),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: isLandscape
                                                  ? 16
                                                  : responsive.iconSize(16),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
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
            ),
          ),
        );
      },
    );
  }

  Color _getAvatarColor(int index) {
    final colors = [
      const Color(0xFF10B981).withValues(alpha: 0.2),
      const Color(0xFF3B82F6).withValues(alpha: 0.2),
      const Color(0xFFF59E0B).withValues(alpha: 0.2),
      const Color(0xFFEF4444).withValues(alpha: 0.2),
      const Color(0xFF8B5CF6).withValues(alpha: 0.2),
      const Color(0xFFEC4899).withValues(alpha: 0.2),
      const Color(0xFF14B8A6).withValues(alpha: 0.2),
      const Color(0xFFF97316).withValues(alpha: 0.2),
      const Color(0xFF06B6D4).withValues(alpha: 0.2),
      const Color(0xFF84CC16).withValues(alpha: 0.2),
    ];
    return colors[index % colors.length];
  }

  Widget _buildPreferenceSwitch({
    required IconData icon,
    required String title,
    required bool value,
    required bool isDark,
    required Responsive responsive,
    required ValueChanged<bool> onChanged,
    bool isLandscape = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 16 : responsive.sp(16),
        vertical: isLandscape ? 8 : responsive.sp(8),
      ),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(
          isLandscape ? 12 : responsive.radius(12),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF059669),
            size: isLandscape ? 24 : responsive.iconSize(24),
          ),
          SizedBox(width: isLandscape ? 16 : responsive.sp(16)),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
                fontSize: isLandscape ? 14 : responsive.fontSize(14),
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF059669),
          ),
        ],
      ),
    );
  }
}
