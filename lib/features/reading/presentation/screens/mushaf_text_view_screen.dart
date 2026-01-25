import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_surah.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_state.dart';
import 'package:furqan/features/reading/presentation/widgets/mushaf_surah_header.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/features/reading/presentation/widgets/quran_spiritual_background.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/services/reading_session_service.dart';
import 'package:furqan/core/services/reading_session_mixin.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

/// Mushaf Text View - Continuous text-based Quran reading mode for a single surah
class MushafTextViewScreen extends StatefulWidget {
  final int? initialSurahNumber;
  final int? initialAyahNumber;

  const MushafTextViewScreen({
    super.key,
    this.initialSurahNumber,
    this.initialAyahNumber,
  });

  @override
  State<MushafTextViewScreen> createState() => _MushafTextViewScreenState();
}

class _MushafTextViewScreenState extends State<MushafTextViewScreen>
    with ReadingSessionMixin {
  final ScrollController _scrollController = ScrollController();
  final PageController _pageController = PageController();
  bool _surahCompleted = false;

  // Track visited pages to ensure user read through sequentially
  final Set<int> _visitedPages = {};

  @override
  void initState() {
    super.initState();
    // Mark the initial page (page 0) as visited
    _visitedPages.add(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load only the selected surah (default to surah 1 if not specified)
      final surahNumber = widget.initialSurahNumber ?? 1;

      // Start reading session using the service (NOT timer-based!)
      startReadingSession(surahNumber: surahNumber, mode: ReadingMode.page);
      // Report initial page view
      reportPageChange(0);

      context.read<MushafTextCubit>().loadSurah(
        surahNumber: surahNumber,
        initialAyahNumber: widget.initialAyahNumber,
      );
    });
  }

  @override
  void dispose() {
    // End reading session - this persists progress automatically
    endReadingSession();
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Simple spiritual background without animations
          const Positioned.fill(child: QuranSpiritualBackground()),
          Positioned.fill(
            child: BlocBuilder<MushafTextCubit, MushafTextState>(
              builder: (context, state) {
                if (state.status == MushafTextStatus.loading) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: Color(0xFF059669),
                        ),
                        SizedBox(height: responsive.sp(16)),
                        Text(
                          'common_loading'.tr(),
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: responsive.fontSize(14),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (state.status == MushafTextStatus.error) {
                  return Center(
                    child: Text(
                      state.errorMessage?.tr() ?? 'Error loading Quran',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontSize: responsive.fontSize(14),
                      ),
                    ),
                  );
                }

                if (state.status == MushafTextStatus.loaded &&
                    state.currentSurah != null) {
                  return SafeArea(
                    child: Column(
                      children: [
                        _buildAppBar(context, isDark, state, responsive),
                        Expanded(
                          child: state.readingMode == MushafReadingMode.scroll
                              ? _buildScrollContent(
                                  context,
                                  state,
                                  isDark,
                                  responsive,
                                )
                              : _buildPagesContent(
                                  context,
                                  state,
                                  isDark,
                                  responsive,
                                ),
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox.expand();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    bool isDark,
    MushafTextState state,
    Responsive responsive,
  ) {
    final surah = state.currentSurah;
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(4),
        vertical: responsive.sp(8),
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: Icon(
              !isArabic
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : Colors.black,
              size: responsive.iconSize(22),
            ),
            onPressed: () => Navigator.pop(context),
          ),

          const Spacer(),

          // Surah name as title
          if (surah != null)
            Text(
              isArabic ? surah.nameArabic : surah.nameEnglish,
              style: TextStyle(
                fontSize: responsive.fontSize(16),
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),

          const Spacer(),

          // Reading mode toggle
          _ReadingModeToggle(
            currentMode: state.readingMode,
            isDark: isDark,
            onToggle: () => context.read<MushafTextCubit>().toggleReadingMode(),
          ),

          // Font size controls
          IconButton(
            icon: Icon(
              Icons.text_decrease,
              color: isDark ? Colors.white70 : Colors.black54,
              size: responsive.iconSize(18),
            ),
            visualDensity: VisualDensity.compact,
            onPressed: () => context.read<MushafTextCubit>().decreaseFontSize(),
          ),
          IconButton(
            icon: Icon(
              Icons.text_increase,
              color: isDark ? Colors.white70 : Colors.black54,
              size: responsive.iconSize(18),
            ),
            visualDensity: VisualDensity.compact,
            onPressed: () => context.read<MushafTextCubit>().increaseFontSize(),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollContent(
    BuildContext context,
    MushafTextState state,
    bool isDark,
    Responsive responsive,
  ) {
    final surah = state.currentSurah!;

    return SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      child: _SurahSection(
        surah: surah,
        isDark: isDark,
        fontSize: state.fontSize,
        selectedAyah: state.selectedAyah,
        onAyahSelected: (ayah) {
          context.read<MushafTextCubit>().selectAyah(ayah);
        },
      ),
    );
  }

  Widget _buildPagesContent(
    BuildContext context,
    MushafTextState state,
    bool isDark,
    Responsive responsive,
  ) {
    final surah = state.currentSurah!;
    final ayahs = surah.ayahs;

    // Calculate pages - approximately 7-10 ayahs per page depending on length
    final List<List<MushafTextAyah>> pages = _splitIntoPages(ayahs);

    return Column(
      children: [
        Expanded(
          // Wrap with Directionality for proper RTL page swiping (like a real Quran)
          // Swipe left = next page, Swipe right = previous page
          child: Directionality(
            textDirection: ui.TextDirection.rtl,
            child: PageView.builder(
              controller: _pageController,
              itemCount: pages.length,
              onPageChanged: (index) {
                context.read<MushafTextCubit>().setCurrentPage(index);

                // Report page change to reading session service (handles time tracking)
                reportPageChange(index);

                // Track this page as visited
                _visitedPages.add(index);

                // Report ayahs on this page as visible
                for (final ayah in pages[index]) {
                  reportAyahVisible(surah.surahNumber, ayah.ayahNumber);
                }

                // Check if user completed the entire surah by reading all pages
                // Only mark as complete when on the last page AND all previous pages were visited
                final isLastPage = index == pages.length - 1;
                final hasReadAllPages = _visitedPages.length == pages.length;

                if (isLastPage && hasReadAllPages && !_surahCompleted) {
                  _surahCompleted = true;
                  // Mark surah as completed
                  final surahNumber = surah.surahNumber;
                  context.read<UserProgressCubit>().finishSurah(
                    surahId: surahNumber,
                  );
                  // Refresh home screen to reflect progress
                  context.read<HomeCubit>().loadHome();
                }
              },
              itemBuilder: (context, pageIndex) {
                return _PageContent(
                  surah: surah,
                  ayahs: pages[pageIndex],
                  isDark: isDark,
                  fontSize: state.fontSize,
                  pageNumber: pageIndex + 1,
                  totalPages: pages.length,
                  isFirstPage: pageIndex == 0,
                  selectedAyah: state.selectedAyah,
                  onAyahSelected: (ayah) {
                    context.read<MushafTextCubit>().selectAyah(ayah);
                  },
                );
              },
            ),
          ),
        ),
        // Page indicator
        _PageIndicator(
          currentPage: state.currentPage,
          totalPages: pages.length,
          isDark: isDark,
        ),
      ],
    );
  }

  List<List<MushafTextAyah>> _splitIntoPages(List<MushafTextAyah> ayahs) {
    final List<List<MushafTextAyah>> pages = [];
    List<MushafTextAyah> currentPage = [];
    int currentLength = 0;
    const int maxCharsPerPage = 800; // Approximate characters per page

    for (final ayah in ayahs) {
      final ayahLength = ayah.arabicText.length;

      if (currentLength + ayahLength > maxCharsPerPage &&
          currentPage.isNotEmpty) {
        pages.add(currentPage);
        currentPage = [];
        currentLength = 0;
      }

      currentPage.add(ayah);
      currentLength += ayahLength;
    }

    if (currentPage.isNotEmpty) {
      pages.add(currentPage);
    }

    return pages.isEmpty ? [[]] : pages;
  }
}

/// Reading mode toggle button
class _ReadingModeToggle extends StatelessWidget {
  final MushafReadingMode currentMode;
  final bool isDark;
  final VoidCallback onToggle;

  const _ReadingModeToggle({
    required this.currentMode,
    required this.isDark,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        currentMode == MushafReadingMode.scroll
            ? Icons.auto_stories_rounded
            : Icons.view_stream_rounded,
        color: const Color(0xFF059669),
        size: 20,
      ),
      visualDensity: VisualDensity.compact,
      tooltip: currentMode == MushafReadingMode.scroll
          ? 'mushaf_switch_to_pages'.tr()
          : 'mushaf_switch_to_scroll'.tr(),
      onPressed: onToggle,
    );
  }
}

/// Page indicator for pages mode
class _PageIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool isDark;

  const _PageIndicator({
    required this.currentPage,
    required this.totalPages,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${currentPage + 1} / $totalPages',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page content for pages mode
class _PageContent extends StatelessWidget {
  final MushafTextSurah surah;
  final List<MushafTextAyah> ayahs;
  final bool isDark;
  final double fontSize;
  final int pageNumber;
  final int totalPages;
  final bool isFirstPage;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;

  const _PageContent({
    required this.surah,
    required this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.pageNumber,
    required this.totalPages,
    required this.isFirstPage,
    required this.selectedAyah,
    required this.onAyahSelected,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
      // Use SingleChildScrollView to allow content to expand when font is increased
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Show header only on first page
            if (isFirstPage) ...[
              MushafSurahHeader(surah: surah, isDark: isDark),
              if (surah.surahNumber != 9 && surah.surahNumber != 1)
                MushafBasmala(isDark: isDark, fontSize: fontSize),
              SizedBox(height: responsive.sp(8)),
            ],

            // Page content (plain text without frame)
            _AyahSelectableText(
              surah: surah,
              ayahs: ayahs,
              isDark: isDark,
              fontSize: fontSize,
              selectedAyah: selectedAyah,
              onAyahSelected: onAyahSelected,
            ),

            // Bottom padding
            SizedBox(height: responsive.sp(16)),
          ],
        ),
      ),
    );
  }
}

/// Individual Surah section with continuous text and selection support
class _SurahSection extends StatefulWidget {
  final MushafTextSurah surah;
  final bool isDark;
  final double fontSize;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;

  const _SurahSection({
    required this.surah,
    required this.isDark,
    required this.fontSize,
    required this.selectedAyah,
    required this.onAyahSelected,
  });

  @override
  State<_SurahSection> createState() => _SurahSectionState();
}

class _SurahSectionState extends State<_SurahSection> {
  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    return Container(
      margin: EdgeInsets.only(bottom: responsive.sp(32)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Surah header
          MushafSurahHeader(surah: widget.surah, isDark: widget.isDark),

          // Basmala (except for Surah 9 - At-Tawbah and Surah 1 - Al-Fatiha which has it in the text)
          if (widget.surah.surahNumber != 9 && widget.surah.surahNumber != 1)
            MushafBasmala(isDark: widget.isDark, fontSize: widget.fontSize),

          SizedBox(height: responsive.sp(8)),

          // Continuous Quran text with selection support
          _AyahSelectableText(
            surah: widget.surah,
            isDark: widget.isDark,
            fontSize: widget.fontSize,
            selectedAyah: widget.selectedAyah,
            onAyahSelected: widget.onAyahSelected,
          ),

          // صدق الله العظيم at the end of the surah
          Container(
            padding: EdgeInsets.symmetric(vertical: responsive.sp(16)),
            child: Text(
              'صَدَقَ اللَّهُ الْعَظِيمُ',
              textAlign: TextAlign.center,
              textDirection: ui.TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: widget.fontSize,
                color: widget.isDark
                    ? const Color(0xFFD4AF37)
                    : const Color(0xFF1A4D2E),
                fontWeight: FontWeight.w600,
                height: 1.8,
              ),
            ),
          ),
          SizedBox(height: responsive.sp(32)),
        ],
      ),
    );
  }
}

/// Helper class to track ayah positions
class _AyahPosition {
  final int startOffset;
  final int endOffset;
  final MushafTextAyah ayah;

  _AyahPosition({
    required this.startOffset,
    required this.endOffset,
    required this.ayah,
  });
}

/// Custom selectable text widget that enforces single-ayah selection
class _AyahSelectableText extends StatefulWidget {
  final MushafTextSurah surah;
  final List<MushafTextAyah>?
  ayahs; // Optional subset of ayahs (for pages mode)
  final bool isDark;
  final double fontSize;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;

  const _AyahSelectableText({
    required this.surah,
    this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.selectedAyah,
    required this.onAyahSelected,
  });

  /// Get the ayahs to display (either subset or all from surah)
  List<MushafTextAyah> get displayAyahs => ayahs ?? surah.ayahs;

  @override
  State<_AyahSelectableText> createState() => _AyahSelectableTextState();
}

class _AyahSelectableTextState extends State<_AyahSelectableText> {
  final List<_AyahPosition> _ayahPositions = [];
  SelectedContent? _currentSelection;

  @override
  void initState() {
    super.initState();
    _buildAyahPositions();
  }

  @override
  void didUpdateWidget(_AyahSelectableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surah != widget.surah || oldWidget.ayahs != widget.ayahs) {
      _buildAyahPositions();
    }
  }

  void _buildAyahPositions() {
    _ayahPositions.clear();
    int currentOffset = 0;

    for (final ayah in widget.displayAyahs) {
      final text = ayah.arabicText + ayah.ayahSeparator;
      final start = currentOffset;
      final end = currentOffset + text.length;

      _ayahPositions.add(
        _AyahPosition(startOffset: start, endOffset: end, ayah: ayah),
      );

      currentOffset = end;
    }
  }

  MushafTextAyah? _findAyahByText(String selectedText) {
    if (selectedText.isEmpty) return null;

    final trimmedText = selectedText.trim();

    // First try exact match
    for (final ayah in widget.displayAyahs) {
      if (ayah.arabicText == trimmedText) {
        return ayah;
      }
    }

    // Then try contains match
    for (final ayah in widget.displayAyahs) {
      if (ayah.arabicText.contains(trimmedText) ||
          trimmedText.contains(ayah.arabicText)) {
        return ayah;
      }
    }

    // Try partial match - if selected text is part of an ayah
    for (final ayah in widget.displayAyahs) {
      // Remove diacritics for comparison if needed
      if (ayah.arabicText.contains(
        trimmedText.substring(
          0,
          trimmedText.length > 10 ? 10 : trimmedText.length,
        ),
      )) {
        return ayah;
      }
    }

    return null;
  }

  bool _selectionSpansMultipleAyahs(String selectedText) {
    if (selectedText.isEmpty) return false;

    int matchCount = 0;
    for (final ayah in widget.displayAyahs) {
      if (selectedText.contains(ayah.arabicText) ||
          (ayah.arabicText.length > 20 &&
              selectedText.contains(ayah.arabicText.substring(0, 20)))) {
        matchCount++;
        if (matchCount > 1) return true;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Build the continuous text with styled ayah separators
    final textSpans = <InlineSpan>[];

    for (final ayah in widget.displayAyahs) {
      // Arabic text
      textSpans.add(
        TextSpan(
          text: ayah.arabicText,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: widget.fontSize,
            height: 2.0,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
      );

      // Ayah separator with number
      textSpans.add(
        TextSpan(
          text: ayah.ayahSeparator,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: widget.fontSize * 0.85,
            color: widget.isDark
                ? const Color(0xFFD4AF37)
                : const Color(0xFF059669),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: SelectionArea(
        onSelectionChanged: (selection) {
          // Track the current selection
          setState(() {
            _currentSelection = selection;
          });
        },
        contextMenuBuilder: (context, selectableRegionState) {
          // Get selected text from tracked selection
          final selectedText = _currentSelection?.plainText ?? '';

          // Find the ayah based on selected text
          final selectedAyah = _findAyahByText(selectedText);
          final spansMultipleAyahs = _selectionSpansMultipleAyahs(selectedText);

          return _buildSelectionAreaContextMenu(
            context,
            selectableRegionState,
            selectedAyah,
            spansMultipleAyahs,
            selectedText,
          );
        },
        child: ExtendedText.rich(
          TextSpan(children: textSpans),
          textDirection: ui.TextDirection.rtl,
          textAlign: TextAlign.justify,
        ),
      ),
    );
  }

  Widget _buildSelectionAreaContextMenu(
    BuildContext context,
    SelectableRegionState selectableRegionState,
    MushafTextAyah? selectedAyah,
    bool spansMultipleAyahs,
    String selectedText,
  ) {
    const menuTextStyle = TextStyle(
      fontFamily: 'IBM Plex Sans Arabic',
      color: Color(0xFF059669),
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );

    return AdaptiveTextSelectionToolbar(
      anchors: selectableRegionState.contextMenuAnchors,
      children: [
        // Copy button - always available
        TextButton.icon(
          onPressed: () {
            selectableRegionState.copySelection(SelectionChangedCause.toolbar);
            selectableRegionState.hideToolbar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('mushaf_copy'.tr()),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 1),
              ),
            );
          },
          icon: const Icon(
            Icons.copy_rounded,
            color: Color(0xFF059669),
            size: 18,
          ),
          label: Text('mushaf_copy'.tr(), style: menuTextStyle),
        ),
        // Share button - only for single ayah
        if (!spansMultipleAyahs && selectedAyah != null)
          TextButton.icon(
            onPressed: () {
              selectableRegionState.hideToolbar();
              widget.onAyahSelected(selectedAyah);
              _showShareSheet(selectedAyah, widget.isDark);
            },
            icon: const Icon(
              Icons.share_rounded,
              color: Color(0xFF059669),
              size: 18,
            ),
            label: Text('mushaf_share'.tr(), style: menuTextStyle),
          ),
        // Translation button - only for single ayah
        if (!spansMultipleAyahs && selectedAyah != null)
          TextButton.icon(
            onPressed: () {
              selectableRegionState.hideToolbar();
              _showTranslationSheet(selectedAyah, widget.isDark);
            },
            icon: const Icon(
              Icons.translate_rounded,
              color: Color(0xFF059669),
              size: 18,
            ),
            label: Text('mushaf_translation'.tr(), style: menuTextStyle),
          ),
        // Select all
        TextButton.icon(
          onPressed: () {
            selectableRegionState.selectAll(SelectionChangedCause.toolbar);
          },
          icon: const Icon(
            Icons.select_all_rounded,
            color: Color(0xFF059669),
            size: 18,
          ),
          label: Text('common_select_all'.tr(), style: menuTextStyle),
        ),
      ],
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
                  // Handle bar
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
                  // Title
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
                  // Surah and Ayah info
                  Text(
                    '${ayah.surahNameEnglish} - ${isArabic ? 'آية' : 'Verse'} ${ayah.ayahNumber}',
                    style: TextStyle(
                      fontSize: responsive.fontSize(14),
                      color: const Color(0xFF059669),
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: responsive.sp(20)),
                  // Arabic text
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
                  // Translation text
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
                  // Close button
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: Text(
                      'common_cancel'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontSize: responsive.fontSize(14),
                      ),
                    ),
                  ),
                  SizedBox(height: responsive.sp(16)),
                ],
              ),
            ),
          ),
        ),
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
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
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
                  // Handle bar
                  Container(
                    width: responsive.sp(40),
                    height: responsive.sp(4),
                    margin: EdgeInsets.only(bottom: responsive.sp(16)),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(responsive.radius(2)),
                    ),
                  ),
                  // Title
                  Text(
                    'reading_share_verse'.tr(),
                    style: TextStyle(
                      fontSize: responsive.fontSize(18),
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  SizedBox(height: responsive.sp(16)),
                  // Verse card preview
                  Center(
                    child: ShareableVerseCard(
                      verse: Verse(
                        verseNumber: ayah.ayahNumber,
                        text: ayah.arabicText,
                        translation: ayah.translationText,
                        isLiked: false,
                      ),
                      surah: Surah(
                        index: ayah.surahNumber.toString().padLeft(3, '0'),
                        name: ayah.surahNameArabic,
                        verses: [],
                        count: 0,
                      ),
                      displayVerseNumber: ayah.ayahNumber,
                      repaintBoundaryKey: repaintBoundaryKey,
                      isBasmala: false,
                      isArabic: isArabic,
                    ),
                  ),
                  SizedBox(height: responsive.sp(24)),
                  // Share as card button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await _shareAyahAsCard(
                          repaintBoundaryKey: repaintBoundaryKey,
                          ayah: ayah,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      icon: Icon(Icons.share, size: responsive.iconSize(20)),
                      label: Text(
                        'mushaf_share_as_card'.tr(),
                        style: TextStyle(
                          fontFamily: "IBM Plex Sans Arabic",
                          fontSize: responsive.fontSize(14),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: responsive.sp(14),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            responsive.radius(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: responsive.sp(8)),
                  // Cancel button
                  TextButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                    },
                    child: Text(
                      'common_cancel'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontSize: responsive.fontSize(14),
                      ),
                    ),
                  ),
                  SizedBox(height: responsive.sp(16)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _shareAyahAsCard({
    required GlobalKey repaintBoundaryKey,
    required MushafTextAyah ayah,
  }) async {
    try {
      final boundary =
          repaintBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Could not capture verse card');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Could not convert image to bytes');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'verse_${ayah.surahNumber}_${ayah.ayahNumber}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      final shareText =
          'Verse ${ayah.ayahNumber} from Surah ${ayah.surahNameEnglish}';

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: shareText,
          subject: 'Quran Verse - FurQan App',
        ),
      );
    } catch (e) {
      dev.log('🔴 Share error: $e');
    }
  }
}
