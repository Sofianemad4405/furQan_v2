import 'dart:developer' as dev;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qcf_quran/qcf_quran.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/reading_session_mixin.dart';
import 'package:furqan/core/services/reading_session_service.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/reading/presentation/cubit/tajweed_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/tajweed_state.dart';
import 'package:furqan/features/reading/presentation/widgets/qcf_tajweed_page.dart';

/// Tajweed Viewer Screen using QCF page layout with Tajweed-colored text
/// Shows all 604 pages with RTL page flipping and Tajweed markers
class TajweedViewerScreen extends StatefulWidget {
  /// Starting surah number (1-indexed)
  final int initialSurahNumber;

  /// Optional ayah number to highlight (1-indexed)
  final int? initialAyahNumber;

  const TajweedViewerScreen({
    super.key,
    required this.initialSurahNumber,
    this.initialAyahNumber,
  });

  @override
  State<TajweedViewerScreen> createState() => _TajweedViewerScreenState();
}

class _TajweedViewerScreenState extends State<TajweedViewerScreen>
    with ReadingSessionMixin<TajweedViewerScreen> {
  late int _currentPage;
  late PageController _pageController;
  final Set<int> _trackedPages = {};
  final TajweedLocalDataSource _dataSource = sl<TajweedLocalDataSource>();

  // Highlight state
  int? _highlightSurah;
  int? _highlightAyah;

  @override
  void initState() {
    super.initState();

    // Start reading session
    startReadingSession(
      surahNumber: widget.initialSurahNumber,
      mode: ReadingMode.page,
    );

    // Allow all orientations for landscape support
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Find the page for the given surah + ayah
    final ayah = widget.initialAyahNumber ?? 1;
    int initialPage;
    try {
      initialPage = getPageNumber(widget.initialSurahNumber, ayah);
    } catch (_) {
      try {
        initialPage = getPageNumber(widget.initialSurahNumber, 1);
      } catch (_) {
        initialPage = 1;
      }
    }

    _currentPage = initialPage;
    _pageController = PageController(initialPage: initialPage - 1);

    // Set highlight if ayah was specified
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

    // Track the initial page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trackPageProgress(_currentPage);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  /// Track reading progress for a page
  void _trackPageProgress(int pageNumber) {
    if (_trackedPages.contains(pageNumber)) return;
    _trackedPages.add(pageNumber);

    reportPageChange(pageNumber);

    // Get ayahs from this page using qcf_quran pageData
    try {
      final pageRanges = getPageData(pageNumber);
      if (pageRanges.isEmpty) return;

      for (final range in pageRanges) {
        final surah = int.tryParse(range['surah'].toString());
        final start = int.tryParse(range['start'].toString());
        final end = int.tryParse(range['end'].toString());

        if (surah == null || start == null || end == null) continue;

        // Mark each ayah in the range as visited
        for (int verse = start; verse <= end; verse++) {
          final isNewAyah = reportAyahVisible(surah, verse);

          if (isNewAyah) {
            dev.log('📖 Tajweed: New ayah read - $surah:$verse');
          }
        }
      }
    } catch (e) {
      dev.log('⚠️ Error tracking Tajweed page progress: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEF8E2), // QCF background color
      appBar: AppBar(
        backgroundColor: const Color(0xFFFEF8E2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'reading_tajweed_mode'.tr(),
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontFamily: 'IBM Plex Sans Arabic',
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<TajweedCubit, TajweedState>(
        builder: (context, state) {
          if (state.status == TajweedStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == TajweedStatus.error) {
            return Center(
              child: Text(
                state.errorMessage ?? 'errors_general'.tr(),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          return OrientationBuilder(
            builder: (context, orientation) {
              final isLandscape = orientation == Orientation.landscape;
              return isLandscape
                  ? _buildLandscapePageView()
                  : _buildPortraitPageView();
            },
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  /// Portrait: single page view
  Widget _buildPortraitPageView() {
    return PageView.builder(
      controller: _pageController,
      itemCount: totalPagesCount,
      reverse: true, // RTL page flipping
      onPageChanged: (index) {
        final pageNumber = index + 1;
        setState(() {
          _currentPage = pageNumber;
        });
        _trackPageProgress(pageNumber);
      },
      itemBuilder: (context, index) {
        final pageNumber = index + 1;
        return _CachedQuranPage(child: _buildSinglePage(pageNumber));
      },
    );
  }

  /// Landscape: two-page spread view
  Widget _buildLandscapePageView() {
    final spreadCount = (totalPagesCount / 2).ceil();

    return PageView.builder(
      controller: _pageController,
      itemCount: spreadCount,
      reverse: true, // RTL page flipping
      onPageChanged: (index) {
        final rightPage = index * 2 + 1;
        setState(() {
          _currentPage = rightPage;
        });
        _trackPageProgress(rightPage);
        final leftPage = rightPage + 1;
        if (leftPage <= totalPagesCount) {
          _trackPageProgress(leftPage);
        }
      },
      itemBuilder: (context, index) {
        final rightPageNum = index * 2 + 1;
        final leftPageNum = index * 2 + 2;

        return Row(
          children: [
            // Right page (first in RTL)
            Expanded(
              child: _CachedQuranPage(child: _buildSinglePage(rightPageNum)),
            ),
            // Book spine divider
            Container(
              width: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF0F172A).withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Left page
            Expanded(
              child: leftPageNum <= totalPagesCount
                  ? _CachedQuranPage(child: _buildSinglePage(leftPageNum))
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  /// Build a single page with Tajweed text using QCF rendering
  Widget _buildSinglePage(int pageNumber) {
    return QcfTajweedPage(
      pageNumber: pageNumber,
      dataSource: _dataSource,
      fontSize: 18,
      sp: 0.85,
      h: 1.0,
      onTap: _onVerseTap,
      theme: QcfThemeData(
        pageBackgroundColor: const Color(0xFFFEF8E2),
        verseTextColor: const Color(0xFF0F172A),
        verseBackgroundColor:
            (_highlightSurah != null && _highlightAyah != null)
            ? (int surahNumber, int verseNumber) {
                if (surahNumber == _highlightSurah &&
                    verseNumber == _highlightAyah) {
                  return const Color(0xFF10B981).withValues(alpha: 0.35);
                }
                return null;
              }
            : null,
      ),
    );
  }

  /// Handle verse tap
  void _onVerseTap(int surahNumber, int verseNumber) {
    dev.log('📖 Tajweed: Verse tapped - $surahNumber:$verseNumber');
    // You can add more interactions here if needed
  }

  /// Get current page info (Juz and Surah name)
  String _getCurrentPageInfo() {
    try {
      // Get page data to find the first surah on this page
      final pageRanges = getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final firstRange = pageRanges.first;
        final surah = int.tryParse(firstRange['surah'].toString());
        final ayah = int.tryParse(firstRange['start'].toString());

        if (surah != null && ayah != null) {
          final juzNumber = getJuzNumber(surah, ayah);
          return 'Juz $juzNumber';
        }
      }
      return 'Page $_currentPage';
    } catch (e) {
      return 'Page $_currentPage';
    }
  }

  /// Bottom navigation bar
  Widget _buildBottomNavBar() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFFEF8E2),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF0F172A).withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous page
          IconButton(
            onPressed: () {
              if (_pageController.hasClients && _currentPage > 1) {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            icon: Icon(
              Icons.arrow_back_ios_rounded,
              size: 20,
              color: const Color(0xFF0F172A).withValues(alpha: 0.5),
            ),
          ),
          // Page info
          Expanded(
            child: Center(
              child: Text(
                'FurQan - ${_getCurrentPageInfo()} - ${context.locale.languageCode == 'ar' ? 'صفحة' : 'Page'} $_currentPage',
                style: TextStyle(
                  fontSize: 11,
                  color: const Color(0xFF0F172A).withValues(alpha: 0.5),
                  fontFamily: 'IBM Plex Sans Arabic',
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Next page
          IconButton(
            onPressed: () {
              if (_pageController.hasClients &&
                  _currentPage < totalPagesCount) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            icon: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 20,
              color: const Color(0xFF0F172A).withValues(alpha: 0.5),
            ),
          ),
        ],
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
