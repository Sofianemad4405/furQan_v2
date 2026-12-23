import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:developer' as dev;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

// App's own quran_renderer — used for mushaf page view (QCF2 WOFF fonts)
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart'
    as local_quran;
import 'package:furqan/features/quran_renderer/data/mushaf_page_themes.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/cached_quran_page.dart';
import 'package:furqan/features/reading/presentation/widgets/mushaf/one_handed_navigation_overlay.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_theme_picker.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/quran_page_view.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/hizb_indicator.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/basmala_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/surah_header_widget.dart'
    as app_widgets;
import 'package:furqan/features/quran_renderer/presentation/widgets/verse_frame_widget.dart';

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/arabic_letter_counter.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/data/repos/mushaf_text_repository.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:furqan/features/reading/domain/mushaf_reading_credit.dart';
import 'package:furqan/features/reading/presentation/widgets/reciter_selection_sheet.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/features/reading/presentation/widgets/similarity_match_sheet.dart';
import 'package:furqan/features/reading/presentation/widgets/unified_tafsir_dialog.dart';

/// Reading view mode: full 604-page Mushaf or per-surah scrollable list.
part 'mushaf_parts/mushaf_ayah_sheets.dart';
part 'mushaf_parts/mushaf_surah_list_view.dart';

enum _ViewMode { mushafPage, surahList }

/// Lightweight QCF Mushaf viewer using the `qcf_quran_lite` package.
///
/// Supports two reading modes with a toggle:
/// 1. **Mushaf Page Mode** — 604 pages, page-by-page like the real Madinah Mushaf
/// 2. **Surah List Mode** — vertically scrollable list view for a single surah
class QcfLiteMushafScreen extends StatefulWidget {
  /// Starting surah number (1-indexed).
  final int initialSurahNumber;

  /// Optional ayah number to highlight initially (1-indexed).
  final int? initialAyahNumber;

  /// Optional Mushaf page number (1-indexed, 1..604) to open directly.
  final int? initialPage;

  const QcfLiteMushafScreen({
    super.key,
    required this.initialSurahNumber,
    this.initialAyahNumber,
    this.initialPage,
  });

  @override
  State<QcfLiteMushafScreen> createState() => _QcfLiteMushafScreenState();
}

