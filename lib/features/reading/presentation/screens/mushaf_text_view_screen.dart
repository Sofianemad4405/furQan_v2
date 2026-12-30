import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/widgets/resume_journey_scope.dart';
import '../widgets/verse_share.dart';
import '../widgets/text_reader_navigation.dart';
import '../widgets/bookmark_feedback.dart';
import '../widgets/mushaf_text_content.dart';
import '../text_pagination.dart';
import 'dart:async';
import 'dart:developer' as dev;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/user_progress/domain/user_progress_repo.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/services/resume_journey_service.dart';

import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_surah.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_state.dart';
import 'package:furqan/features/reading/presentation/widgets/mushaf_surah_header.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/services/reading_session_service.dart';
import 'package:furqan/core/services/reading_session_mixin.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/reading/presentation/reader_bookmarks.dart';
import 'package:furqan/features/reading/presentation/reader_audio.dart';
import 'package:furqan/features/reading/presentation/verse_playback.dart';

part 'text_page_layout.dart';

/// Mushaf Text View - Continuous text-based Quran reading mode
class MushafTextViewScreen extends StatefulWidget {
  final int? initialSurahNumber;
  final int? initialAyahNumber;
  final int? initialPageIndex;
  final double? initialScrollOffset;

  const MushafTextViewScreen({
    super.key,
    this.initialSurahNumber,
    this.initialAyahNumber,
    this.initialPageIndex,
    this.initialScrollOffset,
  });

  @override
  State<MushafTextViewScreen> createState() => _MushafTextViewScreenState();
}

