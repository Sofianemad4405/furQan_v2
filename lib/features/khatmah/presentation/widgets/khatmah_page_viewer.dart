import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/features/quran_renderer/data/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/data/qcf_font_loader.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/quran_page_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:screenshot/screenshot.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';

import 'package:confetti/confetti.dart';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'dart:async';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/features/reading/data/repos/mushaf_text_repository.dart';
import 'package:furqan/features/reading/presentation/widgets/unified_tafsir_dialog.dart';
import 'package:furqan/features/reading/presentation/widgets/similarity_match_sheet.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/presentation/widgets/reciter_selection_sheet.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:just_audio/just_audio.dart';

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

class _KhatmahPageViewerState extends State<KhatmahPageViewer> {
  late int _currentPage;
  late PageController _pageController;
  final Set<int> _visitedPages = {};
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;
  late ConfettiController _confettiController;
  bool _hasCompletedWird = false;

  // Reading Time Logic
  Timer? _readingTimer;

  // Highlight state
  int? _highlightSurah;
  int? _highlightAyah;

  // Bookmarked ayahs tracking
  Map<String, List<int>> _bookmarkedAyahs = {};

  // Mushaf page theme
  int _themeIndex = 0;

  // One-handed page flipping mode
  bool _oneHandedModeEnabled = true;

  // UI visibility (tap page to show/hide top bar & footer)
  bool _uiVisible = true;
  Timer? _uiHideTimer;

  // Audio player for ayah recitation
  AudioPlayer? _ayahAudioPlayer;
  StreamSubscription? _playerStateSubscription;
  StreamSubscription<bool>? _playingStreamSubscription;
  int? _audioHighlightSurah;
  int? _audioHighlightAyah;
  LocalReciterInfo? _currentReciter;
  int? _currentAudioSurah;
  int? _currentAudioAyah;
  bool _isAudioPlaying = false;

  /// Total pages in the daily wird
  int get _totalPages => widget.endPage - widget.startPage + 1;

  /// Whether the user is currently on the very last page of the wird
  bool get _isOnLastPage => _currentPage >= widget.endPage;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Restore last-saved page for this wird range, falling back to startPage
    final resumeService = sl<ResumeJourneyService>();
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
    _ayahAudioPlayer = AudioPlayer();
    _loadBookmarkedAyahs();
    _loadThemeIndex();

    // Eagerly preload fonts for a wide window around the starting page so
    // the first several flips are instant even before onPageChanged fires.
    QcfFontLoader.instance.preloadRange(_currentPage, radius: 8);