class _QcfLiteMushafScreenState extends State<QcfLiteMushafScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  // ── View mode ──────────────────────────────────────────────────────────
  _ViewMode _viewMode = _ViewMode.mushafPage;
  int _listSurahNumber = 1;

  // ── Page controller (Mushaf mode) ──────────────────────────────────────
  late int _currentPage;
  late ValueNotifier<int> _currentPageNotifier;
  late PageController _pageController;
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;
  /// Pages the reader stayed on long enough for their ayahs to be counted.
  final Set<int> _creditedPages = {};
  bool _readingModeEnabled = true;
  Timer? _readingTimer;
  UserProgressCubit? _progress;
  int _pendingReadingSeconds = 0;
  Timer? _pageCreditTimer;
  bool _appInForeground = true;
  Timer? _resumeSaveDebounce;

  // ── Surah list mode ────────────────────────────────────────────────────
  final ItemScrollController _itemScrollController = ItemScrollController();

  // ── Highlighting ───────────────────────────────────────────────────────
  int? _highlightSurah;
  int? _highlightAyah;

  // ── Hizb transition tracking ───────────────────────────────────────────
  int _lastHizb = 0;
  OverlayEntry? _hizbOverlay;

  // ── Theme ──────────────────────────────────────────────────────────────
  int _themeIndex = 0;

  // ── One-handed mode ────────────────────────────────────────────────────
  bool _oneHandedModeEnabled = true;

  // ── UI visibility ──────────────────────────────────────────────────────
  bool _uiVisible = true;
  Timer? _uiHideTimer;

  // ── Bookmarks ──────────────────────────────────────────────────────────
  Map<String, List<int>> _bookmarkedAyahs = {};
  OverlayEntry? _bookmarkOverlay;
  late AnimationController _bookmarkAnimationController;
  late Animation<double> _bookmarkScaleAnimation;
  late Animation<double> _bookmarkOpacityAnimation;

  // ── Audio player ───────────────────────────────────────────────────────
  AudioPlayer? _ayahAudioPlayer;
  StreamSubscription? _playerStateSubscription;
  StreamSubscription<bool>? _playingStreamSubscription;
  int? _audioHighlightSurah;
  int? _audioHighlightAyah;
  LocalReciterInfo? _currentReciter;
  int? _currentAudioSurah;
  int? _currentAudioAyah;
  bool _isAudioPlaying = false;

  // ─────────────────────────── Lifecycle ──────────────────────────────────

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();
    _readingModeEnabled = sl<Prefs>().mushafReadingModeEnabled;

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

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

    // Resolve initial page from explicit page or surah + ayah
    int initialPage;
    if (widget.initialPage != null) {
      initialPage = widget.initialPage!.clamp(1, local_quran.totalMushafPages);
    } else {
      final ayah = widget.initialAyahNumber ?? 1;
      try {
        initialPage = local_quran.getPageNumber(
          widget.initialSurahNumber,
          ayah,
        );
      } catch (_) {
        try {
          initialPage = local_quran.getPageNumber(widget.initialSurahNumber, 1);
        } catch (_) {
          initialPage = 1;
        }
      }
    }

    _currentPage = initialPage;
    _currentPageNotifier = ValueNotifier<int>(_currentPage);
    _pageController = PageController(initialPage: initialPage - 1);
    _lastHizb = local_quran.getHizbNumber(initialPage);
    _listSurahNumber = widget.initialSurahNumber;

    // Initial highlight
    if (widget.initialAyahNumber != null) {
      _highlightSurah = widget.initialSurahNumber;
      _highlightAyah = widget.initialAyahNumber;
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _highlightSurah = null;
            _highlightAyah = null;
          });
        }
      });
    }

    _ayahAudioPlayer = AudioPlayer();
    _loadBookmarkedAyahs();
    _loadThemeIndex();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _persistResumeProgress();
      if (_readingModeEnabled) {
        _trackPageProgress(_currentPage);
        _startReadingTimer();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appInForeground = true;
      if (_readingModeEnabled) {
        _startReadingTimer();
        _trackPageProgress(_currentPage);
      }
      return;
    }
    // Reading time and page credit only accrue while the Mushaf is visible.
    _appInForeground = false;
    _stopReadingTimer();
    _pageCreditTimer?.cancel();
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _resumeSaveDebounce?.cancel();
      _persistResumeProgress();
    }
  }

  /// True while the reader can actually see the Mushaf: reading mode is on,
  /// the app is in the foreground and no other route covers this screen.
  bool get _isActivelyReading =>
      mounted &&
      _readingModeEnabled &&
      _appInForeground &&
      (ModalRoute.of(context)?.isCurrent ?? true);

  void _scheduleResumeSave() {
    _resumeSaveDebounce?.cancel();
    _resumeSaveDebounce = Timer(const Duration(milliseconds: 500), () {
      _persistResumeProgress();
    });
  }

  void _persistResumeProgress() {
    try {
      int surah = widget.initialSurahNumber;
      int ayah = 1;
      final pageRanges = local_quran.getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        surah = int.tryParse(first['surah'].toString()) ?? surah;
        ayah = int.tryParse(first['start'].toString()) ?? ayah;
      }
      sl<ResumeJourneyService>().saveQcfProgress(
        surah,
        ayah,
        pageNumber: _currentPage,
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();

    _resumeSaveDebounce?.cancel();
    _persistResumeProgress();

    _stopReadingTimer();
    _pageCreditTimer?.cancel();
    _uiHideTimer?.cancel();
    _playerStateSubscription?.cancel();
    _playingStreamSubscription?.cancel();
    _ayahAudioPlayer?.stop();
    _ayahAudioPlayer?.dispose();
    _bookmarkAnimationController.dispose();
    _bookmarkOverlay?.remove();
    _hizbOverlay?.remove();
    _pageController.dispose();
    _currentPageNotifier.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  // ─────────────────────── Preferences & Bookmarks ───────────────────────

  Future<void> _loadBookmarkedAyahs() async {
    final ds = sl<LikedAyahsDataSource>();
    final bookmarks = await ds.getLikedAyahs();
    if (mounted) setState(() => _bookmarkedAyahs = bookmarks);
  }

  Future<void> _loadThemeIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = readMushafTheme(prefs);
    final oneHanded = prefs.getBool('mushaf_one_handed') ?? true;
    if (mounted) {
      setState(() {
        _themeIndex = clampThemeIndex(saved);
        _oneHandedModeEnabled = oneHanded;
      });
    }
  }

  Future<void> _setThemeIndex(int index) async {
    final clamped = clampThemeIndex(index);
    setState(() => _themeIndex = clamped);
    final prefs = await SharedPreferences.getInstance();
    await writeMushafTheme(prefs, clamped);
  }

  bool _isAyahBookmarked(int surahNumber, int ayahNumber) {
    final plainKey = surahNumber.toString();
    final paddedKey = surahNumber.toString().padLeft(3, '0');
    return (_bookmarkedAyahs[plainKey]?.contains(ayahNumber) ?? false) ||
        (_bookmarkedAyahs[paddedKey]?.contains(ayahNumber) ?? false);
  }

  Future<void> _toggleBookmark(int surahNumber, int ayahNumber) async {
    final ds = sl<LikedAyahsDataSource>();
    final wasBookmarked = _isAyahBookmarked(surahNumber, ayahNumber);
    final paddedKey = surahNumber.toString().padLeft(3, '0');
    final plainKey = surahNumber.toString();
    final surahKey = _bookmarkedAyahs.containsKey(paddedKey)
        ? paddedKey
        : plainKey;

    await ds.toggleAyahLike(surahIndex: surahKey, verseNumber: ayahNumber);
    await _loadBookmarkedAyahs();
    if (!wasBookmarked && mounted) _showBookmarkAnimation();
  }

  // ─────────────────────── UI Visibility ─────────────────────────────────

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

  // ─────────────────────── Hizb Transition ───────────────────────────────

  void _showHizbTransition(int hizbNumber) {
    _hizbOverlay?.remove();
    final overlay = Overlay.of(context);
    final isArabic = context.locale.languageCode == 'ar';

    _hizbOverlay = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: IgnorePointer(
          child: Center(
            child: HizbIndicator(
              hizbNumber: hizbNumber,
              isArabic: isArabic,
              onDismissed: () {
                _hizbOverlay?.remove();
                _hizbOverlay = null;
              },
            ),
          ),
        ),
      ),
    );
    overlay.insert(_hizbOverlay!);
  }

  // ─────────────────────── Bookmark Animation ────────────────────────────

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

  // ─────────────────────── Page Progress Tracking ────────────────────────

  /// Starts the dwell countdown for [pageNumber]. Its ayahs are credited
  /// only if the reader is still on that page, actively reading, when the
  /// countdown ends; turning the page cancels it.
  void _trackPageProgress(int pageNumber) {
    _pageCreditTimer?.cancel();
    if (!_readingModeEnabled) return;
    if (_creditedPages.contains(pageNumber)) return;

    final List<ReadAyahPayload> payloads;
    try {
      payloads = _pagePayloads(pageNumber);
    } catch (e) {
      dev.log('Error preparing page $pageNumber progress: $e');
      return;
    }
    if (payloads.isEmpty) return;

    final letters = payloads.fold<int>(0, (sum, p) => sum + p.lettersCount);
    _pageCreditTimer = Timer(MushafReadingCredit.pageDwell(letters), () {
      if (!mounted || _currentPage != pageNumber) return;
      if (!_isActivelyReading) {
        // Covered by another screen: try again once the reader is back.
        _trackPageProgress(pageNumber);
        return;
      }
      _creditPage(pageNumber, payloads);
    });
  }

  List<ReadAyahPayload> _pagePayloads(int pageNumber) {
    final payloads = <ReadAyahPayload>[];
    for (final range in local_quran.getPageData(pageNumber)) {
      final r = range as Map;
      final surah = int.tryParse(r['surah'].toString());
      final start = int.tryParse(r['start'].toString());
      final end = int.tryParse(r['end'].toString());
      if (surah == null || start == null || end == null) continue;
      for (int verse = start; verse <= end; verse++) {
        payloads.add(
          ReadAyahPayload(
            surahId: surah,
            ayahId: verse,
            lettersCount: _ayahLetters(surah, verse),
          ),
        );
      }
    }
    return payloads;
  }

  int _ayahLetters(int surah, int ayah) {
    try {
      final letters = countArabicLetters(local_quran.getVerse(surah, ayah));
      if (letters > 0) return letters;
    } catch (_) {}
    return MushafReadingCredit.fallbackLettersPerAyah;
  }

  void _creditPage(int pageNumber, List<ReadAyahPayload> payloads) {
    if (!_creditedPages.add(pageNumber)) return;
    final progress = context.read<UserProgressCubit>();
    progress.readAyahs(payloads);

    for (final surah in payloads.map((p) => p.surahId).toSet()) {
      try {
        final finished = MushafReadingCredit.isSurahFinished(
          creditedPages: _creditedPages,
          firstPage: local_quran.getPageNumber(surah, 1),
          lastPage: local_quran.getPageNumber(
            surah,
            local_quran.getVerseCount(surah),
          ),
        );
        if (finished) progress.finishSurah(surahId: surah);
      } catch (_) {}
    }
  }

  // ─────────────────────── Navigation Helpers ────────────────────────────

  String _getCurrentPageInfo() {
    try {
      final pageRanges = local_quran.getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        final firstSurah = int.tryParse(first['surah'].toString());
        if (firstSurah != null) {
          final isArabic = context.locale.languageCode == 'ar';
          return isArabic
              ? local_quran.getSurahNameArabic(firstSurah)
              : local_quran.getSurahNameEnglish(firstSurah);
        }
      }
    } catch (_) {}
    return '';
  }

  int _getCurrentJuzNumber() {
    try {
      final pageRanges = local_quran.getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        final surah = int.tryParse(first['surah'].toString());
        final ayah = int.tryParse(first['start'].toString());
        if (surah != null && ayah != null) {
          return local_quran.getJuzNumber(surah, ayah);
        }
      }
    } catch (_) {}
    if (_currentPage == 1) return 1;
    if (_currentPage < 22) return 1;
    return ((_currentPage - 2) ~/ 20) + 1;
  }

  int _getCurrentHizbNumber() {
    final juz = _getCurrentJuzNumber();
    int hizb = (juz - 1) * 2 + 1;
    final juzStartPage = (juz == 1) ? 1 : (juz - 1) * 20 + 2;
    if (_currentPage >= juzStartPage + 10) hizb++;
    return hizb;
  }

  void _navigateToJuz(int juz) {
    if (juz < 1 || juz > 30) return;
    final targetPage = (juz == 1) ? 1 : (juz - 1) * 20 + 2;
    if (_pageController.hasClients) _pageController.jumpToPage(targetPage - 1);
    _currentPage = targetPage;
    _currentPageNotifier.value = targetPage;
    _scheduleResumeSave();
    _trackPageProgress(targetPage);
  }

  void _navigateToHizb(int hizb) {
    if (hizb < 1 || hizb > 60) return;
    int targetPage = (hizb - 1) * 10 + 2;
    if (hizb == 1) targetPage = 1;

    if (_pageController.hasClients) _pageController.jumpToPage(targetPage - 1);
    setState(() => _currentPage = targetPage);
    _currentPageNotifier.value = targetPage;
    _scheduleResumeSave();
    _trackPageProgress(targetPage);

    try {
      final pageRanges = local_quran.getPageData(targetPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        final surah = int.tryParse(first['surah'].toString());
        final startAyah = int.tryParse(first['start'].toString());
        if (surah != null && startAyah != null) {
          setState(() {
            _highlightSurah = surah;
            _highlightAyah = startAyah;
          });
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              setState(() {
                _highlightSurah = null;
                _highlightAyah = null;
              });
            }
          });
        }
      }
    } catch (_) {}
  }

  // ─────────────────────── Highlight Helpers ─────────────────────────────

  List<MushafHighlightVerse> _buildHighlights() {
    final highlights = <MushafHighlightVerse>[];
    final color = mushafHighlightColors[clampThemeIndex(_themeIndex)];

    // User-selected highlight (from long-press)
    if (_highlightSurah != null && _highlightAyah != null) {
      int page;
      try {
        page = local_quran.getPageNumber(_highlightSurah!, _highlightAyah!);
      } catch (_) {
        page = _currentPage;
      }
      highlights.add(
        MushafHighlightVerse(
          surah: _highlightSurah!,
          verseNumber: _highlightAyah!,
          page: page,
          color: color,
        ),
      );
    }

    // Audio playback highlight
    if (_audioHighlightSurah != null && _audioHighlightAyah != null) {
      int page;
      try {
        page = local_quran.getPageNumber(
          _audioHighlightSurah!,
          _audioHighlightAyah!,
        );
      } catch (_) {
        page = _currentPage;
      }
      highlights.add(
        MushafHighlightVerse(
          surah: _audioHighlightSurah!,
          verseNumber: _audioHighlightAyah!,
          page: page,
          color: color.withValues(alpha: 0.5),
        ),
      );
    }

    return highlights;
  }

  // ─────────────────────── Theme Picker ──────────────────────────────────

  void _showThemePicker() {
    showMushafThemePicker(
      context,
      current: _themeIndex,
      onSelected: _setThemeIndex,
    );
  }

  // ─────────────────────── Sharing ───────────────────────────────────────

  void _shareCurrentPage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      final image = await _screenshotController.capture();
      if (image == null) return;

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/quran_page_$_currentPage.png');
      await file.writeAsBytes(image);

      final surahName = _getCurrentPageInfo();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'page_share_title'.tr(
            namedArgs: {
              'surah': surahName.isNotEmpty ? surahName : 'Quran',
              'page': _currentPage.toString(),
            },
          ),
          subject: 'Quran Page - FurQan App',
        ),
      );
    } catch (e) {
      dev.log('Error sharing full page: $e');
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  // ─────────────────────── Ayah Actions ──────────────────────────────────

  void _onVerseLongPress(
    int surahNumber,
    int verseNumber,
    LongPressStartDetails details,
  ) {
    _showAyahActionsSheet(surahNumber, verseNumber);
  }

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
      dev.log('Error getting MushafTextAyah: $e');
    }
    return null;
  }

  // ─────────────────────── Audio Playback ────────────────────────────────

  Future<void> _playAyahWithReciter(
    int surahNumber,
    int verseNumber,
    LocalReciterInfo reciter,
  ) async {
    try {
      await context.read<AudioCubit>().stop();
      await _ayahAudioPlayer?.stop();

      final ds = sl<RecitationLocalDataSource>();
      final audioInfo = await ds.getVerseAudioInfo(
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
        if (mounted) setState(() => _isAudioPlaying = isPlaying);
      });
    } catch (e) {
      dev.log('Error playing ayah: $e');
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

    if (player.audioSource == null ||
        player.processingState == ProcessingState.idle) {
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
    final verseCount = local_quran.getVerseCount(surah);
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
      ayah = local_quran.getVerseCount(surah);
    }
    await _playAyahWithReciter(surah, ayah, _currentReciter!);
  }

  Future<void> _changeReciter() async {
    final reciter = await showReciterSelectionSheet(context);
    if (reciter == null || !mounted) return;
    setState(() => _currentReciter = reciter);
    if (_currentAudioSurah != null && _currentAudioAyah != null) {
      await _playAyahWithReciter(
        _currentAudioSurah!,
        _currentAudioAyah!,
        reciter,
      );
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

  // ─────────────────────── Reading Mode Toggle ───────────────────────────

  void _startReadingTimer() {
    _readingTimer?.cancel();
    _progress = context.read<UserProgressCubit>();
    // Keep the existing visibility checks, but combine six samples per write.
    _readingTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_isActivelyReading) {
        _pendingReadingSeconds += 10;
        if (_pendingReadingSeconds >= 60) _flushReadingTime();
      }
    });
  }

  void _stopReadingTimer() {
    _readingTimer?.cancel();
    _readingTimer = null;
    _flushReadingTime();
  }

  void _flushReadingTime() {
    if (_pendingReadingSeconds == 0) return;
    _progress!.recordReadingTime(minutes: _pendingReadingSeconds / 60);
    _pendingReadingSeconds = 0;
  }

  Widget _buildReadingModeToggle() {
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = mushafPrimaryColors[clampThemeIndex(_themeIndex)];
    return GestureDetector(
      onTap: () {
        final enabled = !_readingModeEnabled;
        setState(() => _readingModeEnabled = enabled);
        sl<Prefs>().saveMushafReadingModeEnabled(enabled);
        if (enabled) {
          _trackPageProgress(_currentPage);
          _startReadingTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic ? 'وضع القراءة مفعّل' : 'Reading Mode ON',
                style: const TextStyle(color: Colors.white),
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: EmeraldColors.emerald600,
            ),
          );
        } else {
          _stopReadingTimer();
          _pageCreditTimer?.cancel();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic ? 'وضع القراءة متوقف' : 'Reading Mode OFF',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      onLongPress: () {
        final isArabic = context.locale.languageCode == 'ar';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _readingModeEnabled
                  ? (isArabic
                        ? 'وضع القراءة: مفعّل — يتابع تقدمك'
                        : 'Reading Mode: ON — tracking your progress')
                  : (isArabic
                        ? 'وضع القراءة: متوقف'
                        : 'Reading Mode: OFF — tap to enable tracking'),
              style: const TextStyle(color: Colors.white),
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: _readingModeEnabled
                ? EmeraldColors.emerald600
                : Colors.blueGrey,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _readingModeEnabled
              ? EmeraldColors.emerald600
              : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: _readingModeEnabled
                ? EmeraldColors.emerald500
                : textColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: _readingModeEnabled
              ? [
                  BoxShadow(
                    color: EmeraldColors.emerald500.withValues(alpha: 0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Icon(
          _readingModeEnabled
              ? Icons.auto_stories_rounded
              : Icons.auto_stories_outlined,
          size: 18,
          color: _readingModeEnabled
              ? Colors.white
              : textColor.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  // ─────────────────────── View Mode Toggle ──────────────────────────────

  void _switchToSurahList() {
    // Determine which surah the current page belongs to
    int surah = _listSurahNumber;
    try {
      final pageRanges = local_quran.getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        surah = int.tryParse(first['surah'].toString()) ?? surah;
      }
    } catch (_) {}

    setState(() {
      _viewMode = _ViewMode.surahList;
      _listSurahNumber = surah;
    });
  }

  void _switchToMushafPage() {
    // Jump mushaf page to match the surah list's current surah
    try {
      final page = local_quran.getPageNumber(_listSurahNumber, 1);
      if (_pageController.hasClients) {
        _pageController.jumpToPage(page - 1);
      }
      _currentPage = page;
      _currentPageNotifier.value = page;
      _scheduleResumeSave();
    } catch (_) {}

    setState(() => _viewMode = _ViewMode.mushafPage);
  }

  // ═════════════════════════════ BUILD ════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final bgColor = mushafBackgroundColors[_themeIndex];
    final textColor = mushafPrimaryColors[_themeIndex];

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Collapsible top bar ────────────────────────────────────
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _uiVisible
                  ? _buildTopBar(bgColor, textColor)
                  : const SizedBox.shrink(),
            ),
            // ── Content ────────────────────────────────────────────────
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleUI,
                child: Screenshot(
                  controller: _screenshotController,
                  child: Container(
                    color: bgColor,
                    child: _viewMode == _ViewMode.mushafPage
                        ? _buildMushafPageView(bgColor, textColor)
                        : _buildSurahListView(bgColor, textColor),
                  ),
                ),
              ),
            ),
            // ── Audio player bar ───────────────────────────────────────
            if (_currentAudioSurah != null && _currentReciter != null)
              _buildAudioPlayerBar(bgColor, textColor),
            // ── Collapsible footer ─────────────────────────────────────
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _uiVisible
                  ? _buildFooterNav(bgColor, textColor)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────── Top Bar ───────────────────────────────────────

  Widget _buildTopBar(Color bgColor, Color textColor) {
    final isArabic = context.locale.languageCode == 'ar';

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
            child: _viewMode == _ViewMode.mushafPage
                ? ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, pageNum, _) => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _getCurrentPageInfo(),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                        Text(
                          'khatmah_page_label'.tr(
                            namedArgs: {
                              'current': localizeNumber(pageNum, context),
                            },
                          ),
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.6),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                      ],
                    ),
                  )
                : GestureDetector(
                    onTap: _showSurahPickerForListMode,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isArabic
                                  ? local_quran.getSurahNameArabic(
                                      _listSurahNumber,
                                    )
                                  : local_quran.getSurahNameEnglish(
                                      _listSurahNumber,
                                    ),
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                fontFamily: 'IBM Plex Sans Arabic',
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: textColor.withValues(alpha: 0.6),
                              size: 20,
                            ),
                          ],
                        ),
                        Text(
                          '${local_quran.getVerseCount(_listSurahNumber)} ${isArabic ? 'آيات' : 'verses'}',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.6),
                            fontSize: 12,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          _buildReadingModeToggle(),
          // View mode toggle
          IconButton(
            icon: Icon(
              _viewMode != _ViewMode.mushafPage
                  ? FlutterIslamicIcons.quran2
                  : FlutterIslamicIcons.quran,
              color: EmeraldColors.emerald600,
            ),
            onPressed: () {
              if (_viewMode == _ViewMode.mushafPage) {
                _switchToSurahList();
              } else {
                _switchToMushafPage();
              }
            },
            tooltip: _viewMode == _ViewMode.mushafPage
                ? (isArabic ? 'عرض السورة كقائمة' : 'Surah List View')
                : (isArabic ? 'عرض صفحة المصحف' : 'Mushaf Page View'),
          ),
          if (_viewMode == _ViewMode.mushafPage) ...[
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
                await prefs.setBool('mushaf_one_handed', _oneHandedModeEnabled);
              },
              tooltip: isArabic ? 'التصفح بيد واحدة' : 'One-handed mode',
            ),
          ],
          IconButton(
            icon: const Icon(
              Icons.palette_outlined,
              color: EmeraldColors.emerald600,
            ),
            onPressed: _showThemePicker,
            tooltip: 'Page Theme',
          ),
          _isSharing
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(
                        EmeraldColors.emerald600,
                      ),
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(
                    Icons.share_outlined,
                    color: EmeraldColors.emerald600,
                  ),
                  onPressed: _shareCurrentPage,
                  tooltip: 'Share',
                ),
        ],
      ),
    );
  }

  // ─────────────────────── Footer Nav ────────────────────────────────────

  Widget _buildFooterNav(Color bgColor, Color textColor) {
    if (_viewMode == _ViewMode.surahList) {
      // In surah list mode, show surah navigation arrows
      final isArabic = context.locale.languageCode == 'ar';
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: _listSurahNumber > 1
                  ? () => setState(() => _listSurahNumber--)
                  : null,
              icon: Icon(
                Icons.arrow_back_ios_rounded,
                size: 14,
                color: _listSurahNumber > 1
                    ? EmeraldColors.emerald600
                    : textColor.withValues(alpha: 0.3),
              ),
              label: Text(
                isArabic ? 'السابقة' : 'Previous',
                style: TextStyle(
                  color: _listSurahNumber > 1
                      ? EmeraldColors.emerald600
                      : textColor.withValues(alpha: 0.3),
                  fontSize: 12,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
            ),
            Text(
              '${isArabic ? 'سورة' : 'Surah'} $_listSurahNumber / 114',
              style: TextStyle(
                color: textColor.withValues(alpha: 0.6),
                fontSize: 12,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              ),
            ),
            TextButton.icon(
              onPressed: _listSurahNumber < 114
                  ? () => setState(() => _listSurahNumber++)
                  : null,
              icon: Text(
                isArabic ? 'التالية' : 'Next',
                style: TextStyle(
                  color: _listSurahNumber < 114
                      ? EmeraldColors.emerald600
                      : textColor.withValues(alpha: 0.3),
                  fontSize: 12,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
              label: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: _listSurahNumber < 114
                    ? EmeraldColors.emerald600
                    : textColor.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
      );
    }

    // Mushaf page mode — Juz & Hizb dropdowns
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
      child: ValueListenableBuilder<int>(
        valueListenable: _currentPageNotifier,
        builder: (context, _, child) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _getCurrentJuzNumber(),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF059669),
                  size: 16,
                ),
                isDense: true,
                dropdownColor: mushafBackgroundColors[_themeIndex],
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                style: TextStyle(
                  color: const Color(0xFF059669),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? 'IBM Plex Sans Arabic'
                      : null,
                ),
                onChanged: (int? newValue) {
                  if (newValue != null) _navigateToJuz(newValue);
                },
                items: List.generate(30, (index) => index + 1)
                    .map<DropdownMenuItem<int>>((int value) {
                      final isArabic = context.locale.languageCode == 'ar';
                      return DropdownMenuItem<int>(
                        value: value,
                        child: Text(juzLabel(value, isArabic)),
                      );
                    })
                    .toList(),
              ),
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _getCurrentHizbNumber(),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: mushafPrimaryColors[_themeIndex],
                  size: 16,
                ),
                isDense: true,
                dropdownColor: mushafBackgroundColors[_themeIndex],
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                style: TextStyle(
                  color: mushafPrimaryColors[_themeIndex].withValues(
                    alpha: 0.8,
                  ),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? 'IBM Plex Sans Arabic'
                      : null,
                ),
                onChanged: (int? newValue) {
                  if (newValue != null) _navigateToHizb(newValue);
                },
                items: List.generate(60, (index) => index + 1)
                    .map<DropdownMenuItem<int>>((int value) {
                      final isArabic = context.locale.languageCode == 'ar';
                      return DropdownMenuItem<int>(
                        value: value,
                        child: Text(hizbLabel(value, isArabic)),
                      );
                    })
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────── Mushaf Page View ──────────────────────────────

  Widget _buildMushafPageView(Color bgColor, Color textColor) {
    final pageView = PageView.builder(
      controller: _pageController,
      // physics: const BouncingScrollPhysics(),
      itemCount: local_quran.totalMushafPages,
      allowImplicitScrolling: true,
      onPageChanged: (index) {
        final pageNumber = index + 1;
        _currentPage = pageNumber;
        _currentPageNotifier.value = pageNumber;

        final newHizb = local_quran.getHizbNumber(pageNumber);
        if (newHizb != _lastHizb) {
          _lastHizb = newHizb;
          _showHizbTransition(newHizb);
        }

        if (_readingModeEnabled) _trackPageProgress(pageNumber);
        _scheduleResumeSave();
      },
      itemBuilder: (context, index) {
        final pageNumber = index + 1;
        return CachedQuranPage(child: _buildSinglePage(pageNumber));
      },
    );

    return Stack(
      children: [
        pageView,
        if (_oneHandedModeEnabled)
          Positioned.fill(
            child: OneHandedNavigationOverlay(
              controller: _pageController,
              onPageTapped: _toggleUI,
            ),
          ),
      ],
    );
  }

  Widget _buildSinglePage(int pageNumber) {
    final bookmarkSet = <String>{};
    for (final entry in _bookmarkedAyahs.entries) {
      final surahNum = int.tryParse(entry.key);
      if (surahNum == null) continue;
      for (final ayahNum in entry.value) {
        bookmarkSet.add('$surahNum:$ayahNum');
      }
    }

    return QuranPageView(
      pageNumber: pageNumber,
      themeIndex: _themeIndex,
      highlightSurah: _highlightSurah,
      highlightAyah: _highlightAyah,
      bookmarkedAyahs: bookmarkSet.isEmpty ? null : bookmarkSet,
      onVerseLongPress: _showAyahActionsSheet,
    );
  }


  void _updateState(VoidCallback fn) => setState(fn);
}