class _MushafTextViewScreenState extends State<MushafTextViewScreen>
    with
        ReadingSessionMixin,
        SingleTickerProviderStateMixin,
        BookmarkFeedback,
        ReaderBookmarks,
        ReaderAudio {
  final ScrollController _scrollController = ScrollController();
  late final PageController _pageController;
  bool _surahCompleted = false;
  final Set<int> _visitedPages = {};
  int _lastPageViewIndex = 0;
  // Cache for pages data to access it during callbacks
  List<List<MushafTextAyah>>? _cachedPages;
  bool _cachedIsLandscape = false;
  late final UserProgressCubit _userProgressCubit;

  // Scale gesture tracking
  double _lastScale = 1.0;
  bool _isScaling = false;

  // Track if we've already jumped to the initial ayah
  bool _hasJumpedToInitialAyah = false;

  // Page sharing keys - one per potential page
  final Map<int, GlobalKey> _pageKeys = {};
  bool _isContinuousMode = false;
  bool _restoredContinuousScroll = false;
  Timer? _resumeSaveDebounce;

  late final ResumeJourneyService _resumeService;
  late final MushafTextCubit _textCubit;

  @override
  void initState() {
    super.initState();
    _resumeService = ResumeJourneyScope.read(context);
    _textCubit = context.read<MushafTextCubit>();
    _userProgressCubit = context.read<UserProgressCubit>();
    _isContinuousMode = context.read<Prefs>().mushafTextContinuousMode;
    _lastPageViewIndex = widget.initialPageIndex ?? 0;
    _pageController = PageController(initialPage: _lastPageViewIndex);

    _scrollController.addListener(() {
      if (!_isContinuousMode) return;
      _resumeSaveDebounce?.cancel();
      _resumeSaveDebounce = Timer(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        final state = _textCubit.state;
        if (state.currentSurah == null) return;
        _saveMushafProgressSnapshot(
          surah: state.currentSurah!,
          fontSize: state.fontSize,
          pageIndex: _lastPageViewIndex,
          scrollOffset: _scrollController.offset,
        );
      });
    });

    // Load bookmarked ayahs
    loadBookmarks();

    // Don't add page 0 here - pages are tracked when user navigates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final surahNumber = widget.initialSurahNumber ?? 1;
      startReadingSession(surahNumber: surahNumber, mode: ReadingMode.page);
      reportPageChange(0);
      context.read<MushafTextCubit>().loadSurah(
        surahNumber: surahNumber,
        initialAyahNumber: widget.initialAyahNumber,
      );
    });
  }

  @override
  void dispose() {
    // Save Mushaf Text Mode Progress
    try {
      final state = _textCubit.state;
      final currentSurahNumber = state.currentSurah?.surahNumber;
      int currentAyahNumber = 1;
      if (_cachedPages != null && _cachedPages!.length > _lastPageViewIndex) {
        final pageAyahs = _cachedPages![_lastPageViewIndex];
        if (pageAyahs.isNotEmpty) {
          currentAyahNumber = pageAyahs.first.ayahNumber;
        }
      }
      if (currentSurahNumber != null) {
        _resumeService.saveMushafProgress(
          currentSurahNumber,
          currentAyahNumber,
          pageIndex: _lastPageViewIndex,
          scrollOffset: _isContinuousMode
              ? _scrollController.hasClients
                    ? _scrollController.offset
                    : 0
              : 0,
        );
      }
    } catch (_) {}

    // Report verses on the last page viewed before leaving
    if (_cachedPages != null) {
      _processReadAyahs(_cachedPages!, _lastPageViewIndex, _cachedIsLandscape);
    }
    _resumeSaveDebounce?.cancel();
    endReadingSession();
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _toggleBookmark(MushafTextAyah ayah) async {
    final added = await toggleBookmark(ayah.surahNumber, ayah.ayahNumber);
    if (mounted && added) showBookmarkAnimation();
  }

  Future<void> _toggleViewMode() async {
    final nextMode = !_isContinuousMode;

    // Save a snapshot before switching modes so resume remains accurate.
    final state = _textCubit.state;
    if (state.currentSurah != null) {
      _saveMushafProgressSnapshot(
        surah: state.currentSurah!,
        fontSize: state.fontSize,
        pageIndex: _lastPageViewIndex,
        scrollOffset: _scrollController.hasClients
            ? _scrollController.offset
            : 0,
      );
    }

    await context.read<Prefs>().saveMushafTextContinuousMode(nextMode);
    if (mounted) {
      setState(() {
        _isContinuousMode = nextMode;
        _restoredContinuousScroll = false;
      });
    }
  }

  void _saveMushafProgressSnapshot({
    required MushafTextSurah surah,
    required double fontSize,
    required int pageIndex,
    required double scrollOffset,
  }) {
    final ayahNumber = _isContinuousMode
        ? _estimateCurrentAyahFromScroll(surah, fontSize)
        : _estimateCurrentAyahFromPageIndex(surah);

    _resumeService.saveMushafProgress(
      surah.surahNumber,
      ayahNumber,
      pageIndex: pageIndex,
      scrollOffset: scrollOffset,
    );
  }

  int _estimateCurrentAyahFromPageIndex(MushafTextSurah surah) {
    if (_cachedPages == null || _cachedPages!.isEmpty) return 1;

    final safeIndex = _lastPageViewIndex.clamp(0, _cachedPages!.length - 1);
    final pageAyahs = _cachedPages![safeIndex];
    if (pageAyahs.isEmpty) return 1;
    return pageAyahs.first.ayahNumber;
  }

  int _estimateCurrentAyahFromScroll(MushafTextSurah surah, double fontSize) {
    if (!_scrollController.hasClients || surah.ayahs.isEmpty) {
      return widget.initialAyahNumber ?? 1;
    }

    final offset = _scrollController.offset;
    final estimatedHeightPerAyah = (fontSize * 2.8).clamp(48.0, 120.0);
    final estimatedIndex = (offset / estimatedHeightPerAyah).floor().clamp(
      0,
      surah.ayahs.length - 1,
    );
    return surah.ayahs[estimatedIndex].ayahNumber;
  }

  void _restoreContinuousScrollIfNeeded() {
    if (!_isContinuousMode || _restoredContinuousScroll) return;
    final offset = widget.initialScrollOffset;
    if (offset == null || offset <= 0) {
      _restoredContinuousScroll = true;
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      _scrollController.jumpTo(offset.clamp(0, max));
      _restoredContinuousScroll = true;
    });
  }

  @override
  void updateAudioHighlight(VerseSelection? verse) {
    final cubit = context.read<MushafTextCubit>();
    if (verse == null) {
      cubit.clearHighlight();
    } else {
      cubit.setHighlight(verse.ayah);
    }
  }

  Future<void> _shareCurrentPage(BuildContext context) async {
    try {
      final isArabic = context.locale.languageCode == 'ar';
      final state = _textCubit.state;
      final currentPageNumber = state.currentPage + 1;
      final pageKey = _pageKeys[currentPageNumber];

      if (pageKey == null || pageKey.currentContext == null) {
        SnackBarHelper.showSnackBarOnce(context, 'reading_capture_failed'.tr());
        return;
      }

      final file = await VerseShareUtils.capture(
        pageKey,
        'furqan_page_$currentPageNumber',
      );
      final title = isArabic
          ? state.currentSurah?.nameArabic
          : state.currentSurah?.nameEnglish;
      await VerseShareUtils.sharePage(file, currentPageNumber, title ?? '');
    } catch (e) {
      dev.log('🔴 Share page error: $e');
      if (context.mounted) {
        SnackBarHelper.showSnackBarOnce(context, 'reading_share_failed'.tr());
      }
    }
  }

  /// Marks ayahs on the specified page index as read
  void _processReadAyahs(
    List<List<MushafTextAyah>> pages,
    int pageIndex,
    bool isLandscape,
  ) {
    if (pageIndex < 0) return;

    final List<MushafTextAyah> ayahsToMark = [];

    if (isLandscape) {
      // Landscape: Map PageView index to two potential pages
      final rightPageIndex = pageIndex * 2;
      final leftPageIndex = pageIndex * 2 + 1;

      if (rightPageIndex < pages.length) {
        ayahsToMark.addAll(pages[rightPageIndex]);
      }
      if (leftPageIndex < pages.length) {
        ayahsToMark.addAll(pages[leftPageIndex]);
      }
    } else {
      // Portrait: 1-to-1 mapping
      if (pageIndex < pages.length) {
        ayahsToMark.addAll(pages[pageIndex]);
      }
    }

    if (ayahsToMark.isEmpty) return;

    // Use the captured cubit reference to avoid context issues in dispose/deactivated state
    final userProgress = _userProgressCubit;
    final List<ReadAyahPayload> payloads = [];

    for (final ayah in ayahsToMark) {
      // Calculate letters count (approximate by removing whitespace)
      final lettersCount = ayah.arabicText
          .replaceAll(RegExp(r'\s+'), '')
          .length;

      payloads.add(
        ReadAyahPayload(
          surahId: ayah.surahNumber,
          ayahId: ayah.ayahNumber,
          lettersCount: lettersCount,
        ),
      );
    }

    if (payloads.isNotEmpty) {
      userProgress.readAyahs(payloads);
    }

    dev.log(
      '✅ Marked ${ayahsToMark.length} ayahs as read from page view index $pageIndex',
    );
  }

  /// Navigate to previous page or previous surah
  void _navigateToPreviousPage(
    MushafTextState state,
    bool isLandscape,
    int totalPages,
  ) {
    final currentViewPage = isLandscape
        ? (state.currentPage / 2).floor()
        : state.currentPage;

    if (currentViewPage > 0) {
      // Navigate to previous page in current surah
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // We're at the first page, navigate to previous surah
      final currentSurahNumber = state.currentSurah?.surahNumber ?? 1;
      if (currentSurahNumber > 1) {
        final previousSurahNumber = currentSurahNumber - 1;
        // Reset state and page controller
        _hasJumpedToInitialAyah = false;
        _surahCompleted = false;

        // Load previous surah - it will open on first page
        context.read<MushafTextCubit>().loadSurah(
          surahNumber: previousSurahNumber,
        );

        // Reset page controller to first page after frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _pageController.hasClients) {
            _pageController.jumpToPage(0);
          }
        });
      }
    }
  }

  /// Navigate to next page or next surah
  void _navigateToNextPage(
    MushafTextState state,
    bool isLandscape,
    int totalPages,
  ) {
    final itemCount = isLandscape ? (totalPages / 2).ceil() : totalPages;
    final currentViewPage = isLandscape
        ? (state.currentPage / 2).floor()
        : state.currentPage;

    if (currentViewPage < itemCount - 1) {
      // Navigate to next page in current surah
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // We're at the last page, navigate to next surah
      final currentSurahNumber = state.currentSurah?.surahNumber ?? 1;
      if (currentSurahNumber < 114) {
        final nextSurahNumber = currentSurahNumber + 1;
        // Reset state and page controller
        _hasJumpedToInitialAyah = false;
        _surahCompleted = false;

        // Load next surah - it will open on first page
        context.read<MushafTextCubit>().loadSurah(surahNumber: nextSurahNumber);

        // Reset page controller to first page after frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _pageController.hasClients) {
            _pageController.jumpToPage(0);
          }
        });
      }
    }
  }

  void _handleManualCompletion(int surahNumber) {
    if (_surahCompleted) return;

    _surahCompleted = true;
    context.read<UserProgressCubit>().finishSurah(surahId: surahNumber);
    context.read<HomeCubit>().loadHome();

    // Show completion feedback
    SnackBarHelper.showSnackBarOnce(
      context,
      'reading_surah_completed'.tr(),
      content: Text(
        'reading_surah_completed'.tr(),
        style: const TextStyle(color: Colors.white),
      ),
      backgroundColor: FurqanColors.emerald,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FurqanRadius.md)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0A0F1A)
          : const Color(0xFFF5F3EE),
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: BlocBuilder<MushafTextCubit, MushafTextState>(
        builder: (context, state) {
          if (state.status == MushafTextStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: FurqanColors.emerald),
            );
          }

          if (state.status == MushafTextStatus.error) {
            return Center(
              child: Text(state.errorMessage?.tr() ?? 'common_error'.tr()),
            );
          }

          if (state.status == MushafTextStatus.loaded &&
              state.currentSurah != null) {
            return SafeArea(
              // Remove bottom safe area to let pages flow nicely
              bottom: false,
              child: Column(
                children: [
                  TextReaderToolbar(
                    state: state,
                    isDark: isDark,
                    isLandscape: isLandscape,
                    continuous: _isContinuousMode,
                    onShare: () => _shareCurrentPage(context),
                    onToggle: _toggleViewMode,
                  ),
                  Expanded(
                    child: BlocListener<MushafTextCubit, MushafTextState>(
                      listenWhen: (prev, curr) =>
                          prev.status != curr.status &&
                          curr.status == MushafTextStatus.loaded,
                      listener: (context, state) {
                        dev.log(
                          '🕌 MushafTextViewScreen Listener: Status ${state.status}, InitialAyah ${state.initialAyahNumber}, HasJumped: $_hasJumpedToInitialAyah',
                        );
                        final mq = MediaQuery.of(context);
                        _jumpToInitialAyahIfNeeded(
                          state,
                          isLandscape,
                          state.fontSize,
                          mq.size.height,
                          mq.size.width,
                        );
                      },
                      child: _isContinuousMode
                          ? _buildContinuousListContent(context, state, isDark)
                          : _buildPagesContent(
                              context,
                              state,
                              isDark,
                              isLandscape,
                            ),
                    ),
                  ),
                  versePlayerBar(
                    isDark ? const Color(0xFF162032) : const Color(0xFFF8F3E8),
                    isDark ? Colors.white : FurqanColors.night,
                  ),
                ],
              ),
            );
          }
          return const SizedBox.expand();
        },
      ),
    );
  }

  /// Jump to the page containing the initial ayah (if any)
  void _jumpToInitialAyahIfNeeded(
    MushafTextState state,
    bool isLandscape,
    double fontSize,
    double screenHeight,
    double screenWidth,
  ) {
    // Skip if we've already jumped or no initial ayah specified
    if (_hasJumpedToInitialAyah || state.initialAyahNumber == null) {
      return;
    }

    final surah = state.currentSurah;
    if (surah == null) return;

    final allPages = paginateText(
      surah.ayahs,
      isLandscape,
      fontSize,
      screenHeight,
      screenWidth,
    );

    // Find which page contains the initialAyahNumber
    int targetPageIndex = -1;
    for (int i = 0; i < allPages.length; i++) {
      if (allPages[i].any((a) => a.ayahNumber == state.initialAyahNumber)) {
        targetPageIndex = i;
        break;
      }
    }

    dev.log(
      '🕌 MushafTextViewScreen: Found targetPageIndex $targetPageIndex for ayah ${state.initialAyahNumber}',
    );

    if (targetPageIndex != -1) {
      final viewPageIndex = isLandscape
          ? (targetPageIndex / 2).floor()
          : targetPageIndex;

      dev.log(
        '🕌 MushafTextViewScreen: Jumping to PageView index $viewPageIndex',
      );
      // Mark as jumped immediately to prevent duplicate attempts
      _hasJumpedToInitialAyah = true;
      _lastPageViewIndex = viewPageIndex;

      // Try jumping with retries, and scroll to ayah after successful jump
      _attemptJumpToPage(
        viewPageIndex,
        targetPageIndex,
        0,
        scrollToAyah: state.initialAyahNumber,
      );
    }
  }

  /// Attempts to jump to the page with retries and optionally scrolls to a specific ayah
  void _attemptJumpToPage(
    int viewPageIndex,
    int actualPageIndex,
    int attempt, {
    int? scrollToAyah,
  }) {
    if (attempt > 10) {
      dev.log('🕌 MushafTextViewScreen: Gave up jumping after 10 attempts');
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (_pageController.hasClients) {
        _pageController.jumpToPage(viewPageIndex);
        context.read<MushafTextCubit>().setCurrentPage(actualPageIndex);
        dev.log(
          '🕌 MushafTextViewScreen: Successfully jumped to page $viewPageIndex',
        );

        // If we need to scroll to a specific ayah, trigger it after a short delay
        if (scrollToAyah != null) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              _scrollToAyahInPage(scrollToAyah);
            }
          });
        }
      } else {
        dev.log(
          '🕌 MushafTextViewScreen: PageController has no clients yet, retry ${attempt + 1}',
        );
        Future.delayed(const Duration(milliseconds: 50), () {
          if (mounted) {
            _attemptJumpToPage(
              viewPageIndex,
              actualPageIndex,
              attempt + 1,
              scrollToAyah: scrollToAyah,
            );
          }
        });
      }
    });
  }

  /// Scrolls to make a specific ayah visible within the current page
  void _scrollToAyahInPage(int ayahNumber) {
    // Trigger the cubit to set the highlighted ayah
    // This will cause the MushafPageContent to rebuild and scroll
    context.read<MushafTextCubit>().setHighlight(ayahNumber);

    dev.log('🕌 MushafTextViewScreen: Triggered scroll to ayah $ayahNumber');
  }

}
