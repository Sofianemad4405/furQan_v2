part of '../settings.dart';

extension _SettingsLibraryTabs on _SettingsScreenState {

  Widget _buildAnimatedAyahCard(
    LikedAyahDisplay ayah,
    Animation<double> animation,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-1.0, 0.0),
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
      child: FadeTransition(
        opacity: animation,
        child: SizeTransition(
          sizeFactor: animation,
          child: IslamicAyahCard(
            ayah: ayah,
            isDark: isDark,
            onToggleExpand: () {},
            onUnlike: () {},
          ),
        ),
      ),
    );
  }

  Widget _buildBookmarksContent(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
    bool isArabic,
  ) {
    final responsive = Responsive(context);
    // Show loading state
    if (_isLoadingBookmarks) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: responsive.sp(60)),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark
                            ? const Color(0xFF10B981)
                            : const Color(0xFF047857),
                      ),
                    ),
                    SizedBox(height: responsive.sp(16)),
                    Text(
                      'settings_loading_bookmarks'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(12),
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Show empty state
    if (_bookmarkedAyahs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: responsive.sp(60)),
                  child: Column(
                    children: [
                      // Beautiful empty state with Islamic touch
                      Container(
                        padding: EdgeInsets.all(responsive.sp(24)),
                        decoration: BoxDecoration(
                          gradient: isDark
                              ? LinearGradient(
                                  colors: [
                                    const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.1),
                                    const Color(
                                      0xFFD4AF37,
                                    ).withValues(alpha: 0.05),
                                  ],
                                )
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFFF0FDF4),
                                    Color(0xFFFFFBEB),
                                  ],
                                ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.bookmark_border_rounded,
                          size: responsive.iconSize(64),
                          color: isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFF059669),
                        ),
                      ),
                      SizedBox(height: responsive.sp(24)),
                      Text(
                        'settings_bookmarks_empty_title'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(20),
                          fontWeight: FontWeight.bold,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: responsive.sp(8)),
                      Text(
                        'settings_bookmarks_empty_message'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(14),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: subTextColor,
                        ),
                      ),
                      SizedBox(height: responsive.sp(8)),
                      Text(
                        'settings_bookmarks_hint'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(12),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: subTextColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Show bookmarked ayahs list
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: CustomScrollView(
        key: const PageStorageKey('bookmarks_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Padding top
          SliverToBoxAdapter(child: SizedBox(height: responsive.sp(12))),
          // Remove All button
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: responsive.sp(12)),
              child: Align(
                alignment: isArabic
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _removeAllBookmarkedAyahs,
                  icon: Icon(
                    Icons.delete_sweep_rounded,
                    size: responsive.iconSize(18),
                    color: Colors.red[400],
                  ),
                  label: Text(
                    'settings_remove_all'.tr(),
                    style: TextStyle(
                      color: Colors.red[400],
                      fontSize: responsive.fontSize(13),
                      fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // List of bookmarked ayahs
          SliverPadding(
            padding: EdgeInsets.only(bottom: responsive.sp(120)),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final ayah = _bookmarkedAyahs[index];
                return IslamicAyahCard(
                  ayah: ayah,
                  isDark: isDark,
                  onToggleExpand: () {
                    _updateState(() {
                      ayah.isExpanded = !ayah.isExpanded;
                    });
                  },
                  onUnlike: () => _unbookmarkAyah(ayah),
                  onTap: () {
                    final surahIndex = int.parse(ayah.surahIndex);
                    // Open Mode Selection for the bookmarked ayah
                    // Note: verseNumber maps directly to array index since Bismillah
                    // is at index 0 with verseNumber 0, so verse N is at index N
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => ModeSelectionScreen(
                          surahNumber: surahIndex,
                          surahName: ayah.surahName,
                          initialAyahNumber: ayah.verseNumber,
                        ),
                      ),
                    );
                  },
                );
              }, childCount: _bookmarkedAyahs.length),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadedContent(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color borderColor,
    bool isArabic,
  ) {
    final responsive = Responsive(context);

    if (_isLoadingDownloaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: responsive.sp(60)),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark
                            ? const Color(0xFF10B981)
                            : const Color(0xFF047857),
                      ),
                    ),
                    SizedBox(height: responsive.sp(16)),
                    Text(
                      'settings_loading_downloaded'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(12),
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_downloadedVerses.isEmpty && _downloadedSurahs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: responsive.sp(60)),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(responsive.sp(24)),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF10B981).withValues(alpha: 0.1)
                              : const Color(0xFFF0FDF4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.download_for_offline_rounded,
                          size: responsive.iconSize(64),
                          color: isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFF059669),
                        ),
                      ),
                      SizedBox(height: responsive.sp(24)),
                      Text(
                        'settings_downloaded_empty_title'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(20),
                          fontWeight: FontWeight.bold,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: responsive.sp(8)),
                      Text(
                        'settings_downloaded_empty_message'.tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(14),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: CustomScrollView(
        key: const PageStorageKey('downloaded_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Padding top
          SliverToBoxAdapter(child: SizedBox(height: responsive.sp(12))),

          // Downloaded Surahs Section
          if (_downloadedSurahs.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  top: responsive.sp(8),
                  bottom: responsive.sp(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.music_note_rounded,
                            color: const Color(0xFF10B981),
                            size: responsive.iconSize(20),
                          ),
                          SizedBox(width: responsive.sp(8)),
                          Flexible(
                            child: Text(
                              isArabic ? 'السور المحملة' : 'Downloaded Surahs',
                              style: TextStyle(
                                fontSize: responsive.fontSize(16),
                                fontWeight: FontWeight.bold,
                                fontFamily: isArabic
                                    ? 'IBM Plex Sans Arabic'
                                    : null,
                                color: textColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: responsive.sp(8)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_downloadedSurahs.length}',
                              style: TextStyle(
                                fontSize: responsive.fontSize(12),
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _removeAllDownloadedSurahs,
                      icon: Icon(
                        Icons.delete_sweep_rounded,
                        size: responsive.iconSize(16),
                        color: Colors.red[400],
                      ),
                      label: Text(
                        isArabic ? 'حذف الكل' : 'Remove All',
                        style: TextStyle(
                          color: Colors.red[400],
                          fontSize: responsive.fontSize(12),
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Grouped reciter → moshaf → surahs
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) {
                  // Build: { reciterName: { moshafId: [surahs] } }
                  final grouped = <String, Map<int, List<DownloadedSurah>>>{};
                  for (final s in _downloadedSurahs) {
                    grouped.putIfAbsent(s.reciterName, () => {});
                    grouped[s.reciterName]!.putIfAbsent(s.moshafId, () => []);
                    grouped[s.reciterName]![s.moshafId]!.add(s);
                  }

                  return Column(
                    children: grouped.entries.map((reciterEntry) {
                      final reciterName = reciterEntry.key;
                      final moshafs = reciterEntry.value;
                      final allReciterSurahs = moshafs.values
                          .expand((l) => l)
                          .toList();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.04)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            key: PageStorageKey('reciter_$reciterName'),
                            initiallyExpanded: true,
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF10B981),
                              radius: 18,
                              child: Text(
                                reciterName.isNotEmpty
                                    ? reciterName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    reciterName,
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: responsive.fontSize(15),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${allReciterSurahs.length}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () =>
                                      _deleteGroupSurahs(allReciterSurahs),
                                  child: Icon(
                                    Icons.delete_sweep_rounded,
                                    size: 20,
                                    color: Colors.red[400],
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                            ),
                            children: moshafs.entries.map((moshafEntry) {
                              final moshafSurahs = moshafEntry.value
                                ..sort(
                                  (a, b) =>
                                      a.surahNumber.compareTo(b.surahNumber),
                                );
                              final sample = moshafSurahs.first;
                              final moshafDisplay =
                                  isArabic && sample.moshafNameAr.isNotEmpty
                                  ? sample.moshafNameAr
                                  : sample.moshafName;

                              return Padding(
                                padding: const EdgeInsets.only(
                                  left: 8,
                                  right: 8,
                                  bottom: 4,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.03)
                                        : Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.06)
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      dividerColor: Colors.transparent,
                                    ),
                                    child: ExpansionTile(
                                      key: PageStorageKey(
                                        'reciter_${reciterName}_moshaf_${moshafEntry.key}',
                                      ),
                                      tilePadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 2,
                                      ),
                                      leading: Icon(
                                        Icons.album_rounded,
                                        color: const Color(
                                          0xFF10B981,
                                        ).withValues(alpha: 0.8),
                                        size: 18,
                                      ),
                                      title: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              moshafDisplay,
                                              style: TextStyle(
                                                color: textColor,
                                                fontSize: responsive.fontSize(
                                                  13,
                                                ),
                                                fontWeight: FontWeight.w600,
                                                fontFamily: isArabic
                                                    ? 'IBM Plex Sans Arabic'
                                                    : null,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF10B981,
                                              ).withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${moshafSurahs.length}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF10B981),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          GestureDetector(
                                            onTap: () => _deleteGroupSurahs(
                                              moshafSurahs,
                                            ),
                                            child: Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color: Colors.red[400],
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                      ),
                                      children: moshafSurahs
                                          .map(
                                            (surah) => Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                  ),
                                              child: DownloadedSurahCard(
                                                surah: surah,
                                                isDark: isDark,
                                                onDelete: () =>
                                                    _deleteDownloadedSurah(
                                                      surah,
                                                    ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: responsive.sp(24))),
          ],

          // Downloaded Verses Section
          // if (_downloadedVerses.isNotEmpty) ...[
          //   SliverToBoxAdapter(
          //     child: Padding(
          //       padding: EdgeInsets.only(bottom: responsive.sp(12)),
          //       child: Row(
          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //         children: [
          //           Row(
          //             children: [
          //               Icon(
          //                 Icons.format_quote_rounded,
          //                 color: const Color(0xFF10B981),
          //                 size: responsive.iconSize(20),
          //               ),
          //               SizedBox(width: responsive.sp(8)),
          //               Text(
          //                 isArabic ? 'الآيات المحملة' : 'Downloaded Verses',
          //                 style: TextStyle(
          //                   fontSize: responsive.fontSize(16),
          //                   fontWeight: FontWeight.bold,
          //                   fontFamily: isArabic
          //                       ? 'IBM Plex Sans Arabic'
          //                       : null,
          //                   color: textColor,
          //                 ),
          //               ),
          //               SizedBox(width: responsive.sp(8)),
          //               Container(
          //                 padding: const EdgeInsets.symmetric(
          //                   horizontal: 8,
          //                   vertical: 2,
          //                 ),
          //                 decoration: BoxDecoration(
          //                   color: const Color(
          //                     0xFF10B981,
          //                   ).withValues(alpha: 0.15),
          //                   borderRadius: BorderRadius.circular(10),
          //                 ),
          //                 child: Text(
          //                   '${_downloadedVerses.length}',
          //                   style: TextStyle(
          //                     fontSize: responsive.fontSize(12),
          //                     fontWeight: FontWeight.bold,
          //                     color: const Color(0xFF10B981),
          //                   ),
          //                 ),
          //               ),
          //             ],
          //           ),
          //           TextButton.icon(
          //             onPressed: _removeAllDownloadedVerses,
          //             icon: Icon(
          //               Icons.delete_sweep_rounded,
          //               size: responsive.iconSize(16),
          //               color: Colors.red[400],
          //             ),
          //             label: Text(
          //               isArabic ? 'حذف الكل' : 'Remove All',
          //               style: TextStyle(
          //                 color: Colors.red[400],
          //                 fontSize: responsive.fontSize(12),
          //                 fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ],

          // List of downloaded ayahs
          if (_downloadedVerses.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.only(bottom: responsive.sp(120)),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final ayah = _downloadedVerses[index];
                  return DownloadedAyahCard(
                    ayah: ayah,
                    isDark: isDark,
                    player: _audioPlayer,
                    onDelete: () => _removeDownloadedVerse(ayah),
                  );
                }, childCount: _downloadedVerses.length),
              ),
            ),
        ],
      ),
    );
  }

}
