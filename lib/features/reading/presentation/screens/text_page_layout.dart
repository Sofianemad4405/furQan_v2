part of 'mushaf_text_view_screen.dart';

extension _TextPageLayout on _MushafTextViewScreenState {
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
            color: isDark ? FurqanColors.nightRaised : const Color(0xFFE8E4DB),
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
                const SizedBox(height: FurqanSpace.md),
              MushafAyahSelectableText(
                surah: surah,
                ayahs: surah.ayahs,
                isDark: isDark,
                fontSize: state.fontSize,
                selectedAyah: state.selectedAyah,
                onAyahSelected: (ayah) {
                  context.read<MushafTextCubit>().selectAyah(ayah);
                },
                isAyahBookmarked: isBookmarked,
                onToggleBookmark: _toggleBookmark,
                onListenAyah: (ayah) =>
                    listenToVerse(ayah.surahNumber, ayah.ayahNumber),
                scrollController: _scrollController,
              ),
              const SizedBox(height: FurqanSpace.xxl),
              MushafSinglePageCompletionButton(
                isDark: isDark,
                onComplete: () => _handleManualCompletion(surah.surahNumber),
              ),
              const SizedBox(height: FurqanSpace.xl),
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
    final List<List<MushafTextAyah>> allPages = paginateText(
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
        TextReaderFooter(
          current: state.currentPage,
          total: allPages.length,
          isDark: isDark,
          isLandscape: isLandscape,
          onPrevious: () =>
              _navigateToPreviousPage(state, isLandscape, allPages.length),
          onNext: () =>
              _navigateToNextPage(state, isLandscape, allPages.length),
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
                child: MushafPageContent(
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
                    // Action sheet will be shown from MushafPageContent
                  },
                  isAyahBookmarked: isBookmarked,
                  onToggleBookmark: _toggleBookmark,
                  onListenAyah: (ayah) =>
                      listenToVerse(ayah.surahNumber, ayah.ayahNumber),
                  onCompleteSurah: () =>
                      _handleManualCompletion(surah.surahNumber),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(FurqanSpace.sm),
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
}
