import 'dart:developer' as logger;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;

/// Search data source backed by the canonical `Quraan.db` via [QuranDbDataSource].
///
/// Builds an in-memory normalized index from `Quraan.db` on first use and
/// stores recent search queries in a small `search_history.db`.
class NormalizedSearchDataSource {
  final QuranDbDataSource? _injectedQuranDb;
  sqflite.Database? _historyDb;

  Future<void>? _historyReady;
  Future<void>? _indexReady;
  List<_NormalizedVerse>? _normalizedVerses;

  NormalizedSearchDataSource({
    QuranDbDataSource? quranDb,
    sqflite.Database? historyDb,
  }) : _injectedQuranDb = quranDb,
       _historyDb = historyDb;

  QuranDbDataSource get _quranDb => _injectedQuranDb ?? sl<QuranDbDataSource>();

  Future<void> initialize() async {
    await Future.wait([_ensureIndex(), _ensureHistory()]);
  }

  Future<void> _ensureHistory() => _historyReady ??= _initializeHistory();

  Future<void> _initializeHistory() async {
    try {
      await _openHistoryDatabase();
      await _initializeSearchHistoryTable();
    } catch (_) {
      _historyReady = null;
      rethrow;
    }
  }

  Future<void> _ensureIndex() => _indexReady ??= _buildNormalizedIndex();

  Future<void> _buildNormalizedIndex() async {
    try {
      final rows = await _quranDb.getAllAyahs();
      _normalizedVerses = await compute(_normalizeRows, rows);
    } catch (_) {
      _indexReady = null;
      rethrow;
    }
  }

