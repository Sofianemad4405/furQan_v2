part of '../qcf_lite_mushaf_screen.dart';

extension _MushafAyahSheets on _QcfLiteMushafScreenState {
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
    _updateState(() {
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
        _updateState(() {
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

}
