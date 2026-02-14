import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:qcf_quran/qcf_quran.dart';
import 'package:screenshot/screenshot.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:confetti/confetti.dart';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

/// Mushaf page viewer using qcf_quran package.
/// Restricts navigation to the assigned daily wird pages only.
/// Tracks reading progress (ayahs read) per page like MushafTextViewScreen.
/// Auto-completes the daily wird when all pages are visited.
class KhatmahPageViewer extends StatefulWidget {
  final int startPage;
  final int endPage;

  const KhatmahPageViewer({
    super.key,
    required this.startPage,
    required this.endPage,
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

  /// Total pages in the daily wird
  int get _totalPages => widget.endPage - widget.startPage + 1;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _currentPage = widget.startPage;
    _pageController = PageController(initialPage: 0);
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    // Track the first page on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trackPageProgress(widget.startPage);
    });
  }

  @override
  void dispose() {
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

  /// Track reading progress for a page using qcf_quran pageData.
  /// Format: [{"surah": 2, "start": 1, "end": 5}]
  /// Each entry represents a surah range on that page.
  void _trackPageProgress(int pageNumber) {
    if (_visitedPages.contains(pageNumber)) return;
    _visitedPages.add(pageNumber);

    // Get ayahs from this page using qcf_quran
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
      // Get the total verse count for this surah from the qcf_quran data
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

  /// Get total verse count for a surah using qcf_quran API
  int? _getSurahVerseCount(int surahNumber) {
    try {
      return getVerseCount(surahNumber);
    } catch (_) {
      return null;
    }
  }

  /// Called when all wird pages have been visited
  void _onWirdCompleted() {
    if (_hasCompletedWird) return;
    _hasCompletedWird = true;
    _confettiController.play();
    HapticFeedback.heavyImpact();

    // Auto-complete today's wird in KhatmahCubit
    if (mounted) {
      try {
        context.read<KhatmahCubit>().completeToday();
        dev.log('✅ Daily wird auto-completed!');
      } catch (e) {
        dev.log('⚠️ KhatmahCubit not available for auto-complete: $e');
      }

      // Show floating snackbar
      final isArabic = context.locale.languageCode == 'ar';
      SnackBarHelper.showSnackBarOnce(
        context,
        isArabic
            ? 'أحسنت! أكملت ورد اليوم 🎉'
            : 'Well done! Today\'s wird completed 🎉',
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isArabic
                    ? 'أحسنت! أكملت ورد اليوم 🎉'
                    : 'Well done! Today\'s wird completed 🎉',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'IBM Plex Sans Arabic',
                ),
              ),
            ),
          ],
        ),
        backgroundColor: EmeraldColors.emerald600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        dismissDirection: DismissDirection.horizontal,
      );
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
    return Scaffold(
      backgroundColor: const Color(0xFFFEF8E2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFEF8E2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'khatmah_page_label'.tr(
                namedArgs: {'current': localizeNumber(_currentPage, context)},
              ),
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
                fontSize: 16,
                fontFamily: "IBM Plex Sans Arabic",
              ),
            ),
            Text(
              '${localizeNumber(_totalPages, context)} ${'khatmah_pages_selected'.tr()}',
              style: TextStyle(
                color: const Color(0xFF0F172A).withValues(alpha: 0.6),
                fontSize: 12,
                fontWeight: FontWeight.w400,
                fontFamily: "IBM Plex Sans Arabic",
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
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
      body: _buildPageView(),
    );
  }

  Widget _buildPageView() {
    return Stack(
      children: [
        Column(
          children: [
            // Restricted page view - only shows wird pages
            Expanded(
              child: Screenshot(
                controller: _screenshotController,
                child: Container(
                  color: const Color(0xFFFEF8E2),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _totalPages,
                      onPageChanged: (index) {
                        final pageNumber = widget.startPage + index;
                        setState(() {
                          _currentPage = pageNumber;
                        });
                        _trackPageProgress(pageNumber);
                      },
                      itemBuilder: (context, index) {
                        final pageNumber = widget.startPage + index;
                        return QcfPage(
                          pageNumber: pageNumber,
                          fontSize: 18,
                          sp: 0.85,
                          h: 1.0,
                          theme: const QcfThemeData(
                            pageBackgroundColor: Color(0xFFFEF8E2),
                            verseTextColor: Color(0xFF0F172A),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            // Wird progress footer
            _buildWirdProgressFooter(),
          ],
        ),
        // Confetti overlay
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
    );
  }

  Widget _buildWirdProgressFooter() {
    final completedPages = _visitedPages.length;
    final progress = completedPages / _totalPages;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF8E2),
        border: Border(
          top: BorderSide(
            color: EmeraldColors.emerald200.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Compact progress info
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
          // Percentage badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: EmeraldColors.emerald600,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${localizeNumber((progress * 100).toInt(), context)}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
