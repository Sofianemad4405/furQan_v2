/// Quran Data Service — replaces all qcf_quran package API calls.
///
/// Provides offline access to:
///   - verse text (Arabic Uthmanic)
///   - page ↔ surah/ayah mapping
///   - surah metadata (names, verse counts)
///   - juz & hizb boundaries
///
/// All data comes from the local `assets/quraan_2.2/` dart files which
/// contain `const` lists, so they're compiled into the binary with zero I/O.
library;

import 'quran_data/quran_text.dart';
import 'quran_data/page_data.dart';
import 'quran_data/surah_data.dart';
import 'quran_data/juz_data.dart';
import 'quran_data/sajdah_verses.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

/// Total number of pages in the Madani Mushaf.
const int totalMushafPages = 604;

/// Total number of surahs.
const int totalSurahs = 114;

/// Total number of juz.
const int totalJuzCount = 30;

/// Total number of hizb.
const int totalHizbCount = 60;

// ---------------------------------------------------------------------------
// Lookup indices — built lazily on first use.
// ---------------------------------------------------------------------------

/// verse key "surah:ayah" → index in [quranText]
Map<String, int>? _verseIndex;

/// page number (1-based) → index in [pageData]  (page - 1)
/// (trivial, but _surahAyahToPage is the real work-horse)
Map<String, int>? _surahAyahToPage; // "surah:ayah" → 1-based page

void _ensureIndices() {
  if (_verseIndex != null) return;

  _verseIndex = {};
  for (int i = 0; i < quranText.length; i++) {
    final v = quranText[i];
    final key = '${v["surah_number"]}:${v["verse_number"]}';
    _verseIndex![key] = i;
  }

  _surahAyahToPage = {};
  for (int p = 0; p < pageData.length; p++) {
    final ranges = pageData[p] as List;
    for (final range in ranges) {
      final s = range['surah'] as int;
      final start = range['start'] as int;
      final end = range['end'] as int;
      for (int a = start; a <= end; a++) {
        _surahAyahToPage!['$s:$a'] = p + 1; // 1-based page
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Public API — drop-in replacements for qcf_quran functions
// ---------------------------------------------------------------------------

/// Returns the list of surah/ayah ranges for a given [pageNumber] (1-based).
///
/// Each element is `{"surah": int, "start": int, "end": int}`.
List<Map<String, dynamic>> getPageData(int pageNumber) {
  if (pageNumber < 1 || pageNumber > totalMushafPages) return [];
  final raw = pageData[pageNumber - 1] as List;
  return raw.cast<Map<String, dynamic>>();
}

/// Returns the 1-based page number that contains surah [surahNumber],
/// ayah [ayahNumber].  Throws if not found.
int getPageNumber(int surahNumber, int ayahNumber) {
  _ensureIndices();
  final page = _surahAyahToPage!['$surahNumber:$ayahNumber'];
  if (page == null) {
    throw ArgumentError(
      'No page found for surah $surahNumber ayah $ayahNumber',
    );
  }
  return page;
}

/// Returns the Uthmanic Arabic text for a verse.
String getVerse(int surahNumber, int ayahNumber) {
  _ensureIndices();
  final idx = _verseIndex!['$surahNumber:$ayahNumber'];
  if (idx == null) {
    throw ArgumentError('Verse $surahNumber:$ayahNumber not found');
  }
  return quranText[idx]['content'] as String;
}

/// Returns the QCF2 glyph data for a verse (PUA codepoints for the per-page
/// Uthmani font).
String getVerseQcfData(int surahNumber, int ayahNumber) {
  _ensureIndices();
  final idx = _verseIndex!['$surahNumber:$ayahNumber'];
  if (idx == null) {
    throw ArgumentError('Verse $surahNumber:$ayahNumber not found');
  }
  return quranText[idx]['qcfData'] as String;
}

/// Returns all verse maps for the given [pageNumber].
///
/// Each element: `{surah_number, verse_number, qcfData, content}`.
List<Map<String, dynamic>> getVersesForPage(int pageNumber) {
  final ranges = getPageData(pageNumber);
  final List<Map<String, dynamic>> result = [];
  _ensureIndices();

  for (final range in ranges) {
    final s = range['surah'] as int;
    final start = range['start'] as int;
    final end = range['end'] as int;
    for (int a = start; a <= end; a++) {
      final idx = _verseIndex!['$s:$a'];
      if (idx != null) {
        result.add(quranText[idx] as Map<String, dynamic>);
      }
    }
  }
  return result;
}

/// Arabic name of a surah (1-indexed).
String getSurahNameArabic(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['arabic'] as String? ?? '';
}

/// Transliterated English name of a surah (1-indexed).
String getSurahNameEnglish(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['name'] as String? ?? '';
}

/// English meaning/translation of a surah name (1-indexed).
String getSurahMeaning(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['english'] as String? ?? '';
}

/// Number of ayahs in a surah (1-indexed).
int getVerseCount(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return 0;
  return (surah[surahNumber - 1] as Map)['aya'] as int? ?? 0;
}

/// Revelation place — `"Makkah"` or `"Madinah"`.
String getPlace(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['place'] as String? ?? '';
}

/// Returns the 1-based juz number that contains surah [s] ayah [a].
int getJuzNumber(int s, int a) {
  for (final j in juz) {
    final id = j['id'] as int;
    final verses = j['verses'] as Map;
    if (verses.containsKey(s)) {
      final range = verses[s] as List;
      final start = range[0] as int;
      final end = range[1] as int;
      if (a >= start && a <= end) return id;
    }
  }
  // Fallback
  return 1;
}

/// Returns the approximate 1-based hizb number for a page.
int getHizbNumber(int pageNumber) {
  // Mushaf has 604 pages, 60 hizbs → ~10.07 pages per hizb.
  if (pageNumber <= 1) return 1;
  return ((pageNumber - 1) ~/ 10) + 1;
}

/// Returns true if the given surah+ayah is a sajdah verse.
bool isSajdahVerse(int surahNumber, int ayahNumber) {
  return sajdahVerses[surahNumber] == ayahNumber;
}

/// Returns the first surah number that appears on [pageNumber].
int getFirstSurahOnPage(int pageNumber) {
  final ranges = getPageData(pageNumber);
  if (ranges.isEmpty) return 1;
  return ranges.first['surah'] as int;
}

/// Surahs that do NOT start with Basmala (Al-Fatiha has it as verse 1;
/// At-Tawbah has none).
bool surahHasBasmala(int surahNumber) {
  return surahNumber != 1 && surahNumber != 9;
}
