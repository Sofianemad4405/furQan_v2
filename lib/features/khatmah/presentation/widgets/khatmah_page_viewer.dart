import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'package:furqan/features/reading/presentation/widgets/verse_share.dart';
import 'package:furqan/features/reading/presentation/widgets/verse_actions.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_page_controls.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:furqan/core/quran/quran_data_service.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/cached_quran_page.dart';
import 'package:furqan/features/quran_renderer/rendering/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_theme_picker.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/quran_page_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:screenshot/screenshot.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/reading/presentation/reading_clock.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/domain/user_progress_repo.dart';

import 'package:confetti/confetti.dart';
import 'dart:developer' as dev;
import 'dart:async';
import 'package:furqan/features/reading/presentation/reader_bookmarks.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/features/reading/presentation/reader_audio.dart';
import 'package:furqan/features/reading/presentation/verse_playback.dart';

/// Mushaf page viewer using custom Quran renderer.
/// Restricts navigation to the assigned daily wird pages only.
/// Tracks reading progress (ayahs read) per page like MushafTextViewScreen.
/// Auto-completes the daily wird when all pages are visited.
class KhatmahPageViewer extends StatefulWidget {
  final int startPage;
  final int endPage;

  /// Called when the user confirms they completed the wird.
  /// The parent should call KhatmahCubit.completeToday() or completeCurrentJuz().
  final VoidCallback? onCompleted;
  final bool showCompletionButton;

  const KhatmahPageViewer({
    super.key,
    required this.startPage,
    required this.endPage,
    this.onCompleted,
    this.showCompletionButton = true,
  });

  @override
  State<KhatmahPageViewer> createState() => _KhatmahPageViewerState();
}

