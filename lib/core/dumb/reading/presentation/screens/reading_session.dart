import 'dart:async';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/core/dumb/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah_meta.dart';
import 'package:furqan/core/dumb/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/ayah_card.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/sheets/surah_selection_sheet.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/arabic_letter_counter.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';

class ReadingSessionScreen extends StatefulWidget {
  const ReadingSessionScreen({
    super.key,
    required this.surahIndex,
    this.initialAyahIndex,
  });
  final int surahIndex;
  final int? initialAyahIndex;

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
  int _sessionHassanat = 0;
  int _sessionAyahs = 0;
  bool _surahCompleted = false;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _currentSurahIndex = widget.surahIndex;
    _pageController = PageController();
    _startTimer();
    _loadSurahs();
    _setupAutoPlayListener();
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
      _sessionHassanat = 0;
      _sessionAyahs = 0;
      _surahCompleted = false;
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
      final hassanat = lettersCount;

      _sessionHassanat += hassanat;
      _sessionAyahs += 1;

      // Report ayah read - RPC will update BOTH tables with hassanat
      userProgressCubit.readAyah(
        surahId: _currentSurahIndex,
        ayahId: verseIndex + 1, // ayah numbers are 1-indexed
        lettersCount: lettersCount,
      );

      // Check if user completed the entire surah
      final isLastVerse = verseIndex == surah.verses.length - 1;

      // The user wants to mark surah as completed when reaching the last ayah.
      // We'll also allow for a small margin (e.g. if they previously read almost everything)
      // but for simplicity, hitting the last verse marks it done.
      if (isLastVerse && !_surahCompleted) {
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
    _timer?.cancel();
    _playerStateSubscription?.cancel();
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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

                // Sync PageController with cubit state
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_pageController.hasClients) {
                    // If we have an initialAyahIndex and haven't scrolled yet, use it
                    if (widget.initialAyahIndex != null &&
                        _pageController.page == 0 &&
                        currentVerseIndex == 0) {
                      // The verses array has verse_0 (Bismillah) at index 0,
                      // so the array index directly matches the verse number.
                      // numberInSurah from the API is 1-indexed (verse 1, 2, 3...),
                      // and our array is [verse_0, verse_1, verse_2, ...],
                      // meaning verse N is at array index N.
                      final targetIndex = widget.initialAyahIndex!.clamp(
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _circleBtn(
                              Icons.arrow_back_ios_new_rounded,
                              isDark,
                              () {
                                if (_surahWasChanged) {
                                  // Pop both ReadingSession and ModeSelection to avoid stale UI
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                            Column(
                              children: [
                                Text(
                                  'reading_reading_mode'.tr(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.black54,
                                  ),
                                ),
                                Text(
                                  surah.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: isDark ? Colors.white : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            _circleBtn(
                              Icons.more_horiz_rounded,
                              isDark,
                              () => _showPreferencesSheet(context, isDark),
                            ),
                          ],
                        ),
                      ),

                      // Stats Row
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            _statChip(
                              Icons.timer_outlined,
                              _localizeNumber(_formattedTime, context),
                              'reading_stat_time'.tr(),
                              isDark,
                            ),
                            const SizedBox(width: 10),
                            _statChip(
                              Icons.menu_book_rounded,
                              _localizeNumber("$_sessionAyahs", context),
                              'reading_stat_ayahs'.tr(),
                              isDark,
                            ),
                            const SizedBox(width: 10),
                            _statChip(
                              Icons.star_border_rounded,
                              _localizeNumber("$_sessionHassanat", context),
                              'reading_stat_hasanat'.tr(),
                              isDark,
                            ),
                          ],
                        ),
                      ),

                      const Gap(20),

                      // Swipeable PageView for verses
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: surah.verses.length,
                          onPageChanged: (index) async {
                            // Report previous verse as completed
                            final prevIndex = context
                                .read<ReadingCubit>()
                                .state
                                .currentVerseIndex;
                            if (index != prevIndex) {
                              _reportActivity(prevIndex);
                            }

                            // Stop audio when swiping
                            await _player.stop();
                            if (mounted) {
                              context.read<ReadingCubit>().goToVerse(index);
                            }
                          },
                          itemBuilder: (context, index) {
                            return SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 0,
                                ),
                                child: AyahCard(
                                  verseNumber: index + 1,
                                  
                                  player: _player,
                                
                                  openSheet: _openSurahSelectionSheet,
                                
                                
                                                                    toggleAyahToLikes: () {
                                    context.read<ReadingCubit>().toggleLike();
                                  },
                                  surahIndex: _currentSurahIndex,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Bottom Nav
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 24,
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
                            ),
                            Text(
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
                                color: isDark ? Colors.white54 : Colors.black54,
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
                            ),
                          ],
                        ),
                      ),
                      const Gap(20),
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

