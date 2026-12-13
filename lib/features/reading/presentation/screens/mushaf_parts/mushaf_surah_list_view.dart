part of '../qcf_lite_mushaf_screen.dart';

extension _MushafSurahListView on _QcfLiteMushafScreenState {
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
                        _updateState(() => _listSurahNumber = surahNum);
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
                  ),
                ),
                if (_listSurahNumber != 9)
                  BasmalaWidget(themeIndex: _themeIndex),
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
                        MushafTileIconButton(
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
                        MushafTileIconButton(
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
                        MushafTileIconButton(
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
                        MushafTileIconButton(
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
                        MushafTileIconButton(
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
                        MushafTileIconButton(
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
                        MushafTileIconButton(
                          icon: Icons.manage_search_rounded,
                          color: textColor.withValues(alpha: 0.6),
                          tooltip: 'mushaf_find_similarities'.tr(),
                          onTap: () => _showSimilaritiesSheet(
                            _listSurahNumber,
                            verseNumber,
                          ),
                        ),
                        // Transliteration
                        MushafTileIconButton(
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
