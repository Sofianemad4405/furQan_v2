import '../widgets/mushaf_text_content.dart';
import '../text_pagination.dart';
import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/services/resume_journey_service.dart';

import 'package:furqan/core/di/get_it_service.dart';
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
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/reading/presentation/reader_bookmarks.dart';
import 'package:furqan/features/reading/presentation/reader_audio.dart';
import 'package:furqan/features/reading/presentation/verse_playback.dart';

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

  // Bookmark animation overlay
  OverlayEntry? _bookmarkOverlay;
  late AnimationController _bookmarkAnimationController;
  late Animation<double> _bookmarkScaleAnimation;
  late Animation<double> _bookmarkOpacityAnimation;

  // Page sharing keys - one per potential page
  final Map<int, GlobalKey> _pageKeys = {};
  bool _isContinuousMode = false;
  bool _restoredContinuousScroll = false;
  Timer? _resumeSaveDebounce;

  @override
  void initState() {
    super.initState();
    _userProgressCubit = context.read<UserProgressCubit>();
    _isContinuousMode = sl<Prefs>().mushafTextContinuousMode;
    _lastPageViewIndex = widget.initialPageIndex ?? 0;
    _pageController = PageController(initialPage: _lastPageViewIndex);

    _scrollController.addListener(() {
      if (!_isContinuousMode) return;
      _resumeSaveDebounce?.cancel();
      _resumeSaveDebounce = Timer(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        final state = context.read<MushafTextCubit>().state;
        if (state.currentSurah == null) return;
        _saveMushafProgressSnapshot(
          surah: state.currentSurah!,
          fontSize: state.fontSize,
          pageIndex: _lastPageViewIndex,
          scrollOffset: _scrollController.offset,
        );
      });
    });

    // Initialize bookmark animation
    _bookmarkAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _bookmarkScaleAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 40),
          TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 30),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
        ]).animate(
          CurvedAnimation(
            parent: _bookmarkAnimationController,
            curve: Curves.easeInOut,
          ),
        );
    _bookmarkOpacityAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 30),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
        ]).animate(
          CurvedAnimation(
            parent: _bookmarkAnimationController,
            curve: Curves.easeInOut,
          ),
        );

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
      final state = context.read<MushafTextCubit>().state;
      final currentSurahNumber = state.currentSurah?.surahNumber;
      int currentAyahNumber = 1;
      if (_cachedPages != null && _cachedPages!.length > _lastPageViewIndex) {
        final pageAyahs = _cachedPages![_lastPageViewIndex];
        if (pageAyahs.isNotEmpty) {
          currentAyahNumber = pageAyahs.first.ayahNumber;
        }
      }
      if (currentSurahNumber != null) {
        sl<ResumeJourneyService>().saveMushafProgress(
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
    _bookmarkAnimationController.dispose();
    _resumeSaveDebounce?.cancel();
    _bookmarkOverlay?.remove();
    endReadingSession();
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _toggleBookmark(MushafTextAyah ayah) async {
    final added = await toggleBookmark(ayah.surahNumber, ayah.ayahNumber);
    if (mounted && added) _showBookmarkAnimation();
  }

  Future<void> _toggleViewMode() async {
    final nextMode = !_isContinuousMode;

    // Save a snapshot before switching modes so resume remains accurate.
    final state = context.read<MushafTextCubit>().state;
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

    await sl<Prefs>().saveMushafTextContinuousMode(nextMode);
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

    sl<ResumeJourneyService>().saveMushafProgress(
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

  void _showBookmarkAnimation() {
    _bookmarkOverlay?.remove();

    _bookmarkOverlay = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: Center(
            child: AnimatedBuilder(
              animation: _bookmarkAnimationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _bookmarkScaleAnimation.value,
                  child: Opacity(
                    opacity: _bookmarkOpacityAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.bookmark_rounded,
                        color: Colors.white,
                        size: 64,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_bookmarkOverlay!);
    _bookmarkAnimationController.forward(from: 0).then((_) {
      _bookmarkOverlay?.remove();
      _bookmarkOverlay = null;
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

  Future<void> _shareCurrentPage(BuildContext context, bool isDark) async {
    try {
      final isArabic = context.locale.languageCode == 'ar';
      final state = context.read<MushafTextCubit>().state;
      final currentPageNumber = state.currentPage + 1;
      final pageKey = _pageKeys[currentPageNumber];

      if (pageKey == null || pageKey.currentContext == null) {
        SnackBarHelper.showSnackBarOnce(context, 'reading_capture_failed'.tr());
        return;
      }

      final boundary =
          pageKey.currentContext!.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'furqan_page_${state.currentSurah?.nameEnglish ?? 'page'}_$currentPageNumber.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'page_share_title'.tr(
            namedArgs: {
              'surah':
                  (isArabic
                      ? state.currentSurah?.nameArabic
                      : state.currentSurah?.nameEnglish) ??
                  'quran_reading'.tr(),
              'page': isArabic
                  ? toArabicDigits('$currentPageNumber')
                  : '$currentPageNumber',
            },
          ),
          subject: 'reading_page_subject'.tr(),
        ),
      );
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
      backgroundColor: const Color(0xFF059669),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final responsive = Responsive(context);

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
              child: CircularProgressIndicator(color: Color(0xFF059669)),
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
                  _buildAppBar(context, isDark, state, responsive, isLandscape),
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
                    isDark ? Colors.white : const Color(0xFF0F172A),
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

  // --- APP BAR ---
  Widget _buildAppBar(
    BuildContext context,
    bool isDark,
    MushafTextState state,
    Responsive responsive,
    bool isLandscape,
  ) {
    final surah = state.currentSurah;
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          AppBackButton(
            onPressed: () => Navigator.pop(context),
            color: isDark ? Colors.white : Colors.black,
          ),
          Expanded(
            child: Center(
              child: surah == null
                  ? const SizedBox.shrink()
                  : Text(
                      isArabic ? surah.nameArabic : surah.nameEnglish,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
            ),
          ),
          if (!isLandscape)
            IconButton(
              icon: Icon(
                _isContinuousMode
                    ? Icons.view_agenda_rounded
                    : Icons.chrome_reader_mode_rounded,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              onPressed: _toggleViewMode,
              onLongPress: () => _shareCurrentPage(context, isDark),
              tooltip: _isContinuousMode
                  ? 'mushaf_switch_to_pages'.tr()
                  : 'mushaf_switch_to_scroll'.tr(),
            ),
          IconButton(
            icon: Icon(
              Icons.remove_circle_outline_rounded,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            tooltip: 'reading_decrease_font'.tr(),
            onPressed: () => context.read<MushafTextCubit>().decreaseFontSize(),
          ),
          IconButton(
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            tooltip: 'reading_increase_font'.tr(),
            onPressed: () => context.read<MushafTextCubit>().increaseFontSize(),
          ),
        ],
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

  Widget _buildContinuousListContent(
    BuildContext context,
    MushafTextState state,
    bool isDark,
  ) {
    final surah = state.currentSurah!;
    _restoreContinuousScrollIfNeeded();

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F1420) : const Color(0xFFFAF8F3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE8E4DB),
            width: 0.5,
          ),
        ),
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (surah.surahNumber != 9 && surah.surahNumber != 1)
                MushafBasmala(isDark: isDark, fontSize: state.fontSize),
              if (surah.surahNumber != 9 && surah.surahNumber != 1)
                const SizedBox(height: 12),
              MushafAyahSelectableText(
                surah: surah,
                ayahs: surah.ayahs,
                isDark: isDark,
                fontSize: state.fontSize,
                selectedAyah: state.selectedAyah,
                onAyahSelected: (ayah) {
                  context.read<MushafTextCubit>().selectAyah(ayah);
                },
                isAyahBookmarked: isBookmarked,
                onToggleBookmark: _toggleBookmark,
                onListenAyah: (ayah) =>
                    listenToVerse(ayah.surahNumber, ayah.ayahNumber),
                scrollController: _scrollController,
              ),
              const SizedBox(height: 32),
              MushafSinglePageCompletionButton(
                isDark: isDark,
                onComplete: () => _handleManualCompletion(surah.surahNumber),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // --- PAGED MODE ---
  Widget _buildPagesContent(
    BuildContext context,
    MushafTextState state,
    bool isDark,
    bool isLandscape,
  ) {
    final surah = state.currentSurah!;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    // Split content into logical chunks based on screen dimensions and font size
    final List<List<MushafTextAyah>> allPages = paginateText(
      surah.ayahs,
      isLandscape,
      state.fontSize,
      screenHeight,
      screenWidth,
    );

    // Cache for dispose() access
    _cachedPages = allPages;
    _cachedIsLandscape = isLandscape;

    // Try to jump to initial ayah if not already done
    if (!_hasJumpedToInitialAyah && state.initialAyahNumber != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _jumpToInitialAyahIfNeeded(
          state,
          isLandscape,
          state.fontSize,
          screenHeight,
          screenWidth,
        );
      });
    }

    final int itemCount = isLandscape
        ? (allPages.length / 2).ceil()
        : allPages.length;

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onScaleStart: (details) {
              _isScaling = true;
              _lastScale = 1.0;
            },
            onScaleUpdate: (details) {
              if (!_isScaling) return;
              _lastScale = details.scale;
            },
            onScaleEnd: (details) {
              if (!_isScaling) return;
              _isScaling = false;

              // Apply font size change based on accumulated scale
              if (_lastScale > 1.15) {
                // Significant zoom in - increase font
                final steps = ((_lastScale - 1.0) * 5).round().clamp(1, 3);
                for (int i = 0; i < steps; i++) {
                  context.read<MushafTextCubit>().increaseFontSize();
                }
              } else if (_lastScale < 0.85) {
                // Significant zoom out - decrease font
                final steps = ((1.0 - _lastScale) * 5).round().clamp(1, 3);
                for (int i = 0; i < steps; i++) {
                  context.read<MushafTextCubit>().decreaseFontSize();
                }
              }

              _lastScale = 1.0;
            },
            child: Directionality(
              textDirection: ui.TextDirection.rtl,
              child: PageView.builder(
                controller: _pageController,
                itemCount: itemCount,
                // physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  // Mark the PREVIOUS page as visited (the page user just finished reading)
                  final prevActualPageIndex = isLandscape
                      ? _lastPageViewIndex * 2
                      : _lastPageViewIndex;
                  _visitedPages.add(prevActualPageIndex);
                  if (isLandscape) {
                    final prevSecondPage = prevActualPageIndex + 1;
                    if (prevSecondPage < allPages.length) {
                      _visitedPages.add(prevSecondPage);
                    }
                  }

                  // Mark verses from the PREVIOUS page as read
                  _processReadAyahs(allPages, _lastPageViewIndex, isLandscape);
                  _lastPageViewIndex = index;

                  final actualPageIndex = isLandscape ? index * 2 : index;

                  context.read<MushafTextCubit>().setCurrentPage(
                    actualPageIndex,
                  );
                  reportPageChange(actualPageIndex);

                  _saveMushafProgressSnapshot(
                    surah: surah,
                    fontSize: state.fontSize,
                    pageIndex: index,
                    scrollOffset: 0,
                  );

                  // The user now manually marks the surah as completed using the button on the last page.
                  // Removing automatic completion here.
                  if (index != _lastPageViewIndex) {
                    _lastPageViewIndex = index;
                  }
                },
                itemBuilder: (context, index) {
                  if (isLandscape) {
                    // LANDSCAPE: Render Two Pages
                    final rightPageIndex = index * 2;
                    final leftPageIndex = index * 2 + 1;

                    final rightData = allPages[rightPageIndex];
                    final leftData = leftPageIndex < allPages.length
                        ? allPages[leftPageIndex]
                        : <MushafTextAyah>[];

                    return Row(
                      children: [
                        // Right Page (First in RTL)
                        Expanded(
                          child: _buildSinglePageContainer(
                            surah,
                            rightData,
                            isDark,
                            state,
                            pageNumber: rightPageIndex + 1,
                            isFirstPage: rightPageIndex == 0,
                            isLastPage: rightPageIndex == allPages.length - 1,
                          ),
                        ),
                        // Book Spine
                        Container(
                          width: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isDark
                                  ? [
                                      Colors.transparent,
                                      Colors.white12,
                                      Colors.transparent,
                                    ]
                                  : [
                                      Colors.transparent,
                                      Colors.black12,
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                        // Left Page (Second in RTL)
                        Expanded(
                          child: leftData.isEmpty
                              ? const SizedBox.shrink()
                              : _buildSinglePageContainer(
                                  surah,
                                  leftData,
                                  isDark,
                                  state,
                                  pageNumber: leftPageIndex + 1,
                                  isFirstPage: false,
                                  isLastPage:
                                      leftPageIndex == allPages.length - 1,
                                ),
                        ),
                      ],
                    );
                  } else {
                    // PORTRAIT: Render One Page
                    return _buildSinglePageContainer(
                      surah,
                      allPages[index],
                      isDark,
                      state,
                      pageNumber: index + 1,
                      isFirstPage: index == 0,
                      isLastPage: index == allPages.length - 1,
                    );
                  }
                },
              ),
            ),
          ),
        ),
        // Compact navigation bar with page indicator in center
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Previous button
              IconButton(
                tooltip: MaterialLocalizations.of(context).previousPageTooltip,
                onPressed: () => _navigateToPreviousPage(
                  state,
                  isLandscape,
                  allPages.length,
                ),
                icon: Icon(
                  Icons.arrow_back_ios_rounded,
                  size: 20,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                iconSize: 20,
              ),
              // Page indicator in center
              Expanded(
                child: Center(
                  child: MushafPageIndicator(
                    currentPage: state.currentPage,
                    totalPages: allPages.length,
                    isDark: isDark,
                    isLandscape: isLandscape,
                  ),
                ),
              ),
              // Next button
              IconButton(
                tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                onPressed: () =>
                    _navigateToNextPage(state, isLandscape, allPages.length),
                icon: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 20,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                iconSize: 20,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSinglePageContainer(
    MushafTextSurah surah,
    List<MushafTextAyah> ayahs,
    bool isDark,
    MushafTextState state, {
    required int pageNumber,
    required bool isFirstPage,
    required bool isLastPage,
  }) {
    // Ensure we have a key for this page
    _pageKeys.putIfAbsent(pageNumber, () => GlobalKey());

    return RepaintBoundary(
      key: _pageKeys[pageNumber],
      child: Container(
        color: isDark ? const Color(0xFF0A0F1A) : const Color(0xFFF5F3EE),
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: MushafPageContent(
                  surah: surah,
                  ayahs: ayahs,
                  isDark: isDark,
                  fontSize: state.fontSize,
                  pageNumber: pageNumber,
                  isFirstPage: isFirstPage,
                  isLastPage: isLastPage,
                  selectedAyah: state.selectedAyah,
                  onAyahSelected: (ayah) {
                    context.read<MushafTextCubit>().selectAyah(ayah);
                    // Action sheet will be shown from MushafPageContent
                  },
                  isAyahBookmarked: isBookmarked,
                  onToggleBookmark: _toggleBookmark,
                  onListenAyah: (ayah) =>
                      listenToVerse(ayah.surahNumber, ayah.ayahNumber),
                  onCompleteSurah: () =>
                      _handleManualCompletion(surah.surahNumber),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              child: Text(
                'page_share_title'.tr(
                  namedArgs: {
                    'surah': context.locale.languageCode == 'ar'
                        ? surah.nameArabic
                        : surah.nameEnglish,
                    'page': localizeNumber(pageNumber, context),
                  },
                ),
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
