import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';

/// A simple viewer for Quran page images within today's page range.
/// Fixed white background, portrait-only, with progress bar at bottom.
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
  late PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _currentPage = widget.startPage;
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _pageController.dispose();
    super.dispose();
  }

  int get _totalPages => widget.endPage - widget.startPage + 1;
  int get _currentIndex => _currentPage - widget.startPage;
  double get _progress =>
      _totalPages > 1 ? (_currentIndex + 1) / _totalPages : 1.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffef8e2),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            _buildTopBar(context),
            // Page content
            Expanded(
              child: Directionality(
                textDirection: ui.TextDirection.rtl,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _totalPages,
                  reverse: false,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = widget.startPage + index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final pageNumber = widget.startPage + index;
                    return InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 3.0,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Image.asset(
                            'assets/images/quran_images/$pageNumber.webp',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.broken_image_rounded,
                                    size: 64,
                                    color: Colors.grey.withValues(alpha: 0.3),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'khatmah_page_not_found'.tr(
                                      namedArgs: {
                                        'page': localizeNumber(
                                          pageNumber,
                                          context,
                                        ),
                                      },
                                    ),
                                    style: TextStyle(
                                      color: Colors.grey.withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Bottom progress section
            _buildBottomProgress(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF0F172A),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          Text(
            'khatmah_page_label'.tr(
              namedArgs: {'current': localizeNumber(_currentPage, context)},
            ),
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(
              '${localizeNumber(_currentIndex + 1, context)}/${localizeNumber(_totalPages, context)}',
              style: TextStyle(
                color: const Color(0xFF0F172A).withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomProgress(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: const Color(0xfffef8e2),
        border: Border(
          top: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: _progress),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: Colors.grey.withValues(alpha: 0.15),
                  valueColor: const AlwaysStoppedAnimation(
                    EmeraldColors.emerald500,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Page counter text
          Text(
            'khatmah_page_progress'.tr(
              namedArgs: {
                'current': localizeNumber(_currentIndex + 1, context),
                'total': localizeNumber(_totalPages, context),
              },
            ),
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
