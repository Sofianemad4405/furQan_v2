import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/features/reading/presentation/widgets/similarity_match_sheet.dart';
import 'package:furqan/features/reading/presentation/widgets/unified_tafsir_dialog.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/services/resume_journey_service.dart';

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_surah.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_state.dart';
import 'package:furqan/features/reading/presentation/widgets/mushaf_surah_header.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/services/reading_session_service.dart';
import 'package:furqan/core/services/reading_session_mixin.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/presentation/widgets/reciter_selection_sheet.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';
import 'package:just_audio/just_audio.dart';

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
    with ReadingSessionMixin, SingleTickerProviderStateMixin {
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

  // Bookmarked ayahs tracking
  Map<String, List<int>> _bookmarkedAyahs = {};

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
  AudioPlayer? _ayahAudioPlayer;
  StreamSubscription? _playerStateSubscription;
  StreamSubscription<bool>? _playingStreamSubscription;
  LocalReciterInfo? _currentReciter;
  int? _currentAudioSurah;
  int? _currentAudioAyah;
  bool _isAudioPlaying = false;

  @override
  void initState() {
    super.initState();
    _userProgressCubit = context.read<UserProgressCubit>();
    _ayahAudioPlayer = AudioPlayer();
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
    _loadBookmarkedAyahs();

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
    _playerStateSubscription?.cancel();
    _playingStreamSubscription?.cancel();
    _ayahAudioPlayer?.stop();
    _ayahAudioPlayer?.dispose();
    _bookmarkOverlay?.remove();
    endReadingSession();
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarkedAyahs() async {
    final likedAyahsDataSource = sl<LikedAyahsDataSource>();
    final bookmarks = await likedAyahsDataSource.getLikedAyahs();
    if (mounted) {
      setState(() {
        _bookmarkedAyahs = bookmarks;
      });
    }
  }

  bool _isAyahBookmarked(int surahNumber, int ayahNumber) {
    // Check both plain and padded format since bookmarks may be stored either way
    final plainKey = surahNumber.toString();
    final paddedKey = surahNumber.toString().padLeft(3, '0');

    return (_bookmarkedAyahs[plainKey]?.contains(ayahNumber) ?? false) ||
        (_bookmarkedAyahs[paddedKey]?.contains(ayahNumber) ?? false);
  }

  Future<void> _toggleBookmark(MushafTextAyah ayah) async {
    final likedAyahsDataSource = sl<LikedAyahsDataSource>();
    final wasBookmarked = _isAyahBookmarked(ayah.surahNumber, ayah.ayahNumber);

    // Use the same key format as existing bookmarks (check padded first, then plain)
    final paddedKey = ayah.surahNumber.toString().padLeft(3, '0');
    final plainKey = ayah.surahNumber.toString();
    final surahKey = _bookmarkedAyahs.containsKey(paddedKey)
        ? paddedKey
        : plainKey;

    await likedAyahsDataSource.toggleAyahLike(
      surahIndex: surahKey,
      verseNumber: ayah.ayahNumber,
    );

    // Reload bookmarks
    await _loadBookmarkedAyahs();

    // Show animation if bookmarking (not unbookmarking)
    if (!wasBookmarked && mounted) {
      _showBookmarkAnimation();
    }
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

  Future<void> _playAyahWithReciter(
    int surahNumber,
    int ayahNumber,
    LocalReciterInfo reciter,
  ) async {
    try {
      await context.read<AudioCubit>().stop();
      await _ayahAudioPlayer?.stop();

      final recitationDataSource = sl<RecitationLocalDataSource>();
      final audioInfo = await recitationDataSource.getVerseAudioInfo(
        reciterId: reciter.id,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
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
        _currentReciter = reciter;
        _currentAudioSurah = surahNumber;
        _currentAudioAyah = ayahNumber;
        _isAudioPlaying = true;
      });

      context.read<MushafTextCubit>().setHighlight(ayahNumber);

      await _ayahAudioPlayer?.setUrl(audioInfo.audioUrl);
      await _ayahAudioPlayer?.play();

      _playerStateSubscription?.cancel();
      _playerStateSubscription = _ayahAudioPlayer?.playerStateStream.listen((
        state,
      ) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) {
            setState(() {
              _isAudioPlaying = false;
            });
            context.read<MushafTextCubit>().clearHighlight();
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
      if (mounted) {
        setState(() {
          _isAudioPlaying = false;
        });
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
    });
    context.read<MushafTextCubit>().clearHighlight();
  }

  Widget _buildAudioPlayerBar(bool isDark) {
    final isArabic = context.locale.languageCode == 'ar';
    final reciter = _currentReciter;
    final surah = _currentAudioSurah;
    final ayah = _currentAudioAyah;
    if (reciter == null || surah == null || ayah == null) {
      return const SizedBox.shrink();
    }

    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final bgColor = isDark ? const Color(0xFF162032) : const Color(0xFFF8F3E8);
    final reciterName = isArabic ? reciter.nameAr : reciter.nameEn;
    final surahName = isArabic
        ? getSurahNameArabic(surah)
        : getSurahNameEnglish(surah);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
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
                  '$surahName - ${'reading_ayah'.tr()} ${localizeNumber(ayah, context)}',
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

  /// Share the current page as an image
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
                  if (_currentAudioSurah != null && _currentReciter != null)
                    _buildAudioPlayerBar(isDark),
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

    final allPages = _splitIntoPages(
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
    // This will cause the _PageContent to rebuild and scroll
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
              _AyahSelectableText(
                surah: surah,
                ayahs: surah.ayahs,
                isDark: isDark,
                fontSize: state.fontSize,
                selectedAyah: state.selectedAyah,
                onAyahSelected: (ayah) {
                  context.read<MushafTextCubit>().selectAyah(ayah);
                },
                isAyahBookmarked: _isAyahBookmarked,
                onToggleBookmark: _toggleBookmark,
                onListenAyah: (ayah) async {
                  final reciter = await getOrSelectReciter(context);
                  if (reciter != null && mounted) {
                    await _playAyahWithReciter(
                      ayah.surahNumber,
                      ayah.ayahNumber,
                      reciter,
                    );
                  }
                },
                scrollController: _scrollController,
              ),
              const SizedBox(height: 32),
              _SinglePageCompletionButton(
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
    final List<List<MushafTextAyah>> allPages = _splitIntoPages(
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
                  child: _PageIndicator(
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
                child: _PageContent(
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
                    // Action sheet will be shown from _PageContent
                  },
                  isAyahBookmarked: _isAyahBookmarked,
                  onToggleBookmark: _toggleBookmark,
                  onListenAyah: (ayah) async {
                    final reciter = await getOrSelectReciter(context);
                    if (reciter != null && mounted) {
                      await _playAyahWithReciter(
                        ayah.surahNumber,
                        ayah.ayahNumber,
                        reciter,
                      );
                    }
                  },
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

  /// Splits ayahs into pages based on screen size, font size, and landscape mode.
  /// Uses an estimated character count that accounts for text rendering dimensions.
  /// AGGRESSIVE: Pack as much text as possible - SingleChildScrollView handles overflow.
  List<List<MushafTextAyah>> _splitIntoPages(
    List<MushafTextAyah> ayahs,
    bool isLandscape,
    double fontSize,
    double screenHeight,
    double screenWidth,
  ) {
    final List<List<MushafTextAyah>> pages = [];
    List<MushafTextAyah> currentPage = [];
    int currentLength = 0;

    // Calculate available height - use almost full screen
    // Subtract only: status bar (~24) + minimal app bar (~48) + page indicator (~24)
    final baseAvailableHeight = screenHeight - 70;

    // First page overhead: SurahHeader (~80) + Basmala (~50) + small spacing
    // But we have Expanded + SingleChildScrollView, so be aggressive
    const firstPageOverhead = 100.0;

    // Calculate available width - minimal padding only
    final availableWidth = isLandscape
        ? (screenWidth / 2) -
              24 // Half width minus minimal padding
        : screenWidth - 24; // Full width minus minimal padding

    // Line height: Arabic uses ~1.4x for tight packing with Amiri font
    final lineHeight = fontSize * 1.35;

    // Arabic characters in Amiri are ~0.35x font size (narrower than Latin)
    // Connected script means many narrow characters
    final charsPerLine = (availableWidth / (fontSize * 0.32)).floor();

    // Calculate max chars per page - add 20% buffer since we scroll anyway
    int getMaxCharsForPage(bool isFirst) {
      final availableHeight = isFirst
          ? baseAvailableHeight - firstPageOverhead
          : baseAvailableHeight;
      final linesPerPage = (availableHeight / lineHeight).floor();
      // Add 25% extra capacity - we have SingleChildScrollView for overflow
      return ((charsPerLine * linesPerPage) * 1.25).floor();
    }

    var maxCharsPerPage = getMaxCharsForPage(true);

    for (final ayah in ayahs) {
      // Ayah number separator is minimal (~2 chars with ۝ marker)
      final ayahLength = ayah.arabicText.length + 2;

      if (currentLength + ayahLength > maxCharsPerPage &&
          currentPage.isNotEmpty) {
        pages.add(currentPage);
        currentPage = [];
        currentLength = 0;
        maxCharsPerPage = getMaxCharsForPage(false);
      }
      currentPage.add(ayah);
      currentLength += ayahLength;
    }
    if (currentPage.isNotEmpty) pages.add(currentPage);
    return pages.isEmpty ? [[]] : pages;
  }
}

// --- WIDGETS ---

class _PageIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool isDark;
  final bool isLandscape;

  const _PageIndicator({
    required this.currentPage,
    required this.totalPages,
    required this.isDark,
    required this.isLandscape,
  });

  @override
  Widget build(BuildContext context) {
    String text;
    if (isLandscape) {
      // Show "1-2 / 10" style
      final p1 = currentPage + 1;
      final p2 = p1 + 1;
      final p2Str = p2 > totalPages ? '' : '-$p2';
      text = '$p1$p2Str / $totalPages';
    } else {
      text = '${currentPage + 1} / $totalPages';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.localizedDigits(context),
        textDirection: ui.TextDirection.ltr,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.white70 : Colors.black54,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Completion button shown for single-page surahs
class _SinglePageCompletionButton extends StatelessWidget {
  final bool isDark;
  final VoidCallback onComplete;

  const _SinglePageCompletionButton({
    required this.isDark,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: onComplete,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF059669), Color(0xFF10B981)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF059669).withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'reading_completed'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageContent extends StatefulWidget {
  final MushafTextSurah surah;
  final List<MushafTextAyah> ayahs;
  final bool isDark;
  final double fontSize;
  final int pageNumber;
  final bool isFirstPage;
  final bool isLastPage;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;
  final bool Function(int surahNumber, int ayahNumber) isAyahBookmarked;
  final Future<void> Function(MushafTextAyah ayah) onToggleBookmark;
  final Future<void> Function(MushafTextAyah ayah) onListenAyah;
  final VoidCallback onCompleteSurah;

  const _PageContent({
    required this.surah,
    required this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.pageNumber,
    required this.isFirstPage,
    required this.isLastPage,
    required this.selectedAyah,
    required this.onAyahSelected,
    required this.isAyahBookmarked,
    required this.onToggleBookmark,
    required this.onListenAyah,
    required this.onCompleteSurah,
  });

  @override
  State<_PageContent> createState() => _PageContentState();
}

class _PageContentState extends State<_PageContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark
            ? const Color(0xFF0F1420)
            : const Color(0xFFFAF8F3),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: widget.isDark
              ? const Color(0xFF1E293B)
              : const Color(0xFFE8E4DB),
          width: 0.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              // If font size is default (24.0) or smaller, disable scrolling
              //physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  if (widget.isFirstPage) ...[
                    if (widget.surah.surahNumber != 9 &&
                        widget.surah.surahNumber != 1)
                      MushafBasmala(
                        isDark: widget.isDark,
                        fontSize: widget.fontSize,
                      ),
                    const SizedBox(height: 12),
                  ],
                  _AyahSelectableText(
                    surah: widget.surah,
                    ayahs: widget.ayahs,
                    isDark: widget.isDark,
                    fontSize: widget.fontSize,
                    selectedAyah: widget.selectedAyah,
                    onAyahSelected: widget.onAyahSelected,
                    isAyahBookmarked: widget.isAyahBookmarked,
                    onToggleBookmark: widget.onToggleBookmark,
                    onListenAyah: widget.onListenAyah,
                    scrollController: _scrollController,
                  ),
                  if (widget.isLastPage) ...[
                    const SizedBox(height: 32),
                    _SinglePageCompletionButton(
                      isDark: widget.isDark,
                      onComplete: widget.onCompleteSurah,
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AyahSelectableText extends StatefulWidget {
  final MushafTextSurah surah;
  final List<MushafTextAyah>? ayahs;
  final bool isDark;
  final double fontSize;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;
  final bool Function(int surahNumber, int ayahNumber) isAyahBookmarked;
  final Future<void> Function(MushafTextAyah ayah) onToggleBookmark;
  final Future<void> Function(MushafTextAyah ayah) onListenAyah;
  final ScrollController scrollController;

  const _AyahSelectableText({
    required this.surah,
    this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.selectedAyah,
    required this.onAyahSelected,
    required this.isAyahBookmarked,
    required this.onToggleBookmark,
    required this.onListenAyah,
    required this.scrollController,
  });

  List<MushafTextAyah> get displayAyahs => ayahs ?? surah.ayahs;

  @override
  State<_AyahSelectableText> createState() => _AyahSelectableTextState();
}

class _AyahSelectableTextState extends State<_AyahSelectableText> {
  int? _temporaryHighlightAyah;
  Timer? _highlightTimer;
  bool _isAudioHighlight = false; // Track if highlight is from audio playback

  @override
  void initState() {
    super.initState();
    _checkHighlight();
  }

  @override
  void didUpdateWidget(covariant _AyahSelectableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedAyah != oldWidget.selectedAyah) {
      _checkHighlight();
    }
  }

  void _checkHighlight() {
    final cubit = context.read<MushafTextCubit>();
    final highlightNum = cubit.state.highlightedAyahNumber;

    if (highlightNum != null) {
      setState(() {
        _temporaryHighlightAyah = highlightNum;
      });

      // Auto-scroll to the highlighted ayah
      _scrollToHighlightedAyah(highlightNum);

      // Only auto-clear if not from audio playback (audio clears on completion)
      if (!_isAudioHighlight) {
        _highlightTimer?.cancel();
        _highlightTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _temporaryHighlightAyah = null;
            });
            cubit.clearHighlight();
          }
        });
      }
    } else {
      // Highlight was cleared externally (audio finished)
      setState(() {
        _temporaryHighlightAyah = null;
        _isAudioHighlight = false;
      });
    }
  }

  /// Scrolls to make the highlighted ayah visible
  void _scrollToHighlightedAyah(int ayahNumber) {
    // Find the index of the ayah in the current page
    final ayahIndex = widget.displayAyahs.indexWhere(
      (ayah) => ayah.ayahNumber == ayahNumber,
    );

    if (ayahIndex == -1) {
      // Ayah not on this page
      return;
    }

    // Wait for the widget to build, then scroll
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scrollController.hasClients) return;

      // Estimate scroll position based on ayah index
      // Each ayah takes approximately (fontSize * 2.0 line height) * estimated lines
      final estimatedLinesPerAyah = 2.5; // Average lines per ayah
      final lineHeight = widget.fontSize * 2.0; // From TextStyle height: 2.0
      final estimatedOffset = ayahIndex * estimatedLinesPerAyah * lineHeight;

      // Get the scroll controller's max scroll extent
      final maxScroll = widget.scrollController.position.maxScrollExtent;
      final viewportHeight = widget.scrollController.position.viewportDimension;

      // Calculate target offset (scroll to center the ayah if possible)
      final targetOffset = (estimatedOffset - viewportHeight / 3).clamp(
        0.0,
        maxScroll,
      );

      // Animate to the target position
      widget.scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );

      dev.log(
        '🕌 Auto-scrolled to ayah $ayahNumber at estimated offset $targetOffset',
      );
    });
  }

  /// Set highlight from audio playback (won't auto-clear)
  void setAudioHighlight(int ayahNumber) {
    _highlightTimer?.cancel();
    setState(() {
      _temporaryHighlightAyah = ayahNumber;
      _isAudioHighlight = true;
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MushafTextCubit, MushafTextState>(
      listenWhen: (prev, curr) =>
          prev.highlightedAyahNumber != curr.highlightedAyahNumber,
      listener: (context, state) {
        _checkHighlight();
      },
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final textSpans = <InlineSpan>[];

    for (final ayah in widget.displayAyahs) {
      textSpans.add(
        TextSpan(
          text: ayah.arabicText,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: widget.fontSize,
            height: 2.0,
            color: widget.isDark ? Colors.white : Colors.black87,
            backgroundColor: widget.selectedAyah?.ayahNumber == ayah.ayahNumber
                ? const Color(0xFF059669).withValues(alpha: 0.2)
                : (_temporaryHighlightAyah == ayah.ayahNumber
                      ? const Color(0xFF10B981).withValues(alpha: 0.4)
                      : null),
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              widget.onAyahSelected(ayah);
              _showAyahActionsSheet(ayah);
            },
        ),
      );

      textSpans.add(
        TextSpan(
          text: ' ${ayah.ayahSeparator} ',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: widget.fontSize * 0.85,
            color: widget.isDark
                ? const Color(0xFFD4AF37)
                : const Color(0xFF059669),
            fontWeight: FontWeight.w600,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              widget.onAyahSelected(ayah);
              _showAyahActionsSheet(ayah);
            },
        ),
      );
    }

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: RichText(
        text: TextSpan(children: textSpans),
        textDirection: ui.TextDirection.rtl,
        textAlign: TextAlign.justify,
      ),
    );
  }

  /// Show ayah actions bottom sheet with reordered options
  void _showAyahActionsSheet(MushafTextAyah ayah) {
    final isArabic = context.locale.languageCode == 'ar';
    final state = context.read<MushafTextCubit>().state;
    final surahName = isArabic
        ? (state.currentSurah?.nameArabic ?? ayah.surahNameArabic)
        : ayah.surahNameEnglish;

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
                      '$surahName - ${'reading_ayah'.tr()} ${localizeNumber(ayah.ayahNumber, context)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : Colors.black,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    // Bookmark (moved before Translation)
                    _buildActionButton(
                      icon:
                          widget.isAyahBookmarked(
                            ayah.surahNumber,
                            ayah.ayahNumber,
                          )
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      label:
                          widget.isAyahBookmarked(
                            ayah.surahNumber,
                            ayah.ayahNumber,
                          )
                          ? 'mushaf_bookmarked'.tr()
                          : 'mushaf_bookmark'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        widget.onToggleBookmark(ayah);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Listen
                    _buildActionButton(
                      icon: Icons.headphones_outlined,
                      label: 'mushaf_listen'.tr(),
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        await widget.onListenAyah(ayah);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Translation
                    _buildActionButton(
                      icon: Icons.translate_rounded,
                      label: 'mushaf_translation'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTranslationSheet(ayah, widget.isDark);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Tafsir
                    _buildActionButton(
                      icon: Icons.auto_stories_rounded,
                      label: 'reading_tafsir'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTafsirSheet(ayah, widget.isDark);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Share Ayah
                    _buildActionButton(
                      icon: Icons.share_rounded,
                      label: 'mushaf_share'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showShareSheet(ayah, widget.isDark);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Copy
                    _buildActionButton(
                      icon: Icons.copy_rounded,
                      label: 'mushaf_copy'.tr(),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: ayah.arabicText));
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
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (context) => SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: SimilarityMatchSheet(
                              ayah: ayah,
                              isDark: widget.isDark,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    // Transliteration
                    _buildActionButton(
                      icon: Icons.abc_rounded,
                      label: 'reading_transliteration'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTransliterationSheet(ayah, widget.isDark);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isDark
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
                color: widget.isDark ? Colors.white : Colors.black,
                fontFamily: 'IBM Plex Sans Arabic',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTranslationSheet(MushafTextAyah ayah, bool isDark) {
    final rootContext = context;
    final isArabic = rootContext.locale.languageCode == 'ar';
    final responsive = Responsive(rootContext);

    showModalBottomSheet(
      context: rootContext,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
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
                    isArabic ? ayah.arabicReference : ayah.englishReference,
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
                      ayah.arabicText,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: responsive.fontSize(22),
                        height: 1.8,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      textDirection: ui.TextDirection.rtl,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: responsive.sp(16)),
                  Container(
                    padding: EdgeInsets.all(responsive.sp(16)),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(12),
                      ),
                      border: Border.all(
                        color: const Color(0xFF059669).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      ayah.translationText,
                      style: TextStyle(
                        fontSize: responsive.fontSize(16),
                        height: 1.6,
                        color: isDark ? Colors.grey[300] : Colors.grey[800],
                      ),
                      textAlign: TextAlign.start,
                      textDirection: ui.TextDirection.ltr,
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
      ),
    );
  }

  void _showTransliterationSheet(MushafTextAyah ayah, bool isDark) {
    final rootContext = context;
    final isArabic = rootContext.locale.languageCode == 'ar';
    final responsive = Responsive(rootContext);

    // Call the future ONCE before opening the sheet
    final transliterationFuture = sl<ReadingRepo>().getTransliteration(
      ayah.surahNumber,
      ayah.ayahNumber,
    );

    showModalBottomSheet(
      context: rootContext,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => FutureBuilder<String?>(
        future: transliterationFuture, // Use the cached future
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
                    // Drag handle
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

                    // Scrollable content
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
                              isArabic
                                  ? ayah.arabicReference
                                  : ayah.englishReference,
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

                    // Close button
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

  void _showTafsirSheet(MushafTextAyah ayah, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => UnifiedTafsirDialog(
        surahNumber: ayah.surahNumber,
        ayahNumber: ayah.ayahNumber,
        ayahText: ayah.arabicText,
        surahNameArabic: ayah.surahNameArabic,
        surahNameEnglish: ayah.surahNameEnglish,
        isDark: isDark,
      ),
    );
  }

  void _showShareSheet(MushafTextAyah ayah, bool isDark) {
    final repaintBoundaryKey = GlobalKey();
    final rootContext = context;
    final isArabic = rootContext.locale.languageCode == 'ar';
    final responsive = Responsive(rootContext);

    showModalBottomSheet(
      context: rootContext,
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
                                verseNumber: ayah.ayahNumber,
                                text: ayah.arabicText,
                                translation: includeTafsir
                                    ? ayah.translationText
                                    : '',
                                isLiked: false,
                              ),
                              surah: Surah(
                                index: ayah.surahNumber.toString().padLeft(
                                  3,
                                  '0',
                                ),
                                name: ayah.surahNameEnglish,
                                verses: [],
                                count: 0,
                              ),
                              displayVerseNumber: ayah.ayahNumber,
                              repaintBoundaryKey: repaintBoundaryKey,
                              isBasmala: false,
                              isArabic: isArabic,
                              isDarkMode: isDark,
                              surahNameArabic: ayah.surahNameArabic,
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
                                ayah: ayah,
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

  Future<void> _shareAyahAsCard({
    required GlobalKey repaintBoundaryKey,
    required MushafTextAyah ayah,
  }) async {
    try {
      final isArabic = context.locale.languageCode == 'ar';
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
          'verse_${ayah.surahNumber}_${ayah.ayahNumber}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'reading_verse_reference'.tr(
            namedArgs: {
              'ayah': isArabic
                  ? toArabicDigits('${ayah.ayahNumber}')
                  : '${ayah.ayahNumber}',
              'surah': isArabic ? ayah.surahNameArabic : ayah.surahNameEnglish,
            },
          ),
          subject: 'reading_verse_subject'.tr(),
        ),
      );
    } catch (e) {
      dev.log('🔴 Share error: $e');
    }
  }
}