  Widget _statChip(IconData icon, String val, String label, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.grey.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF059669)),
            const SizedBox(height: 4),
            Text(
              val,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  void _showPreferencesSheet(BuildContext context, bool isDark) {
    final prefs = sl<Prefs>();
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'common_settings'.tr(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Reciter Selection Button
                  BlocBuilder<ReadingCubit, ReadingState>(
                    builder: (context, state) {
                      final currentReciter = state.currentReciter;
                      final isArabic = context.locale.languageCode == 'ar';
                      return GestureDetector(
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _showReciterSelectionSheet(context, isDark);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF059669).withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.headphones_rounded,
                                  color: Color(0xFF059669),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'reading_select_reciter'.tr(),
                                      style: TextStyle(
                                        color: isDark ? Colors.white : Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isArabic 
                                        ? (currentReciter?.nameAr ?? 'Unknown')
                                        : (currentReciter?.nameEn ?? 'Unknown'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? Colors.white54 : Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: isDark ? Colors.white54 : Colors.black54,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildPreferenceSwitch(
                    icon: Icons.translate_rounded,
                    title: 'settings_show_translation'.tr(),
                    value: prefs.showTranslation,
                    isDark: isDark,
                    onChanged: (val) {
                      setSheetState(() {
                        prefs.saveShowTranslation(val);
                      });
                      setState(() {}); // Rebuild screen to update AyahCards
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildPreferenceSwitch(
                    icon: Icons.skip_next_rounded,
                    title: 'settings_auto_play'.tr(),
                    value: prefs.autoPlay,
                    isDark: isDark,
                    onChanged: (val) {
                      setSheetState(() {
                        prefs.saveAutoPlay(val);
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showReciterSelectionSheet(BuildContext context, bool isDark) {
    final reciters = RecitationLocalDataSource.availableReciters;
    final isArabic = context.locale.languageCode == 'ar';
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: BoxDecoration(
                color: isDark 
                  ? const Color(0xFF1E293B).withValues(alpha: 0.95) 
                  : Colors.white.withValues(alpha: 0.95),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Title
                  Text(
                    'reading_select_reciter'.tr(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'reading_reciters_count'.tr(namedArgs: {'count': '${reciters.length}'}),
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Reciter list
                  Expanded(
                    child: BlocBuilder<ReadingCubit, ReadingState>(
                      builder: (context, state) {
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: reciters.length,
                          itemBuilder: (context, index) {
                            final reciter = reciters[index];
                            final isSelected = state.currentReciterId == reciter.id;
                            
                            return GestureDetector(
                              onTap: () {
                                context.read<ReadingCubit>().setReciter(reciter.id);
                                // Stop current audio when changing reciter
                                _player.stop();
                                Navigator.pop(sheetContext);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                    ? const Color(0xFF059669).withValues(alpha: 0.15)
                                    : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
                                  borderRadius: BorderRadius.circular(12),
                                  border: isSelected
                                    ? Border.all(color: const Color(0xFF059669), width: 1.5)
                                    : null,
                                ),
                                child: Row(
                                  children: [
                                    // Avatar
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _getAvatarColor(index),
                                        border: Border.all(
                                          color: isSelected 
                                            ? const Color(0xFF059669) 
                                            : Colors.grey.withValues(alpha: 0.3),
                                          width: 2,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          isArabic 
                                            ? reciter.nameAr.substring(0, 1)
                                            : reciter.nameEn.substring(0, 1),
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    // Name and style
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isArabic ? reciter.nameAr : reciter.nameEn,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: isDark ? Colors.white : Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            reciter.style,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDark ? Colors.white54 : Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Checkmark
                                    if (isSelected)
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF059669),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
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
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF059669)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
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