class _KhatmahPageViewerState extends State<KhatmahPageViewer>
    with ReaderBookmarks, ReaderAudio {
  late int _currentPage;
  late PageController _pageController;
  final Set<int> _visitedPages = {};
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;
  late ConfettiController _confettiController;
  bool _hasCompletedWird = false;

  // Reading Time Logic
  late final ReadingClock _clock;

  // Highlight state
  int? _highlightSurah;
  int? _highlightAyah;

  // Mushaf page theme
  int _themeIndex = 0;

  // One-handed page flipping mode
  bool _oneHandedModeEnabled = true;

  // UI visibility (tap page to show/hide top bar & footer)
  bool _uiVisible = true;
  Timer? _uiHideTimer;

  /// Total pages in the daily wird
  int get _totalPages => widget.endPage - widget.startPage + 1;

  /// Whether the user is currently on the very last page of the wird
  bool get _isOnLastPage => _currentPage >= widget.endPage;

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
    );
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Restore last-saved page for this wird range, falling back to startPage
    final resumeService = _resumeService;
    final savedPage = resumeService.khatmahCurrentPage;
    final savedStart = resumeService.khatmahStartPage;
    final savedEnd = resumeService.khatmahEndPage;

    // Only restore if the saved range exactly matches the current wird range
    final canRestore =
        savedPage != null &&
        savedStart == widget.startPage &&
        savedEnd == widget.endPage &&
        savedPage >= widget.startPage &&
        savedPage <= widget.endPage;

    _currentPage = canRestore ? savedPage : widget.startPage;
    // Pre-populate visited pages based on restore: treat every page from
    // startPage up to the restored page as already visited. This keeps the
    // progress bar consistent with what the user actually read.
    if (canRestore) {
      for (int p = widget.startPage; p <= _currentPage; p++) {
        _visitedPages.add(p);
      }
    }
    final initialOffset = _currentPage - widget.startPage;
    _pageController = PageController(initialPage: initialOffset);
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    // Track the first page on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trackPageProgress(_currentPage);
    });

    // Initialize audio player
    loadBookmarks();
    _loadThemeIndex();

    // Persist journey immediately so the mode is set from the first open
    // (async fire-and-forget – no need to await)
    _resumeService.saveKhatmahProgress(
      currentPage: _currentPage,
      startPage: widget.startPage,
      endPage: widget.endPage,
    );
  }

  @override
  void dispose() {
    // Persist page so user resumes from same spot on reopen
    _resumeService.saveKhatmahProgress(
      currentPage: _currentPage,
      startPage: widget.startPage,
      endPage: widget.endPage,
    );
    _clock.dispose();
    _uiHideTimer?.cancel();
    _confettiController.dispose();
    _pageController.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  /// Track reading progress for a page using pageData.
  /// Format: [{"surah": 2, "start": 1, "end": 5}]
  /// Each entry represents a surah range on that page.
  void _trackPageProgress(int pageNumber) {
    if (_visitedPages.contains(pageNumber)) return;
    _visitedPages.add(pageNumber);

    // Get ayahs from this page using quran data service
    try {
      final pageRanges = getPageData(pageNumber);
      if (pageRanges.isEmpty) return;

      final List<ReadAyahPayload> payloads = [];

      for (final range in pageRanges) {
        final surah = int.tryParse(range['surah'].toString());
        final start = int.tryParse(range['start'].toString());
        final end = int.tryParse(range['end'].toString());

        if (surah == null || start == null || end == null) continue;

        // Create a payload for each ayah in the range
        for (int verse = start; verse <= end; verse++) {
          payloads.add(
            ReadAyahPayload(
              surahId: surah,
              ayahId: verse,
              lettersCount: 50, // Approximate letter count per ayah
            ),
          );
        }

        // Check if this surah is completed on this page
        // A surah is completed if the last verse on this page equals the total verses
        _checkSurahCompletion(surah, end);
      }

      if (payloads.isNotEmpty && mounted) {
        context.read<UserProgressCubit>().readAyahs(payloads);
        dev.log('📖 Tracked ${payloads.length} ayahs from page $pageNumber');
      }
    } catch (e) {
      dev.log('❌ Error tracking page $pageNumber: $e');
    }

    // Check if wird is completed (all pages visited)
    if (_visitedPages.length >= _totalPages && !_hasCompletedWird) {
      _onWirdCompleted();
    }
  }

  /// Check if a surah was completed on this page
  void _checkSurahCompletion(int surahNumber, int lastVerse) {
    try {
      // Get the total verse count for this surah from the quran data
      // We check if the next page starts a new surah at verse 1
      // That means the current surah ended on this page
      final totalVerses = _getSurahVerseCount(surahNumber);
      if (totalVerses != null && lastVerse >= totalVerses) {
        // Surah completed!
        if (mounted) {
          context.read<UserProgressCubit>().finishSurah(surahId: surahNumber);
          dev.log('🎉 Surah $surahNumber completed!');
        }
      }
    } catch (e) {
      dev.log('⚠️ Error checking surah completion: $e');
    }
  }

  /// Get total verse count for a surah using quran data API
  int? _getSurahVerseCount(int surahNumber) {
    try {
      return getVerseCount(surahNumber);
    } catch (_) {
      return null;
    }
  }

  /// Called when all wird pages have been visited — fires confetti and
  /// reveals the manual "أكملت الورد" confirmation button.
  void _onWirdCompleted() {
    if (_hasCompletedWird) return;
    _hasCompletedWird = true;
    _confettiController.play();
    HapticFeedback.heavyImpact();

    // Note: We do NOT auto-advance the plan here.
    // The user must tap the "أكملت الورد" button, which calls
    // widget.onCompleted to advance the plan.

    // if (mounted) {
    //   final isArabic = context.locale.languageCode == 'ar';
    //   // SnackBarHelper.showSnackBarOnce(
    //   //   context,
    //   //   isArabic
    //   //       ? 'أحسنت! أكملت ورد اليوم 🎉'
    //   //       : 'Well done! Today\'s wird completed 🎉',
    //   //   content: Row(
    //   //     children: [
    //   //       const Icon(
    //   //         Icons.check_circle_rounded,
    //   //         color: Colors.white,
    //   //         size: 24,
    //   //       ),
    //   //       const SizedBox(width: 10),
    //   //       Expanded(
    //   //         child: Text(
    //   //           isArabic
    //   //               ? 'أحسنت! أكملت ورد اليوم 🎉'
    //   //               : 'Well done! Today\'s wird completed 🎉',
    //   //           style: const TextStyle(
    //   //             color: Colors.white,
    //   //             fontSize: 14,
    //   //             fontWeight: FontWeight.bold,
    //   //             fontFamily: FurqanType.arabicFamily,
    //   //           ),
    //   //         ),
    //   //       ),
    //   //     ],
    //   //   ),
    //   //   backgroundColor: EmeraldColors.emerald600,
    //   //   behavior: SnackBarBehavior.floating,
    //   //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FurqanRadius.md)),
    //   //   margin: const EdgeInsets.all(FurqanSpace.lg),
    //   //   duration: const Duration(seconds: 3),
    //   //   dismissDirection: DismissDirection.horizontal,
    //   // );

    //   // Rebuild so the confirmation button appears in the footer
    //   setState(() {});
    // }
  }

  void _toggleUI() {
    HapticFeedback.lightImpact();
    setState(() => _uiVisible = !_uiVisible);
    _uiHideTimer?.cancel();
    if (_uiVisible) {
      _uiHideTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _uiVisible = false);
      });
    }
  }

  void _shareCurrentPage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      final number = _currentPage;
      final label = localizeNumber(number, context);
      final image = await _screenshotController.capture();
      if (image == null || !mounted) return;
      final file = await VerseShareUtils.pngFile(image, 'quran_page_$number');
      await SharePlus.instance.share(
        ShareParams(
          files: [file],
          text:
              "${'reading_page_of'.tr(namedArgs: {'page': label})}\n\n${'shared_from_furqan'.tr()}",
          subject: 'khatmah_share_subject'.tr(namedArgs: {'page': label}),
        ),
      );
    } catch (e) {
      dev.log('❌ Error sharing page: $e');
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = mushafBackgroundColors[_themeIndex];
    final textColor = mushafPrimaryColors[_themeIndex];
    final isArabic = context.locale.languageCode == 'ar';

    return MushafSystemBars(
      background: bgColor,
      child: Scaffold(
        backgroundColor: bgColor,
        body: Stack(
          children: [
            // ── Main layout ──────────────────────────────────────────────
            SafeArea(
              child: Column(
                children: [
                  // Collapsible top bar
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    child: _uiVisible
                        ? _buildTopBar(bgColor, textColor, isArabic)
                        : const SizedBox.shrink(),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggleUI,
                      child: _buildPageView(),
                    ),
                  ),
                  versePlayerBar(bgColor, textColor),
                  // Collapsible wird progress footer
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    child: _uiVisible
                        ? _oneHandedModeEnabled
                              ? Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: MushafPageControls(
                                    controller: _pageController,
                                    color: textColor,
                                    child: Directionality(
                                      textDirection: Directionality.of(context),
                                      child: _buildWirdProgressFooter(),
                                    ),
                                  ),
                                )
                              : _buildWirdProgressFooter()
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            // ── Confetti floats above everything ────────────────────────
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  EmeraldColors.emerald500,
                  EmeraldColors.emerald600,
                  Colors.amber,
                  Colors.blue,
                  Colors.pink,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(Color bgColor, Color textColor, bool isArabic) {
    return Container(
      constraints: const BoxConstraints(minHeight: kToolbarHeight),
      color: bgColor,
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: textColor),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'khatmah_page_label'.tr(
                    namedArgs: {
                      'current': localizeNumber(_currentPage, context),
                    },
                  ),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    fontFamily: FurqanType.arabicFamily,
                  ),
                ),
                Text(
                  '${localizeNumber(_totalPages, context)} ${'khatmah_pages_selected'.tr()}',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: FurqanType.caption,
                    fontWeight: FontWeight.w400,
                    fontFamily: FurqanType.arabicFamily,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.palette_outlined,
              color: EmeraldColors.emerald600,
            ),
            onPressed: _showThemePicker,
            tooltip: isArabic ? 'لون الصفحة' : 'Page Theme',
          ),
          IconButton(
            icon: Icon(
              _oneHandedModeEnabled
                  ? Icons.touch_app_rounded
                  : Icons.touch_app_outlined,
              color: _oneHandedModeEnabled
                  ? EmeraldColors.emerald600
                  : textColor.withValues(alpha: 0.5),
            ),
            onPressed: () async {
              setState(() => _oneHandedModeEnabled = !_oneHandedModeEnabled);
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(
                'mushaf_one_handed_khatmah',
                _oneHandedModeEnabled,
              );
            },
            tooltip: isArabic ? 'التصفح بيد واحدة' : 'One-handed mode',
          ),
          if (_isSharing)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(EmeraldColors.emerald600),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(
                Icons.share_rounded,
                color: EmeraldColors.emerald600,
              ),
              onPressed: _shareCurrentPage,
              tooltip: 'Share',
            ),
        ],
      ),
    );
  }

  Widget _buildPageView() {
    final bgColor = mushafBackgroundColors[_themeIndex];
    final pageView = PageView.builder(
      dragStartBehavior: DragStartBehavior.down,
      controller: _pageController,
      // ClampingScrollPhysics gives crisp, immediate page snaps without the
      // rubber-band overshoot that BouncingScrollPhysics adds.
      physics: const ClampingScrollPhysics(),
      allowImplicitScrolling: true,
      itemCount: _totalPages,
      onPageChanged: (index) {
        final pageNumber = widget.startPage + index;
        setState(() {
          _currentPage = pageNumber;
        });
        _trackPageProgress(pageNumber);
        // Persist so user resumes here if they leave mid-session
        _resumeService.saveKhatmahProgress(
          currentPage: pageNumber,
          startPage: widget.startPage,
          endPage: widget.endPage,
        );
      },
      itemBuilder: (context, index) {
        final pageNumber = widget.startPage + index;
        return CachedQuranPage(
          child: QuranPageView(
            pageNumber: pageNumber,
            themeIndex: _themeIndex,
            highlightSurah: _highlightSurah,
            highlightAyah: _highlightAyah,
            bookmarkedAyahs: bookmarkedVerseIds,
            onVerseLongPress: _showAyahActionsSheet,
          ),
        );
      },
    );

    return Screenshot(
      controller: _screenshotController,
      child: Container(
        color: bgColor,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: pageView,
        ),
      ),
    );
  }

  Widget _buildWirdProgressFooter() {
    final bgColor = mushafBackgroundColors[_themeIndex];

    final completedPages = _visitedPages.length;
    // Guard against division by zero (totalPages could theoretically be 0)
    final progress = _totalPages > 0
        ? (completedPages / _totalPages).clamp(0.0, 1.0)
        : 0.0;
    final percentInt = (progress * 100).round().clamp(0, 100);
    final isArabic = context.locale.languageCode == 'ar';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Progress bar row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border(
              top: BorderSide(
                color: EmeraldColors.emerald200.withValues(alpha: 0.4),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      '${localizeNumber(completedPages, context)}/${localizeNumber(_totalPages, context)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: EmeraldColors.emerald700,
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.sm),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(FurqanRadius.sm),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: Colors.grey.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation(
                            EmeraldColors.emerald600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FurqanSpace.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: EmeraldColors.emerald600,
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                ),
                child: Text(
                  '${localizeNumber(percentInt, context)}%',
                  style: const TextStyle(
                    fontSize: FurqanType.caption,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        // "أكملت الورد" button — shown when:
        //   a) all pages have been visited (_hasCompletedWird), OR
        //   b) user has scrolled to the last page (_isOnLastPage)
        if (_hasCompletedWird || _isOnLastPage)
          Container(
            color: bgColor,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  _confettiController.play();
                  HapticFeedback.heavyImpact();
                  // Notify parent to advance the plan
                  widget.onCompleted?.call();
                  // Clear saved khatmah progress so reopening shows new wird
                  _resumeService.saveKhatmahProgress(
                    currentPage: widget.startPage,
                    startPage: 0, // sentinel — range won't match next wird
                    endPage: 0,
                  );
                  Future.delayed(const Duration(milliseconds: 400), () {
                    if (mounted) {
                      Navigator.of(context, rootNavigator: true).maybePop();
                    }
                  });
                },
                icon: const Icon(Icons.check_circle_rounded, size: 20),
                label: Text(
                  isArabic ? 'أكملت الورد ✓' : 'Wird Completed ✓',
                  style: const TextStyle(
                    fontSize: FurqanType.body,
                    fontWeight: FontWeight.bold,
                    fontFamily: FurqanType.arabicFamily,
                    letterSpacing: 0.3,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: EmeraldColors.emerald600,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
                  shadowColor: EmeraldColors.emerald600.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ============ Ayah Actions & Helpers ============

  Future<void> _loadThemeIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = readMushafTheme(prefs);
    final oneHanded = prefs.getBool('mushaf_one_handed_khatmah') ?? true;
    if (mounted) {
      setState(() {
        _themeIndex = clampThemeIndex(saved);
        _oneHandedModeEnabled = oneHanded;
      });
    }
  }

  Future<void> _setThemeIndex(int index) async {
    final clamped = clampThemeIndex(index);
    setState(() {
      _themeIndex = clamped;
    });
    final prefs = await SharedPreferences.getInstance();
    await writeMushafTheme(prefs, clamped);
  }

  void _showThemePicker() {
    showMushafThemePicker(
      context,
      current: _themeIndex,
      onSelected: _setThemeIndex,
    );
  }

  Future<void> _showAyahActionsSheet(int surah, int verse) async {
    setState(() {
      _highlightSurah = surah;
      _highlightAyah = verse;
    });
    await VerseActions(context).show(
      surah,
      verse,
      bookmarked: isBookmarked(surah, verse),
      onBookmark: () => toggleBookmark(surah, verse),
      onListen: () => listenToVerse(surah, verse),
    );
    if (mounted) setState(() => updateAudioHighlight(audioHighlight));
  }

  @override
  void updateAudioHighlight(VerseSelection? verse) {
    _highlightSurah = verse?.surah;
    _highlightAyah = verse?.ayah;
  }
}
