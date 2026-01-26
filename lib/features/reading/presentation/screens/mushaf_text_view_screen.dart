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

/// Mushaf Text View - Continuous text-based Quran reading mode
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
  final Set<int> _visitedPages = {};

  @override
  void initState() {
    super.initState();
    _visitedPages.add(0);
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
    endReadingSession();
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final responsive = Responsive(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const Positioned.fill(child: QuranSpiritualBackground()),
          Positioned.fill(
            child: BlocBuilder<MushafTextCubit, MushafTextState>(
              builder: (context, state) {
                if (state.status == MushafTextStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF059669)),
                  );
                }

                if (state.status == MushafTextStatus.error) {
                  return Center(
                    child: Text(state.errorMessage?.tr() ?? 'Error'),
                  );
                }

                if (state.status == MushafTextStatus.loaded &&
                    state.currentSurah != null) {
                  return SafeArea(
                    // Remove bottom safe area to let pages flow nicely
                    bottom: false,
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
                                  isLandscape,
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

  // --- APP BAR ---
  Widget _buildAppBar(
    BuildContext context,
    bool isDark,
    MushafTextState state,
    Responsive responsive,
  ) {
    final surah = state.currentSurah;
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              !isArabic
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : Colors.black,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          if (surah != null)
            Text(
              isArabic ? surah.nameArabic : surah.nameEnglish,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          const Spacer(),
          _ReadingModeToggle(
            currentMode: state.readingMode,
            isDark: isDark,
            onToggle: () => context.read<MushafTextCubit>().toggleReadingMode(),
          ),
          IconButton(
            icon: Icon(
              Icons.text_decrease,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            onPressed: () => context.read<MushafTextCubit>().decreaseFontSize(),
          ),
          IconButton(
            icon: Icon(
              Icons.text_increase,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            onPressed: () => context.read<MushafTextCubit>().increaseFontSize(),
          ),
        ],
      ),
    );
  }

  // --- SCROLL MODE ---
  Widget _buildScrollContent(
    BuildContext context,
    MushafTextState state,
    bool isDark,
    Responsive responsive,
  ) {
    final surah = state.currentSurah!;
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          // Prevent text from getting too wide on tablets
          constraints: const BoxConstraints(maxWidth: 600),
          child: _SurahSection(
            surah: surah,
            isDark: isDark,
            fontSize: state.fontSize,
            selectedAyah: state.selectedAyah,
            onAyahSelected: (ayah) =>
                context.read<MushafTextCubit>().selectAyah(ayah),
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
    // Split content into logical chunks
    final List<List<MushafTextAyah>> allPages = _splitIntoPages(
      surah.ayahs,
      isLandscape,
    );

    final int itemCount = isLandscape
        ? (allPages.length / 2).ceil()
        : allPages.length;

    return Column(
      children: [
        Expanded(
          child: Directionality(
            textDirection: ui.TextDirection.rtl,
            child: PageView.builder(
              controller: _pageController,
              itemCount: itemCount,
              onPageChanged: (index) {
                final actualPageIndex = isLandscape ? index * 2 : index;

                context.read<MushafTextCubit>().setCurrentPage(actualPageIndex);
                reportPageChange(actualPageIndex);
                _visitedPages.add(actualPageIndex);
                if (isLandscape) _visitedPages.add(actualPageIndex + 1);

                // Check completion logic
                final isLastView = index == itemCount - 1;
                if (isLastView && !_surahCompleted) {
                  _surahCompleted = true;
                  context.read<UserProgressCubit>().finishSurah(
                    surahId: surah.surahNumber,
                  );
                  context.read<HomeCubit>().loadHome();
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
                  );
                }
              },
            ),
          ),
        ),
        _PageIndicator(
          currentPage: state.currentPage,
          totalPages: allPages.length,
          isDark: isDark,
          isLandscape: isLandscape,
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
  }) {
    return Container(
      // Padding to create the "Frame" effect
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Center(
        child: ConstrainedBox(
          // KEY FIX: Restrict maximum width so it doesn't blow up on tablets/landscape
          constraints: const BoxConstraints(maxWidth: 500),
          child: _PageContent(
            surah: surah,
            ayahs: ayahs,
            isDark: isDark,
            fontSize: state.fontSize,
            pageNumber: pageNumber,
            isFirstPage: isFirstPage,
            selectedAyah: state.selectedAyah,
            onAyahSelected: (ayah) =>
                context.read<MushafTextCubit>().selectAyah(ayah),
          ),
        ),
      ),
    );
  }

  List<List<MushafTextAyah>> _splitIntoPages(
    List<MushafTextAyah> ayahs,
    bool isLandscape,
  ) {
    final List<List<MushafTextAyah>> pages = [];
    List<MushafTextAyah> currentPage = [];
    int currentLength = 0;

    // Adjust char count
    const int maxCharsPerPage = 750;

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
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : Colors.black54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  final MushafTextSurah surah;
  final List<MushafTextAyah> ayahs;
  final bool isDark;
  final double fontSize;
  final int pageNumber;
  final bool isFirstPage;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;

  const _PageContent({
    required this.surah,
    required this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.pageNumber,
    required this.isFirstPage,
    required this.selectedAyah,
    required this.onAyahSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.02)
            : Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isFirstPage) ...[
              MushafSurahHeader(surah: surah, isDark: isDark),
              if (surah.surahNumber != 9 && surah.surahNumber != 1)
                MushafBasmala(isDark: isDark, fontSize: fontSize),
              const SizedBox(height: 16),
            ],
            _AyahSelectableText(
              surah: surah,
              ayahs: ayahs,
              isDark: isDark,
              fontSize: fontSize,
              selectedAyah: selectedAyah,
              onAyahSelected: onAyahSelected,
            ),
          ],
        ),
      ),
    );
  }
}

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
      onPressed: onToggle,
    );
  }
}

