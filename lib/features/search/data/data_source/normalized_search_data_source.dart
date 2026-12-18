import 'dart:developer' as logger;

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

  bool _isInitialized = false;
  Future<void>? _initializationFuture;
  List<_NormalizedVerse>? _normalizedVerses;

  NormalizedSearchDataSource({
    QuranDbDataSource? quranDb,
    sqflite.Database? historyDb,
  }) : _injectedQuranDb = quranDb,
       _historyDb = historyDb;

  QuranDbDataSource get _quranDb => _injectedQuranDb ?? sl<QuranDbDataSource>();

  /// Initialize: build the normalized index from [QuranDbDataSource] and open
  /// the search history database.
  Future<void> initialize() async {
    if (_isInitialized) return;

    if (_initializationFuture != null) {
      return _initializationFuture!;
    }

    _initializationFuture = _initializeInternal();
    try {
      await _initializationFuture;
    } finally {
      _initializationFuture = null;
    }
  }

  Future<void> _initializeInternal() async {
    try {
      await _buildNormalizedIndex();
      await _openHistoryDatabase();
      await _initializeSearchHistoryTable();

      _isInitialized = true;
      logger.log(
        '📖 NormalizedSearchDataSource initialized (${_normalizedVerses!.length} verses indexed)',
      );
    } catch (e) {
      _isInitialized = false;
      logger.log('❌ Failed to initialize NormalizedSearchDataSource: $e');
      rethrow;
    }
  }

  /// Build normalized index from the canonical [QuranDbDataSource].
  Future<void> _buildNormalizedIndex() async {
    final rows = await _quranDb.getAllAyahs();
    _normalizedVerses = <_NormalizedVerse>[];

    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];
      _normalizedVerses!.add(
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

    logger.log('📖 Built normalized index: ${_normalizedVerses!.length} verses');
  }

  /// Normalize Arabic text for search matching.
  ///
  /// Strips diacritics and normalizes common letter variations to match how
  /// users naturally type Arabic.
  static String normalizeForSearch(String text) {
    if (text.isEmpty) return text;

    // Remove Arabic diacritical marks (tashkeel) and Quranic annotation marks.
    String result = text.replaceAll(
      RegExp(
        r'[\u064B-\u065F\u0610-\u061A\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0670\u08D4-\u08E1\u08E3-\u08FF\uFE70-\uFE7F]',
      ),
      '',
    );

    // Remove tatweel.
    result = result.replaceAll('\u0640', '');

    // Normalize alef forms.
    result = result.replaceAll(
      RegExp(r'[\u0622\u0623\u0625\u0671\u0672\u0673\u0675]'),
      '\u0627',
    );
    // Normalize alef maksura -> ya.
    result = result.replaceAll('\u0649', '\u064A');
    // Normalize teh marbuta -> heh.
    result = result.replaceAll('\u0629', '\u0647');
    // Normalize waw with hamza -> waw.
    result = result.replaceAll('\u0624', '\u0648');
    // Normalize ya with hamza -> ya.
    result = result.replaceAll('\u0626', '\u064A');

    // Collapse whitespace.
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();

    return result;
  }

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
    await initialize();

    if (_normalizedVerses == null) {
      throw Exception('Search data source not initialized');
    }

    final normalizedQuery = normalizeForSearch(keyword);
    final isArabic = _containsArabic(keyword);

    logger.log(
      '🔍 Normalized search: "$keyword" -> normalized: "$normalizedQuery"',
    );

    if (normalizedQuery.isEmpty) {
      return _emptyResponse(keyword, normalizedQuery, isArabic, exactSearch);
    }

    final matches = <_NormalizedVerse>[];
    final queryTerms = normalizedQuery
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    if (exactSearch) {
      for (final verse in _normalizedVerses!) {
        if (verse.normalizedContent.contains(normalizedQuery)) {
          matches.add(verse);
        }
      }
    } else {
      // Tiered search: exact phrase > all terms > any term.
      final exactMatches = <_NormalizedVerse>[];
      final allTermMatches = <_NormalizedVerse>[];
      final anyTermMatches = <_NormalizedVerse>[];

      for (final verse in _normalizedVerses!) {
        final content = verse.normalizedContent;

        if (content.contains(normalizedQuery)) {
          exactMatches.add(verse);
        } else if (queryTerms.every((term) => content.contains(term))) {
          allTermMatches.add(verse);
        } else if (queryTerms.any((term) => content.contains(term))) {
          anyTermMatches.add(verse);
        }
      }

      matches.addAll(exactMatches);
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
    await initialize();
    if (_historyDb == null) {
      throw Exception('Database not initialized');
    }

    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    await _historyDb!.insert(
      'search_history',
      {'keyword': trimmed, 'updated_at': now},
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );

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
    await initialize();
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
    await initialize();
    if (_historyDb == null) {
      throw Exception('Database not initialized');
    }
    await _historyDb!.delete('search_history');
  }

  /// Dispose resources.
  Future<void> dispose() async {
    await _historyDb?.close();
    _historyDb = null;
    _isInitialized = false;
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