    // Start reading timer (tracks every 10 seconds)
    _readingTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) {
        // Record ~10 seconds of reading time (10/60 minutes)
        context.read<UserProgressCubit>().recordReadingTime(minutes: 10 / 60.0);
      }
    });

    // Persist journey immediately so the mode is set from the first open
    // (async fire-and-forget – no need to await)
    sl<ResumeJourneyService>().saveKhatmahProgress(
      currentPage: _currentPage,
      startPage: widget.startPage,
      endPage: widget.endPage,
    );
  }

  @override
  void dispose() {
    // Persist page so user resumes from same spot on reopen
    sl<ResumeJourneyService>().saveKhatmahProgress(
      currentPage: _currentPage,
      startPage: widget.startPage,
      endPage: widget.endPage,
    );
    _readingTimer?.cancel();
    _uiHideTimer?.cancel();
    _playerStateSubscription?.cancel();
    _playingStreamSubscription?.cancel();
    _ayahAudioPlayer?.stop();
    _ayahAudioPlayer?.dispose();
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
    //   //             fontFamily: 'IBM Plex Sans Arabic',
    //   //           ),
    //   //         ),
    //   //       ),
    //   //     ],
    //   //   ),
    //   //   backgroundColor: EmeraldColors.emerald600,
    //   //   behavior: SnackBarBehavior.floating,
    //   //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    //   //   margin: const EdgeInsets.all(16),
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
      // Capture screenshot
      final image = await _screenshotController.capture();
      if (image == null) {
        dev.log('❌ Failed to capture screenshot');
        return;
      }

      // Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/quran_page_$_currentPage.png');
      await file.writeAsBytes(image);

      // Share the image
      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'Page $_currentPage from the Holy Quran\n\n${'shared_from_furqan'.tr()}',
        subject: 'khatmah_share_subject'.tr(
          namedArgs: {'page': _currentPage.toString()},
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

    return Scaffold(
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
                // Page content — gets ALL remaining height
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggleUI,
                    child: _buildPageView(),
                  ),
                ),
                if (_currentAudioSurah != null && _currentReciter != null)
                  _buildAudioPlayerBar(bgColor, textColor, isArabic),
                // Collapsible wird progress footer
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  child: _uiVisible
                      ? _buildWirdProgressFooter()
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
    );
  }

  Widget _buildTopBar(Color bgColor, Color textColor, bool isArabic) {
    return Container(
      height: kToolbarHeight,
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
                      'current': localizeNumber(_currentPage, context)
                    },
                  ),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    fontFamily: 'IBM Plex Sans Arabic',
                  ),
                ),
                Text(
                  '${localizeNumber(_totalPages, context)} ${'khatmah_pages_selected'.tr()}',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'IBM Plex Sans Arabic',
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
                  'mushaf_one_handed_khatmah', _oneHandedModeEnabled);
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
                  valueColor:
                      AlwaysStoppedAnimation(EmeraldColors.emerald600),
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
    final bookmarkSet = <String>{};
    for (final entry in _bookmarkedAyahs.entries) {
      final surahNum = int.tryParse(entry.key);
      if (surahNum == null) continue;
      for (final ayahNum in entry.value) {
        bookmarkSet.add('$surahNum:$ayahNum');
      }
    }

    final pageView = PageView.builder(
      // reverse: true,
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
        // Eagerly warm fonts for adjacent pages in both directions.
        QcfFontLoader.instance.preloadAhead(pageNumber, count: 6);
        QcfFontLoader.instance.preloadAhead(pageNumber, count: -6);
        // Persist so user resumes here if they leave mid-session
        sl<ResumeJourneyService>().saveKhatmahProgress(
          currentPage: pageNumber,
          startPage: widget.startPage,
          endPage: widget.endPage,
        );
      },
      itemBuilder: (context, index) {
        final pageNumber = widget.startPage + index;
        return _CachedQuranPage(
          child: QuranPageView(
            pageNumber: pageNumber,
            themeIndex: _themeIndex,
            highlightSurah: _highlightSurah,
            highlightAyah: _highlightAyah,
            bookmarkedAyahs: bookmarkSet.isEmpty ? null : bookmarkSet,
            onVerseLongPress: (s, a) => _onVerseTap(s, a),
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
          child: Stack(
            children: [
              pageView,
              if (_oneHandedModeEnabled)
                Positioned.fill(
                  child: _OneHandedNavigationOverlay(
                    controller: _pageController,
                    onPageTapped: _toggleUI,
                  ),
                ),
            ],
          ),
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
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
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: EmeraldColors.emerald600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${localizeNumber(percentInt, context)}%',
                  style: const TextStyle(
                    fontSize: 12,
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
                  sl<ResumeJourneyService>().saveKhatmahProgress(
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
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'IBM Plex Sans Arabic',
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

  Future<void> _loadBookmarkedAyahs() async {
    final likedAyahsDataSource = sl<LikedAyahsDataSource>();
    final bookmarks = await likedAyahsDataSource.getLikedAyahs();
    if (mounted) {
      setState(() {
        _bookmarkedAyahs = bookmarks;
      });
    }
  }

  Future<void> _loadThemeIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt('mushaf_theme_index') ?? 0;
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
    await prefs.setInt('mushaf_theme_index', clamped);
  }

  void _showThemePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final bgColor = mushafBackgroundColors[_themeIndex];
        final textColor = mushafPrimaryColors[_themeIndex];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                ctx.locale.languageCode == 'ar' ? 'لون الصفحة' : 'Page Theme',
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'IBM Plex Sans Arabic',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: mushafBackgroundColors.length,
                  itemBuilder: (_, i) {
                    final isSelected = i == _themeIndex;
                    return GestureDetector(
                      onTap: () {
                        _setThemeIndex(i);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: mushafBackgroundColors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? EmeraldColors.emerald600
                                : Colors.grey.shade300,
                            width: isSelected ? 3 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: EmeraldColors.emerald500
                                        .withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  bool _isAyahBookmarked(int surahNumber, int ayahNumber) {
    final plainKey = surahNumber.toString();
    final paddedKey = surahNumber.toString().padLeft(3, '0');
    return (_bookmarkedAyahs[plainKey]?.contains(ayahNumber) ?? false) ||
        (_bookmarkedAyahs[paddedKey]?.contains(ayahNumber) ?? false);
  }

  Future<void> _toggleBookmark(int surahNumber, int ayahNumber) async {
    final likedAyahsDataSource = sl<LikedAyahsDataSource>();
    final paddedKey = surahNumber.toString().padLeft(3, '0');
    final plainKey = surahNumber.toString();
    final surahKey = _bookmarkedAyahs.containsKey(paddedKey)
        ? paddedKey
        : plainKey;

    await likedAyahsDataSource.toggleAyahLike(
      surahIndex: surahKey,
      verseNumber: ayahNumber,
    );
    await _loadBookmarkedAyahs();
  }

  /// handle verse tap
  void _onVerseTap(int surahNumber, int verseNumber) {
    _showAyahActionsSheet(surahNumber, verseNumber);
  }

  /// Create a MushafTextAyah from QCF data
  Future<MushafTextAyah?> _getMushafTextAyah(
    int surahNumber,
    int ayahNumber,
  ) async {
    try {
      final repo = sl<MushafTextRepository>();
      final surah = await repo.getSurah(surahNumber);
      if (surah != null) {
        return surah.ayahs.firstWhere((a) => a.ayahNumber == ayahNumber);
      }
    } catch (e) {
      dev.log('❌ Error getting MushafTextAyah: $e');
    }
    return null;
  }

  /// Show ayah actions bottom sheet
  void _showAyahActionsSheet(int surahNumber, int verseNumber) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    String arabicText;
    try {
      arabicText = getVerse(surahNumber, verseNumber);
    } catch (_) {
      arabicText = '';
    }

    String surahName;
    try {
      surahName = isArabic
          ? getSurahNameArabic(surahNumber)
          : getSurahNameEnglish(surahNumber);
    } catch (_) {
      surahName = '';
    }

    // Temporarily highlight the selected verse
    setState(() {
      _highlightSurah = surahNumber;
      _highlightAyah = verseNumber;
    });

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Text(
                      '$surahName - ${isArabic ? 'آية' : 'Verse'} $verseNumber',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // Bookmark
                    _buildActionButton(
                      icon: _isAyahBookmarked(surahNumber, verseNumber)
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      label: _isAyahBookmarked(surahNumber, verseNumber)
                          ? 'mushaf_bookmarked'.tr()
                          : 'mushaf_bookmark'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _toggleBookmark(surahNumber, verseNumber);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Listen
                    _buildActionButton(
                      icon: Icons.headphones_rounded,
                      label: 'mushaf_listen'.tr(),
                      isDark: isDark,
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        final reciter = await getOrSelectReciter(context);
                        if (reciter != null && mounted) {
                          _playAyahWithReciter(surahNumber, verseNumber, reciter);
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // Translation
                    _buildActionButton(
                      icon: Icons.translate_rounded,
                      label: 'mushaf_translation'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTranslationSheet(
                          surahNumber,
                          verseNumber,
                          arabicText,
                          surahName,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Tafsir
                    _buildActionButton(
                      icon: Icons.auto_stories_rounded,
                      label: 'reading_tafsir'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTafsirSheet(surahNumber, verseNumber, surahName);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Share Ayah
                    _buildActionButton(
                      icon: Icons.share_rounded,
                      label: 'mushaf_share'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showShareSheet(
                          surahNumber,
                          verseNumber,
                          arabicText,
                          surahName,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Copy
                    _buildActionButton(
                      icon: Icons.copy_rounded,
                      label: 'mushaf_copy'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: arabicText));
                        Navigator.pop(sheetContext);
                        SnackBarHelper.showSnackBarOnce(
                          context,
                          'mushaf_copied_clipboard'.tr(),
                          content: Text(
                            'mushaf_copied_clipboard'.tr(),
                            style: const TextStyle(color: Colors.white),
                          ),
                          behavior: SnackBarBehavior.floating,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Find Similarities
                    _buildActionButton(
                      icon: Icons.manage_search_rounded,
                      label: 'mushaf_find_similarities'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showSimilaritiesSheet(surahNumber, verseNumber);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {
      // Clear highlight when sheet is dismissed (unless audio is playing)
      if (_audioHighlightSurah == null) {
        setState(() {
          _highlightSurah = null;
          _highlightAyah = null;
        });
      }
    });
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF059669), size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black,
                fontFamily: 'IBM Plex Sans Arabic',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods for sheets (Translation, Tafsir, etc)

  void _showTranslationSheet(
    int surahNumber,
    int verseNumber,
    String arabicText,
    String surahName,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);

    final translationFuture = _getMushafTextAyah(surahNumber, verseNumber);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => FutureBuilder<MushafTextAyah?>(
        future: translationFuture,
        builder: (context, snapshot) {
          final ayah = snapshot.data;
          final translationText = ayah?.translationText ?? '';

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
              ),
              child: Container(
                padding: EdgeInsets.all(responsive.sp(24)),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(responsive.radius(24)),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: responsive.sp(40),
                          height: responsive.sp(4),
                          margin: EdgeInsets.only(bottom: responsive.sp(16)),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(
                              responsive.radius(2),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        'mushaf_translation'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(18),
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: responsive.sp(8)),
                      Text(
                        '$surahName - ${isArabic ? 'آية' : 'Verse'} $verseNumber',
                        style: TextStyle(
                          fontSize: responsive.fontSize(14),
                          color: const Color(0xFF059669),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: responsive.sp(20)),
                      Container(
                        padding: EdgeInsets.all(responsive.sp(16)),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.black.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(
                            responsive.radius(12),
                          ),
                        ),
                        child: Text(
                          arabicText,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: responsive.fontSize(22),
                            height: 1.8,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: responsive.sp(16)),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else
                        Container(
                          padding: EdgeInsets.all(responsive.sp(16)),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF059669,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              responsive.radius(12),
                            ),
                            border: Border.all(
                              color: const Color(
                                0xFF059669,
                              ).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            translationText.isNotEmpty
                                ? translationText
                                : 'error_no_data'.tr(),
                            style: TextStyle(
                              fontSize: responsive.fontSize(16),
                              height: 1.6,
                              color: isDark
                                  ? Colors.grey[300]
                                  : Colors.grey[800],
                            ),
                            textAlign: TextAlign.start,
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                      SizedBox(height: responsive.sp(20)),
                      TextButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: Text('common_cancel'.tr()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showTafsirSheet(int surahNumber, int verseNumber, String surahName) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String arabicText;
    try {
      arabicText = getVerse(surahNumber, verseNumber);
    } catch (_) {
      arabicText = '';
    }

    String surahNameArabic;
    String surahNameEnglish;
    try {
      surahNameArabic = getSurahNameArabic(surahNumber);
      surahNameEnglish = getSurahNameEnglish(surahNumber);
    } catch (_) {
      surahNameArabic = surahName;
      surahNameEnglish = surahName;
    }

    showDialog(
      context: context,
      builder: (context) => UnifiedTafsirDialog(
        surahNumber: surahNumber,
        ayahNumber: verseNumber,
        ayahText: arabicText,
        surahNameArabic: surahNameArabic,
        surahNameEnglish: surahNameEnglish,
        isDark: isDark,
      ),
    );
  }

  void _showShareSheet(
    int surahNumber,
    int verseNumber,
    String arabicText,
    String surahName,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);
    final repaintBoundaryKey = GlobalKey();

    final ayah = await _getMushafTextAyah(surahNumber, verseNumber);
    final translationText = ayah?.translationText ?? '';
    String surahNameArabic;
    try {
      surahNameArabic =
          ayah?.surahNameArabic ?? getSurahNameArabic(surahNumber);
    } catch (_) {
      surahNameArabic = surahName;
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        bool includeTafsir = true;

        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(sheetContext).size.height * 0.9,
                ),
                child: Container(
                  padding: EdgeInsets.all(responsive.sp(24)),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(responsive.radius(24)),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: responsive.sp(40),
                          height: responsive.sp(4),
                          margin: EdgeInsets.only(bottom: responsive.sp(16)),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(
                              responsive.radius(2),
                            ),
                          ),
                        ),
                        Text(
                          'reading_share_verse'.tr(),
                          style: TextStyle(
                            fontSize: responsive.fontSize(18),
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        SizedBox(height: responsive.sp(16)),

                        // Tafsir Toggle
                        SwitchListTile(
                          value: includeTafsir,
                          onChanged: (val) {
                            setState(() {
                              includeTafsir = val;
                            });
                          },
                          title: Text(
                            'mushaf_translation'.tr(),
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 14,
                            ),
                          ),
                          activeColor: const Color(0xFF059669),
                          contentPadding: EdgeInsets.zero,
                        ),

                        SizedBox(height: responsive.sp(8)),

                        Center(
                          child: Transform.scale(
                            scale: 0.9,
                            child: ShareableVerseCard(
                              verse: Verse(
                                verseNumber: verseNumber,
                                text: arabicText,
                                translation: includeTafsir
                                    ? translationText
                                    : '',
                                isLiked: false,
                              ),
                              surah: Surah(
                                index: surahNumber.toString().padLeft(3, '0'),
                                name: surahName,
                                verses: [],
                                count: 0,
                              ),
                              displayVerseNumber: verseNumber,
                              repaintBoundaryKey: repaintBoundaryKey,
                              isBasmala: verseNumber == 0,
                              isArabic: isArabic,
                              isDarkMode: isDark,
                              surahNameArabic: surahNameArabic,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await VerseShareUtils.shareVerse(
                                repaintBoundaryKey: repaintBoundaryKey,
                                isBasmala: verseNumber == 0,
                                surah: Surah(
                                  index: surahNumber.toString().padLeft(3, '0'),
                                  name: surahName,
                                  verses: [],
                                  count: 0,
                                ),
                                verseNumber: verseNumber,
                              );
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                            },
                            icon: const Icon(Icons.share, size: 20),
                            label: Text(
                              'mushaf_share_as_card'.tr(),
                              style: const TextStyle(
                                fontFamily: "IBM Plex Sans Arabic",
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSimilaritiesSheet(int surahNumber, int verseNumber) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final ayah = await _getMushafTextAyah(surahNumber, verseNumber);
    if (ayah == null || !mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: SimilarityMatchSheet(ayah: ayah, isDark: isDark),
      ),
    );
  }

  Future<void> _playAyahWithReciter(
    int surahNumber,
    int verseNumber,
    LocalReciterInfo reciter,
  ) async {
    try {
      await context.read<AudioCubit>().stop();
      await _ayahAudioPlayer?.stop();

      final recitationDataSource = sl<RecitationLocalDataSource>();
      final audioInfo = await recitationDataSource.getVerseAudioInfo(
        reciterId: reciter.id,
        surahNumber: surahNumber,
        ayahNumber: verseNumber,
      );

      if (audioInfo == null || audioInfo.audioUrl.isEmpty) {
        if (mounted) {
          SnackBarHelper.showSnackBarOnce(
            context,
            context.locale.languageCode == 'ar'
                ? 'لم يتم العثور على الصوت'
                : 'Audio not found',
          );
        }
        return;
      }

      setState(() {
        _highlightSurah = surahNumber;
        _highlightAyah = verseNumber;
        _audioHighlightSurah = surahNumber;
        _audioHighlightAyah = verseNumber;
        _currentReciter = reciter;
        _currentAudioSurah = surahNumber;
        _currentAudioAyah = verseNumber;
        _isAudioPlaying = true;
      });

      await _ayahAudioPlayer?.setUrl(audioInfo.audioUrl);
      await _ayahAudioPlayer?.play();

      dev.log('✅ Playing ayah $verseNumber with ${reciter.nameEn}');

      _playerStateSubscription?.cancel();
      _playerStateSubscription = _ayahAudioPlayer?.playerStateStream.listen((
        state,
      ) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) {
            setState(() {
              _highlightSurah = null;
              _highlightAyah = null;
              _audioHighlightSurah = null;
              _audioHighlightAyah = null;
              _isAudioPlaying = false;
            });
          }
        }
      });

      _playingStreamSubscription?.cancel();
      _playingStreamSubscription = _ayahAudioPlayer?.playingStream.listen((
        isPlaying,
      ) {
        if (mounted) {
          setState(() {
            _isAudioPlaying = isPlaying;
          });
        }
      });
    } catch (e) {
      dev.log('❌ Error playing ayah: $e');
      setState(() {
        _highlightSurah = null;
        _highlightAyah = null;
        _audioHighlightSurah = null;
        _audioHighlightAyah = null;
        _isAudioPlaying = false;
      });
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          context.locale.languageCode == 'ar'
              ? 'حدث خطأ أثناء تشغيل الصوت'
              : 'Error playing audio',
        );
      }
    }
  }

  Future<void> _togglePlayPause() async {
    if (_currentAudioSurah == null ||
        _currentAudioAyah == null ||
        _currentReciter == null) {
      return;
    }

    final player = _ayahAudioPlayer;
    if (player == null) return;

    if (player.playing) {
      await player.pause();
      return;
    }

    if (player.audioSource == null || player.processingState == ProcessingState.idle) {
      await _playAyahWithReciter(
        _currentAudioSurah!,
        _currentAudioAyah!,
        _currentReciter!,
      );
      return;
    }

    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero);
    }

    await player.play();
  }

  Future<void> _replayCurrentAyah() async {
    if (_currentAudioSurah == null ||
        _currentAudioAyah == null ||
        _currentReciter == null) {
      return;
    }
    await _playAyahWithReciter(
      _currentAudioSurah!,
      _currentAudioAyah!,
      _currentReciter!,
    );
  }

  Future<void> _playNextAyah() async {
    if (_currentAudioSurah == null ||
        _currentAudioAyah == null ||
        _currentReciter == null) {
      return;
    }

    int surah = _currentAudioSurah!;
    int ayah = _currentAudioAyah!;
    final verseCount = getVerseCount(surah);

    if (ayah < verseCount) {
      ayah += 1;
    } else if (surah < 114) {
      surah += 1;
      ayah = 1;
    }

    await _playAyahWithReciter(surah, ayah, _currentReciter!);
  }

  Future<void> _playPrevAyah() async {
    if (_currentAudioSurah == null ||
        _currentAudioAyah == null ||
        _currentReciter == null) {
      return;
    }

    int surah = _currentAudioSurah!;
    int ayah = _currentAudioAyah!;

    if (ayah > 1) {
      ayah -= 1;
    } else if (surah > 1) {
      surah -= 1;
      ayah = getVerseCount(surah);
    }

    await _playAyahWithReciter(surah, ayah, _currentReciter!);
  }

  Future<void> _changeReciter() async {
    final reciter = await showReciterSelectionSheet(context);
    if (reciter == null || !mounted) return;

    setState(() {
      _currentReciter = reciter;
    });

    if (_currentAudioSurah != null && _currentAudioAyah != null) {
      await _playAyahWithReciter(_currentAudioSurah!, _currentAudioAyah!, reciter);
    }
  }

  Future<void> _dismissAudioPlayer() async {
    await _ayahAudioPlayer?.stop();
    if (!mounted) return;
    setState(() {
      _currentReciter = null;
      _currentAudioSurah = null;
      _currentAudioAyah = null;
      _isAudioPlaying = false;
      _highlightSurah = null;
      _highlightAyah = null;
      _audioHighlightSurah = null;
      _audioHighlightAyah = null;
    });
  }

  Widget _buildAudioPlayerBar(Color bgColor, Color textColor, bool isArabic) {
    final reciter = _currentReciter;
    final surah = _currentAudioSurah;
    final ayah = _currentAudioAyah;
    if (reciter == null || surah == null || ayah == null) {
      return const SizedBox.shrink();
    }

    final reciterName = isArabic ? reciter.nameAr : reciter.nameEn;
    final surahName = isArabic ? getSurahNameArabic(surah) : getSurahNameEnglish(surah);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _playPrevAyah,
            icon: Icon(Icons.skip_previous_rounded, color: textColor),
          ),
          IconButton(
            onPressed: _togglePlayPause,
            icon: Icon(
              _isAudioPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
              color: const Color(0xFF059669),
              size: 30,
            ),
          ),
          IconButton(
            onPressed: _playNextAyah,
            icon: Icon(Icons.skip_next_rounded, color: textColor),
          ),
          IconButton(
            onPressed: _replayCurrentAyah,
            icon: Icon(Icons.replay_rounded, color: textColor),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$surahName - ${isArabic ? 'آية' : 'Ayah'} $ayah',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    fontFamily: 'IBM Plex Sans Arabic',
                  ),
                ),
                Text(
                  reciterName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.7),
                    fontSize: 12,
                    fontFamily: 'IBM Plex Sans Arabic',
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _changeReciter,
            child: Text(isArabic ? 'تغيير' : 'Change'),
          ),
          IconButton(
            onPressed: _dismissAudioPlayer,
            icon: Icon(Icons.close_rounded, color: textColor.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}

// ============ One-Handed UX Components ============

class _OneHandedNavigationOverlay extends StatefulWidget {
  final PageController controller;
  final VoidCallback? onPageTapped;

  const _OneHandedNavigationOverlay({
    required this.controller,
    this.onPageTapped,
  });

  @override
  State<_OneHandedNavigationOverlay> createState() =>
      _OneHandedNavigationOverlayState();
}

class _OneHandedNavigationOverlayState
    extends State<_OneHandedNavigationOverlay> {
  bool _showButtons = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _startHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    if (!_showButtons && mounted) {
      setState(() => _showButtons = true);
    }
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _showButtons) {
        setState(() => _showButtons = false);
      }
    });
  }

  void _nextPage() {
    widget.controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _prevPage() {
    widget.controller.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pure overlay: GestureDetector covers full area (translucent) to reset
    // the hide timer on any tap/pan, while floating nav buttons sit at bottom.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: (_) {
        _startHideTimer();
        widget.onPageTapped?.call();
      },
      onPanDown: (_) => _startHideTimer(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bottom floating buttons for thumb-friendly navigation
          IgnorePointer(
            ignoring: !_showButtons,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _showButtons ? 1.0 : 0.0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _FloatingNavBtn(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () {
                        _startHideTimer();
                        _prevPage();
                      },
                    ),
                    _FloatingNavBtn(
                      icon: Icons.arrow_forward_ios_rounded,
                      onTap: () {
                        _startHideTimer();
                        _nextPage();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingNavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _FloatingNavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.4),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: const Color(0xFF059669), size: 24),
        ),
      ),
    );
  }
}

class _CachedQuranPage extends StatefulWidget {
  final Widget child;

  const _CachedQuranPage({required this.child});

  @override
  State<_CachedQuranPage> createState() => _CachedQuranPageState();
}

class _CachedQuranPageState extends State<_CachedQuranPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(child: widget.child);
  }
}
