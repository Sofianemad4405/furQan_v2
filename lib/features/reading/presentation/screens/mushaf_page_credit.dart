part of 'qcf_lite_mushaf_screen.dart';

extension _MushafPageCredit on _QcfLiteMushafScreenState {
  void _trackPageProgress(int pageNumber) {
    _pageCreditTimer?.cancel();
    if (!_isActivelyReading) return;
    if (_creditedPages.contains(pageNumber)) return;

    final List<ReadAyahPayload> payloads;
    try {
      payloads = _pagePayloads(pageNumber);
    } catch (e) {
      dev.log('Error preparing page $pageNumber progress: $e');
      return;
    }
    if (payloads.isEmpty) return;

    final letters = payloads.fold<int>(0, (sum, p) => sum + p.lettersCount);
    _pageCreditTimer = Timer(MushafReadingCredit.pageDwell(letters), () {
      if (!mounted || _currentPage != pageNumber) return;
      if (!_isActivelyReading) return;
      _creditPage(pageNumber, payloads);
    });
  }

  List<ReadAyahPayload> _pagePayloads(int pageNumber) {
    final payloads = <ReadAyahPayload>[];
    for (final range in local_quran.getPageData(pageNumber)) {
      final r = range as Map;
      final surah = int.tryParse(r['surah'].toString());
      final start = int.tryParse(r['start'].toString());
      final end = int.tryParse(r['end'].toString());
      if (surah == null || start == null || end == null) continue;
      for (int verse = start; verse <= end; verse++) {
        payloads.add(
          ReadAyahPayload(
            surahId: surah,
            ayahId: verse,
            lettersCount: _ayahLetters(surah, verse),
          ),
        );
      }
    }
    return payloads;
  }

  int _ayahLetters(int surah, int ayah) {
    try {
      final letters = countArabicLetters(local_quran.getVerse(surah, ayah));
      if (letters > 0) return letters;
    } catch (_) {}
    return MushafReadingCredit.fallbackLettersPerAyah;
  }

  void _creditPage(int pageNumber, List<ReadAyahPayload> payloads) {
    if (!_creditedPages.add(pageNumber)) return;
    final progress = context.read<UserProgressCubit>();
    progress.readAyahs(payloads);

    for (final surah in payloads.map((p) => p.surahId).toSet()) {
      try {
        final finished = MushafReadingCredit.isSurahFinished(
          creditedPages: _creditedPages,
          firstPage: local_quran.getPageNumber(surah, 1),
          lastPage: local_quran.getPageNumber(
            surah,
            local_quran.getVerseCount(surah),
          ),
        );
        if (finished) progress.finishSurah(surahId: surah);
      } catch (_) {}
    }
  }

  // ─────────────────────── Navigation Helpers ────────────────────────────

  String _getCurrentPageInfo() {
    try {
      final pageRanges = local_quran.getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        final firstSurah = int.tryParse(first['surah'].toString());
        if (firstSurah != null) {
          final isArabic = context.locale.languageCode == 'ar';
          return isArabic
              ? local_quran.getSurahNameArabic(firstSurah)
              : local_quran.getSurahNameEnglish(firstSurah);
        }
      }
    } catch (_) {}
    return '';
  }

  int _getCurrentJuzNumber() {
    try {
      final pageRanges = local_quran.getPageData(_currentPage);
      if (pageRanges.isNotEmpty) {
        final first = pageRanges.first as Map;
        final surah = int.tryParse(first['surah'].toString());
        final ayah = int.tryParse(first['start'].toString());
        if (surah != null && ayah != null) {
          return local_quran.getJuzNumber(surah, ayah);
        }
      }
    } catch (_) {}
    if (_currentPage == 1) return 1;
    if (_currentPage < 22) return 1;
    return ((_currentPage - 2) ~/ 20) + 1;
  }
}
