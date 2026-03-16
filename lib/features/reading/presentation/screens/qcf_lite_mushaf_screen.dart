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
import 'package:furqan/features/quran_renderer/presentation/widgets/quran_page_view.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/hizb_indicator.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/basmala_widget.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/surah_header_widget.dart'
    as app_widgets;
import 'package:furqan/features/quran_renderer/presentation/widgets/verse_frame_widget.dart';

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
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
import 'package:furqan/features/reading/presentation/widgets/reciter_selection_sheet.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/features/reading/presentation/widgets/similarity_match_sheet.dart';
import 'package:furqan/features/reading/presentation/widgets/unified_tafsir_dialog.dart';

/// Reading view mode: full 604-page Mushaf or per-surah scrollable list.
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

  const QcfLiteMushafScreen({
    super.key,
    required this.initialSurahNumber,
    this.initialAyahNumber,
  });

  @override
  State<QcfLiteMushafScreen> createState() => _QcfLiteMushafScreenState();
}

class _QcfLiteMushafScreenState extends State<QcfLiteMushafScreen>
    with SingleTickerProviderStateMixin {
  // ── View mode ──────────────────────────────────────────────────────────
  _ViewMode _viewMode = _ViewMode.mushafPage;
  int _listSurahNumber = 1;

  // ── Page controller (Mushaf mode) ──────────────────────────────────────
  late int _currentPage;
  late ValueNotifier<int> _currentPageNotifier;
  late PageController _pageController;
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;
  final Set<int> _trackedPages = {};
  bool _readingModeEnabled = false;
  Timer? _readingTimer;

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
    WakelockPlus.enable();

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

    // Resolve initial page from surah + ayah
    final ayah = widget.initialAyahNumber ?? 1;
    int initialPage;
    try {
      initialPage = local_quran.getPageNumber(widget.initialSurahNumber, ayah);
    } catch (_) {
      try {
        initialPage = local_quran.getPageNumber(widget.initialSurahNumber, 1);
      } catch (_) {
        initialPage = 1;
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
      if (_readingModeEnabled) _trackPageProgress(_currentPage);
    });
  }

  @override
  void dispose() {
    WakelockPlus.disable();

    // Save progress
    try {
      final pageRanges = local_quran.getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        final surah = int.tryParse(first['surah'].toString());
        final ayah = int.tryParse(first['start'].toString());
        if (surah != null && ayah != null) {
          sl<ResumeJourneyService>().saveQcfProgress(surah, ayah);
        }
      }
    } catch (_) {}

    _readingTimer?.cancel();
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
    final saved = prefs.getInt('mushaf_theme_index') ?? 0;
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
    await prefs.setInt('mushaf_theme_index', clamped);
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

  void _trackPageProgress(int pageNumber) {
    if (!_readingModeEnabled) return;
    if (_trackedPages.contains(pageNumber)) return;
    _trackedPages.add(pageNumber);

    try {
      final pageRanges = local_quran.getPageData(pageNumber);
      if (pageRanges.isEmpty) return;

      final List<ReadAyahPayload> payloads = [];

      for (final range in pageRanges) {
        final r = range as Map;
        final surah = int.tryParse(r['surah'].toString());
        final start = int.tryParse(r['start'].toString());
        final end = int.tryParse(r['end'].toString());
        if (surah == null || start == null || end == null) continue;

        for (int verse = start; verse <= end; verse++) {
          payloads.add(
            ReadAyahPayload(surahId: surah, ayahId: verse, lettersCount: 50),
          );
        }

        try {
          final totalVerses = local_quran.getVerseCount(surah);
          if (end >= totalVerses && mounted) {
            context.read<UserProgressCubit>().finishSurah(surahId: surah);
          }
        } catch (_) {}
      }

      if (payloads.isNotEmpty && mounted) {
        context.read<UserProgressCubit>().readAyahs(payloads);
      }
    } catch (e) {
      dev.log('Error tracking page $pageNumber: $e');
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
    _trackPageProgress(targetPage);
  }

  void _navigateToHizb(int hizb) {
    if (hizb < 1 || hizb > 60) return;
    int targetPage = (hizb - 1) * 10 + 2;
    if (hizb == 1) targetPage = 1;

    if (_pageController.hasClients) _pageController.jumpToPage(targetPage - 1);
    setState(() => _currentPage = targetPage);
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

  List<_HighlightVerse> _buildHighlights() {
    final highlights = <_HighlightVerse>[];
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
        _HighlightVerse(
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
        _HighlightVerse(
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
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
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
                context.locale.languageCode == 'ar'
                    ? 'لون الصفحة'
                    : 'Page Theme',
                style: Theme.of(context).textTheme.titleMedium,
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
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey.shade300,
                            width: isSelected ? 3 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Theme.of(context).colorScheme.primary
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

  void _showAyahActionsSheet(int surahNumber, int verseNumber) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    String arabicText;
    try {
      arabicText = local_quran.getVerse(surahNumber, verseNumber);
    } catch (_) {
      arabicText = '';
    }

    String surahName;
    try {
      surahName = isArabic
          ? local_quran.getSurahNameArabic(surahNumber)
          : local_quran.getSurahNameEnglish(surahNumber);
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
                      icon: Icons.headphones_outlined,
                      label: 'mushaf_listen'.tr(),
                      isDark: isDark,
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        final reciter = await getOrSelectReciter(context);
                        if (reciter != null && mounted) {
                          _playAyahWithReciter(
                            surahNumber,
                            verseNumber,
                            reciter,
                          );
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
                    const SizedBox(height: 12),

                    // Transliteration
                    _buildActionButton(
                      icon: Icons.abc_rounded,
                      label: 'reading_transliteration'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTransliterationSheet(
                          surahNumber,
                          verseNumber,
                          arabicText,
                          surahName,
                        );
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

  // ─────────────────────── Translation Sheet ─────────────────────────────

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

  // ─────────────────────── Transliteration Sheet ─────────────────────────

  void _showTransliterationSheet(
    int surahNumber,
    int verseNumber,
    String arabicText,
    String surahName,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);

    final transliterationFuture = sl<ReadingRepo>().getTransliteration(
      surahNumber,
      verseNumber,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => FutureBuilder<String?>(
        future: transliterationFuture,
        builder: (context, snapshot) {
          final transliteration = snapshot.data;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(responsive.radius(24)),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: EdgeInsets.symmetric(
                          vertical: responsive.isLandscape ? 8 : 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: responsive.isLandscape ? 8 : 12,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'reading_transliteration'.tr(),
                              style: TextStyle(
                                fontSize: responsive.isLandscape ? 16 : 18,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: responsive.isLandscape ? 4 : 8),
                            Text(
                              '$surahName - ${isArabic ? 'آية' : 'Verse'} $verseNumber',
                              style: TextStyle(
                                fontSize: responsive.isLandscape ? 12 : 14,
                                color: const Color(0xFF059669),
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: responsive.isLandscape ? 12 : 20),
                            if (snapshot.connectionState ==
                                ConnectionState.waiting)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (transliteration != null)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF059669,
                                  ).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF059669,
                                    ).withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  transliteration,
                                  style: TextStyle(
                                    fontSize: responsive.isLandscape ? 14 : 16,
                                    height: 1.6,
                                    fontStyle: FontStyle.italic,
                                    color: isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[800],
                                    fontFamily: 'Outfit',
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              )
                            else
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    'error_no_data'.tr(),
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(responsive.isLandscape ? 12 : 16),
                      child: TextButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: Text('common_cancel'.tr()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────── Tafsir ────────────────────────────────────────

  void _showTafsirSheet(int surahNumber, int verseNumber, String surahName) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String arabicText;
    try {
      arabicText = local_quran.getVerse(surahNumber, verseNumber);
    } catch (_) {
      arabicText = '';
    }

    String surahNameArabic;
    String surahNameEnglish;
    try {
      surahNameArabic = local_quran.getSurahNameArabic(surahNumber);
      surahNameEnglish = local_quran.getSurahNameEnglish(surahNumber);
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

  // ─────────────────────── Share Ayah ────────────────────────────────────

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
          ayah?.surahNameArabic ?? local_quran.getSurahNameArabic(surahNumber);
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
                        SwitchListTile(
                          value: includeTafsir,
                          onChanged: (val) =>
                              setState(() => includeTafsir = val),
                          title: Text(
                            'mushaf_translation'.tr(),
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 14,
                            ),
                          ),
                          activeThumbColor: const Color(0xFF059669),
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
                              await _shareAyahAsCard(
                                repaintBoundaryKey: repaintBoundaryKey,
                                surahNumber: surahNumber,
                                verseNumber: verseNumber,
                                surahName: surahName,
                              );
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                            },
                            icon: const Icon(Icons.share, size: 20),
                            label: Text(
                              'mushaf_share_as_card'.tr(),
                              style: const TextStyle(
                                fontFamily: 'IBM Plex Sans Arabic',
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

  Future<void> _shareAyahAsCard({
    required GlobalKey repaintBoundaryKey,
    required int surahNumber,
    required int verseNumber,
    required String surahName,
  }) async {
    try {
      final boundary =
          repaintBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return;

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'verse_${surahNumber}_${verseNumber}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Ayah $verseNumber from Surah $surahName',
          subject: 'Quran Verse - FurQan App',
        ),
      );
    } catch (e) {
      dev.log('Share error: $e');
    }
  }

  // ─────────────────────── Similarities Sheet ────────────────────────────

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

  Widget _buildReadingModeToggle() {
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = mushafPrimaryColors[clampThemeIndex(_themeIndex)];
    return GestureDetector(
      onTap: () {
        setState(() => _readingModeEnabled = !_readingModeEnabled);
        if (_readingModeEnabled) {
          _trackPageProgress(_currentPage);
          _readingTimer?.cancel();
          _readingTimer = Timer.periodic(const Duration(seconds: 10), (_) {
            if (mounted && _readingModeEnabled) {
              context.read<UserProgressCubit>().recordReadingTime(
                minutes: 10 / 60.0,
              );
            }
          });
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
          _readingTimer?.cancel();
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
    } catch (_) {}

    setState(() => _viewMode = _ViewMode.mushafPage);
  }

  // ─────────────────────── Surah List Navigation ─────────────────────────

  void _showSurahPickerForListMode() {
    final isArabic = context.locale.languageCode == 'ar';
    final bgColor = mushafBackgroundColors[_themeIndex];
    final textColor = mushafPrimaryColors[_themeIndex];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          height: MediaQuery.of(sheetContext).size.height * 0.7,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                isArabic ? 'اختر سورة' : 'Select Surah',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: 114,
                  itemBuilder: (_, index) {
                    final surahNum = index + 1;
                    final isSelected = surahNum == _listSurahNumber;
                    return ListTile(
                      selected: isSelected,
                      selectedTileColor: EmeraldColors.emerald600.withValues(
                        alpha: 0.15,
                      ),
                      leading: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? EmeraldColors.emerald600
                              : textColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$surahNum',
                          style: TextStyle(
                            color: isSelected ? Colors.white : textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      title: Text(
                        isArabic
                            ? local_quran.getSurahNameArabic(surahNum)
                            : local_quran.getSurahNameEnglish(surahNum),
                        style: TextStyle(
                          color: textColor,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        ),
                      ),
                      subtitle: Text(
                        '${local_quran.getVerseCount(surahNum)} ${isArabic ? 'آيات' : 'verses'}',
                        style: TextStyle(
                          color: textColor.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: EmeraldColors.emerald600,
                            )
                          : null,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        setState(() => _listSurahNumber = surahNum);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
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
              _viewMode == _ViewMode.mushafPage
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
      },
      itemBuilder: (context, index) {
        final pageNumber = index + 1;
        return _CachedQuranPage(child: _buildSinglePage(pageNumber));
      },
    );

    return Stack(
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

  // ─────────────────────── Surah List View ───────────────────────────────

  Widget _buildSurahListView(Color bgColor, Color textColor) {
    final highlights = _buildHighlights();
    final ayahStyle = TextStyle(
      fontSize: 26,
      fontFamily: 'UthmanicHafs1',
      color: textColor,
      height: 1.8,
    );
    final highlightColor = mushafHighlightColors[clampThemeIndex(_themeIndex)];
    final isArabic = context.locale.languageCode == 'ar';
    final verseCount = local_quran.getVerseCount(_listSurahNumber);
    // +1 for the header/basmallah at index 0
    final itemCount = verseCount + 1;
    final initialIndex =
        widget.initialAyahNumber != null &&
            _listSurahNumber == widget.initialSurahNumber
        ? widget.initialAyahNumber!
        : 0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ScrollablePositionedList.builder(
        itemScrollController: _itemScrollController,
        initialScrollIndex: initialIndex,
        physics: const BouncingScrollPhysics(),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index == 0) {
            // Header: surah header + basmallah (except At-Tawbah = 9)
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: app_widgets.SurahHeaderWidget(
                    surahNumber: _listSurahNumber,
                    themeIndex: _themeIndex,
                    quranFontFamily: 'IBM Plex Sans Arabic',
                  ),
                ),
                if (_listSurahNumber != 9)
                  BasmalaWidget(
                    themeIndex: _themeIndex,
                    horizontalPadding: 12,
                    fontFamily: 'IBM Plex Sans Arabic',
                  ),
              ],
            );
          }
          final verseNumber = index; // 1-based
          final isHighlighted = highlights.any(
            (h) => h.surah == _listSurahNumber && h.verseNumber == verseNumber,
          );
          final color = isHighlighted
              ? highlights
                    .firstWhere(
                      (h) =>
                          h.surah == _listSurahNumber &&
                          h.verseNumber == verseNumber,
                    )
                    .color
              : highlightColor;
          final arabicText = local_quran.getVerse(
            _listSurahNumber,
            verseNumber,
          );
          final surahName = isArabic
              ? local_quran.getSurahNameArabic(_listSurahNumber)
              : local_quran.getSurahNameEnglish(_listSurahNumber);
          final isBookmarked = _isAyahBookmarked(_listSurahNumber, verseNumber);

          return GestureDetector(
            onLongPressStart: (details) =>
                _onVerseLongPress(_listSurahNumber, verseNumber, details),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: isBookmarked
                    ? LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          const Color(0xFFF59E0B).withValues(alpha: 0.18),
                          bgColor,
                        ],
                      )
                    : null,
                color: isBookmarked
                    ? null
                    : (isHighlighted ? color.withValues(alpha: 0.18) : bgColor),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isBookmarked
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.75)
                      : textColor.withValues(alpha: 0.15),
                  width: isBookmarked ? 1.4 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isBookmarked
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.12)
                        : Colors.black.withValues(alpha: 0.04),
                    blurRadius: isBookmarked ? 8 : 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Header row: verse badge + bookmark ───────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0x1F059669),
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                          child: Text(
                            isArabic
                                ? 'الآية ${localizeNumber(verseNumber, context)}'
                                : 'Ayah ${localizeNumber(verseNumber, context)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: EmeraldColors.emerald600,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (isBookmarked)
                          const Icon(
                            Icons.bookmark_rounded,
                            color: EmeraldColors.emerald600,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                  // ── Verse text ────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: arabicText, style: ayahStyle),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 6,
                              ),
                              child: VerseFrameWidget(
                                verseNumber: verseNumber,
                                color: isBookmarked
                                    ? const Color(0xFFB45309)
                                    : textColor,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // ── Divider ───────────────────────────────────────────────
                  Divider(
                    height: 1,
                    thickness: 0.5,
                    color: textColor.withValues(alpha: 0.1),
                  ),
                  // ── Inline action buttons ─────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Bookmark
                        _TileIconBtn(
                          icon: isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBookmarked
                              ? EmeraldColors.emerald600
                              : textColor.withValues(alpha: 0.6),
                          tooltip: isBookmarked
                              ? 'mushaf_bookmarked'.tr()
                              : 'mushaf_bookmark'.tr(),
                          onTap: () =>
                              _toggleBookmark(_listSurahNumber, verseNumber),
                        ),
                        // Listen
                        _TileIconBtn(
                          icon: Icons.headphones_outlined,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'mushaf_listen'.tr(),
                          onTap: () async {
                            final reciter = await getOrSelectReciter(context);
                            if (reciter != null && mounted) {
                              _playAyahWithReciter(
                                _listSurahNumber,
                                verseNumber,
                                reciter,
                              );
                            }
                          },
                        ),
                        // Translate
                        _TileIconBtn(
                          icon: Icons.translate_rounded,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'mushaf_translation'.tr(),
                          onTap: () => _showTranslationSheet(
                            _listSurahNumber,
                            verseNumber,
                            arabicText,
                            surahName,
                          ),
                        ),
                        // Tafsir
                        _TileIconBtn(
                          icon: Icons.auto_stories_rounded,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'reading_tafsir'.tr(),
                          onTap: () => _showTafsirSheet(
                            _listSurahNumber,
                            verseNumber,
                            surahName,
                          ),
                        ),
                        // Share
                        _TileIconBtn(
                          icon: Icons.share_rounded,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'mushaf_share'.tr(),
                          onTap: () => _showShareSheet(
                            _listSurahNumber,
                            verseNumber,
                            arabicText,
                            surahName,
                          ),
                        ),
                        // Copy
                        _TileIconBtn(
                          icon: Icons.copy_rounded,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'mushaf_copy'.tr(),
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: arabicText));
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
                        // Similarities
                        _TileIconBtn(
                          icon: Icons.manage_search_rounded,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'mushaf_find_similarities'.tr(),
                          onTap: () => _showSimilaritiesSheet(
                            _listSurahNumber,
                            verseNumber,
                          ),
                        ),
                        // Transliteration
                        _TileIconBtn(
                          icon: Icons.abc_rounded,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'reading_transliteration'.tr(),
                          onTap: () => _showTransliterationSheet(
                            _listSurahNumber,
                            verseNumber,
                            arabicText,
                            surahName,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────── Audio Player Bar ──────────────────────────────

  Widget _buildAudioPlayerBar(Color bgColor, Color textColor) {
    final isArabic = context.locale.languageCode == 'ar';
    final reciter = _currentReciter;
    final surah = _currentAudioSurah;
    final ayah = _currentAudioAyah;
    if (reciter == null || surah == null || ayah == null) {
      return const SizedBox.shrink();
    }

    final reciterName = isArabic ? reciter.nameAr : reciter.nameEn;
    final surahName = isArabic
        ? local_quran.getSurahNameArabic(surah)
        : local_quran.getSurahNameEnglish(surah);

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
              _isAudioPlaying
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_fill,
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
            icon: Icon(
              Icons.close_rounded,
              color: textColor.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════ One-Handed UX Components ════════════════════════════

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

// ════════════════════ Tile Action Icon Button ════════════════════════════

class _TileIconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _TileIconBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

// ════════════════════ Cached Quran Page ══════════════════════════════════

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

// ════════════════════ Highlight Verse Model ═══════════════════════════════

/// Lightweight model replacing qcf_quran_lite's HighlightVerse.
class _HighlightVerse {
  final int surah;
  final int verseNumber;
  final int page;
  final Color color;

  const _HighlightVerse({
    required this.surah,
    required this.verseNumber,
    required this.page,
    required this.color,
  });
}