  static List<_NormalizedVerse> _normalizeRows(List<QuranAyahRow> rows) {
    final verses = <_NormalizedVerse>[];
    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];
      verses.add(
        _NormalizedVerse(
          globalNumber: i + 1,
          surahNumber: row.surahNumber,
          surahNameArabic: row.surahNameArabic,
          verseNumber: row.ayahNumber,
          normalizedContent: normalizeForSearch(row.ayahText),
          originalContent: row.ayahText,
        ),
      );
    }

    return verses;
  }

  /// Normalize Arabic text for search matching.
  ///
  /// Strips diacritics and normalizes common letter variations to match how
  /// users naturally type Arabic.
  static String normalizeForSearch(String text) {
    if (text.isEmpty) return text;

    // Fold Arabic letters and drop marks in one pass. Unchanged UTF-16
    // code units (including surrogate pairs) pass through verbatim.
    final output = Uint16List(text.length);
    var length = 0;
    for (var i = 0; i < text.length; i++) {
      final unit = text.codeUnitAt(i);
      switch (unit) {
        case 0x0640 ||
            0x0670 ||
            >= 0x064B && <= 0x065F ||
            >= 0x0610 && <= 0x061A ||
            >= 0x06D6 && <= 0x06DC ||
            >= 0x06DF && <= 0x06E8 ||
            >= 0x06EA && <= 0x06ED ||
            >= 0x08D4 && <= 0x08E1 ||
            >= 0x08E3 && <= 0x08FF ||
            >= 0xFE70 && <= 0xFE7F:
          continue;
        case 0x0622 || 0x0623 || 0x0625 || 0x0671 || 0x0672 || 0x0673 || 0x0675:
          output[length++] = 0x0627; // Alef
        case 0x0649 || 0x0626:
          output[length++] = 0x064A; // Ya
        case 0x0629:
          output[length++] = 0x0647; // Heh
        case 0x0624:
          output[length++] = 0x0648; // Waw
        default:
          output[length++] = unit;
      }
    }
    return String.fromCharCodes(
      output,
      0,
      length,
    ).replaceAll(_spaces, ' ').trim();
  }

  static final _spaces = RegExp(r'\s+');

  Future<void> _openHistoryDatabase() async {
    if (_historyDb != null && _historyDb!.isOpen) return;

    final databasesPath = await sqflite.getDatabasesPath();
    final dbPath = path.join(databasesPath, 'search_history.db');
    _historyDb = await sqflite.openDatabase(dbPath, version: 1);
  }

  Future<void> _initializeSearchHistoryTable() async {
    if (_historyDb == null) return;
    await _historyDb!.execute('''
      CREATE TABLE IF NOT EXISTS search_history (
        keyword TEXT PRIMARY KEY,
        updated_at INTEGER NOT NULL
      )
    ''');
  }

  /// Search the Quran against the normalized in-memory index built from
  /// `Quraan.db`.
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final normalizedQuery = normalizeForSearch(keyword);
    final isArabic = _containsArabic(keyword);

    logger.log(
      '🔍 Normalized search: "$keyword" -> normalized: "$normalizedQuery"',
    );

    if (normalizedQuery.isEmpty) {
      return _emptyResponse(keyword, normalizedQuery, isArabic, exactSearch);
    }

    await _ensureIndex();
    final matches = <_NormalizedVerse>[];
    final terms = normalizedQuery.split(' ');
    final phrase = RegExp(RegExp.escape(normalizedQuery));
    if (exactSearch || terms.length == 1) {
      for (final verse in _normalizedVerses!) {
        if (phrase.hasMatch(verse.normalizedContent)) matches.add(verse);
      }
    } else {
      // Preserve source order within each tier: phrase, all terms, any term.
      final patterns = terms
          .toSet()
          .map((term) => RegExp(RegExp.escape(term)))
          .toList();
      final allTermMatches = <_NormalizedVerse>[];
      final anyTermMatches = <_NormalizedVerse>[];
      for (final verse in _normalizedVerses!) {
        final content = verse.normalizedContent;
        if (phrase.hasMatch(content)) {
          matches.add(verse);
          continue;
        }
        var any = false;
        var all = true;
        for (final pattern in patterns) {
          if (pattern.hasMatch(content)) {
            any = true;
          } else {
            all = false;
          }
          if (any && !all) break;
        }
        if (all) {
          allTermMatches.add(verse);
        } else if (any) {
          anyTermMatches.add(verse);
        }
      }
      matches.addAll(allTermMatches);
      matches.addAll(anyTermMatches);
    }

    final totalCount = matches.length;
    logger.log('🔍 Found $totalCount total matches');

    if (matches.isEmpty) {
      return _emptyResponse(keyword, normalizedQuery, isArabic, exactSearch);
    }

    final paginatedMatches = matches.skip(offset).take(limit).toList();

    final ayahs = <SearchAyah>[];
    for (final match in paginatedMatches) {
      final surahName = match.surahNameArabic.isNotEmpty
          ? match.surahNameArabic
          : getSurahNameArabic(match.surahNumber);
      final metadata = _calculateAyahMetadata(
        match.globalNumber,
        match.surahNumber,
        match.verseNumber,
      );

      ayahs.add(
        SearchAyah(
          number: match.globalNumber,
          text: match.originalContent,
          surah: SearchSurah(
            number: match.surahNumber,
            name: surahName,
            englishName: getSurahNameEnglish(match.surahNumber),
            englishNameTranslation: getSurahMeaning(match.surahNumber),
            revelationType: getPlace(match.surahNumber),
            numberOfAyahs: getVerseCount(match.surahNumber),
          ),
          numberInSurah: match.verseNumber,
          juz: metadata['juz']!,
          manzil: metadata['manzil']!,
          page: metadata['page']!,
          ruku: metadata['ruku']!,
          hizbQuarter: metadata['hizbQuarter']!,
          sajda: isSajdahVerse(match.surahNumber, match.verseNumber),
        ),
      );
    }

    return SearchResponse(
      code: 200,
      status: 'OK',
      data: SearchData(
        keyword: keyword,
        normalizedKeyword: normalizedQuery,
        isArabic: isArabic,
        exactSearch: exactSearch,
        searchType: isArabic ? 'arabic' : 'transliteration',
        count: totalCount,
        ayahs: ayahs,
        surahs: [],
        edition: SearchEdition(
          identifier: 'quran-uthmani',
          language: 'ar',
          name: 'القرآن الكريم',
          englishName: 'Quran',
          format: 'text',
          type: 'quran',
          direction: 'rtl',
        ),
      ),
    );
  }

  Map<String, int> _calculateAyahMetadata(
    int globalNumber,
    int surahNumber,
    int verseNumber,
  ) {
    const totalAyahs = 6236;
    int page;
    try {
      page = getPageNumber(surahNumber, verseNumber);
    } catch (_) {
      page = ((globalNumber - 1) * 604 ~/ totalAyahs) + 1;
    }

    return {
      'juz': getJuzNumber(surahNumber, verseNumber),
      'manzil': ((globalNumber - 1) * 7 ~/ totalAyahs) + 1,
      'page': page,
      'ruku': ((globalNumber - 1) * 556 ~/ totalAyahs) + 1,
      'hizbQuarter': ((globalNumber - 1) * 240 ~/ totalAyahs) + 1,
    };
  }

  bool _containsArabic(String text) {
    for (int i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      if ((code >= 0x0600 && code <= 0x06FF) ||
          (code >= 0x0750 && code <= 0x077F) ||
          (code >= 0x08A0 && code <= 0x08FF) ||
          (code >= 0xFB50 && code <= 0xFDFF) ||
          (code >= 0xFE70 && code <= 0xFEFF)) {
        return true;
      }
    }
    return false;
  }

  SearchResponse _emptyResponse(
    String keyword,
    String normalizedKeyword,
    bool isArabic,
    bool exactSearch,
  ) {
    return SearchResponse(
      code: 200,
      status: 'OK',
      data: SearchData(
        keyword: keyword,
        normalizedKeyword: normalizedKeyword,
        isArabic: isArabic,
        exactSearch: exactSearch,
        searchType: isArabic ? 'arabic' : 'transliteration',
        count: 0,
        ayahs: [],
        surahs: [],
        edition: SearchEdition(
          identifier: 'quran-uthmani',
          language: 'ar',
          name: 'القرآن الكريم',
          englishName: 'Quran',
          format: 'text',
          type: 'quran',
          direction: 'rtl',
        ),
      ),
    );
  }

  // ============ Search History ============

  Future<void> saveSearchQuery(String keyword) async {
    await _ensureHistory();
    if (_historyDb == null) {
      throw Exception('Database not initialized');
    }

    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    await _historyDb!.insert('search_history', {
      'keyword': trimmed,
      'updated_at': now,
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);

    // Keep only latest 10 history records.
    await _historyDb!.execute('''
      DELETE FROM search_history
      WHERE keyword NOT IN (
        SELECT keyword
        FROM search_history
        ORDER BY updated_at DESC
        LIMIT 10
      )
    ''');
  }

  Future<List<String>> getSearchHistory() async {
    await _ensureHistory();
    if (_historyDb == null) {
      throw Exception('Database not initialized');
    }

    final rows = await _historyDb!.rawQuery('''
      SELECT keyword
      FROM search_history
      ORDER BY updated_at DESC
      LIMIT 10
    ''');

    return rows
        .map((row) => (row['keyword'] as String?) ?? '')
        .where((k) => k.isNotEmpty)
        .toList();
  }

  Future<void> clearSearchHistory() async {
    await _ensureHistory();
    if (_historyDb == null) {
      throw Exception('Database not initialized');
    }
    await _historyDb!.delete('search_history');
  }

  /// Dispose resources.
  Future<void> dispose() async {
    await _historyDb?.close();
    _historyDb = null;
    _indexReady = null;
    _historyReady = null;
    _normalizedVerses = null;
  }
}

class _NormalizedVerse {
  final int globalNumber;
  final int surahNumber;
  final String surahNameArabic;
  final int verseNumber;
  final String normalizedContent;
  final String originalContent;

  _NormalizedVerse({
    required this.globalNumber,
    required this.surahNumber,
    required this.surahNameArabic,
    required this.verseNumber,
    required this.normalizedContent,
    required this.originalContent,
  });
}