class _SurahSection extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Column(
      children: [
        MushafSurahHeader(surah: surah, isDark: isDark),
        if (surah.surahNumber != 9 && surah.surahNumber != 1)
          MushafBasmala(isDark: isDark, fontSize: fontSize),
        const SizedBox(height: 16),
        _AyahSelectableText(
          surah: surah,
          isDark: isDark,
          fontSize: fontSize,
          selectedAyah: selectedAyah,
          onAyahSelected: onAyahSelected,
        ),
        const SizedBox(height: 32),
        Text(
          'صَدَقَ اللَّهُ الْعَظِيمُ',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: fontSize,
            color: isDark ? const Color(0xFFD4AF37) : const Color(0xFF1A4D2E),
          ),
        ),
        const SizedBox(height: 50),
      ],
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

  const _AyahSelectableText({
    required this.surah,
    this.ayahs,
    required this.isDark,
    required this.fontSize,
    required this.selectedAyah,
    required this.onAyahSelected,
  });

  List<MushafTextAyah> get displayAyahs => ayahs ?? surah.ayahs;

  @override
  State<_AyahSelectableText> createState() => _AyahSelectableTextState();
}

class _AyahSelectableTextState extends State<_AyahSelectableText> {
  SelectedContent? _currentSelection;

  MushafTextAyah? _findAyahByText(String text) {
    if (text.isEmpty) return null;
    final trimmed = text.trim();
    for (final a in widget.displayAyahs) {
      if (a.arabicText.contains(trimmed) || trimmed.contains(a.arabicText))
        return a;
    }
    return null;
  }

  bool _selectionSpansMultipleAyahs(String text) {
    if (text.isEmpty) return false;
    int matches = 0;
    for (final a in widget.displayAyahs) {
      if (text.contains(a.arabicText)) matches++;
    }
    return matches > 1;
  }

  @override
  Widget build(BuildContext context) {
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
                : null,
          ),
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
        ),
      );
    }

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: SelectionArea(
        onSelectionChanged: (selection) =>
            setState(() => _currentSelection = selection),
        contextMenuBuilder: (context, state) {
          final selectedText = _currentSelection?.plainText ?? '';
          final selectedAyah = _findAyahByText(selectedText);
          final spansMultiple = _selectionSpansMultipleAyahs(selectedText);

          return _buildSelectionAreaContextMenu(
            context,
            state,
            selectedAyah,
            spansMultiple,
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
      // ignore: deprecated_member_use
      anchors: selectableRegionState.contextMenuAnchors,
      children: [
        // Copy button
        TextButton.icon(
          onPressed: () {
            selectableRegionState.copySelection(SelectionChangedCause.toolbar);
            selectableRegionState.hideToolbar();
          },
          icon: const Icon(
            Icons.copy_rounded,
            color: Color(0xFF059669),
            size: 18,
          ),
          label: Text('mushaf_copy'.tr(), style: menuTextStyle),
        ),
        // Share/Translation buttons (only if single ayah selected)
        if (!spansMultipleAyahs && selectedAyah != null) ...[
          TextButton.icon(
            onPressed: () {
              selectableRegionState.hideToolbar();
              _showShareSheet(selectedAyah, widget.isDark);
            },
            icon: const Icon(
              Icons.share_rounded,
              color: Color(0xFF059669),
              size: 18,
            ),
            label: Text('mushaf_share'.tr(), style: menuTextStyle),
          ),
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
        ],
        // Select All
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
                    '${ayah.surahNameEnglish} - ${isArabic ? 'آية' : 'Verse'} ${ayah.ayahNumber}',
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
                  Container(
                    width: responsive.sp(40),
                    height: responsive.sp(4),
                    margin: EdgeInsets.only(bottom: responsive.sp(16)),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(responsive.radius(2)),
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
                  SizedBox(height: 16),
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
                      icon: Icon(Icons.share, size: 20),
                      label: Text('mushaf_share_as_card'.tr()),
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
          text: 'Verse ${ayah.ayahNumber} from Surah ${ayah.surahNameEnglish}',
          subject: 'Quran Verse - FurQan App',
        ),
      );
    } catch (e) {
      dev.log('🔴 Share error: $e');
    }
  }
}
