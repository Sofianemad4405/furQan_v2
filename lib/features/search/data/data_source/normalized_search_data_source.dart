import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/features/search/data/data_source/quran_mormalized.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'dart:developer' as logger;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'dart:io';

/// Search data source that uses the hardcoded normalized Quran text
/// from quran_mormalized.dart (Dart code = Shorebird patchable).
///
/// Search is done against the normalized text, then the actual Quranic
/// text (with diacritics/tashkeel) is fetched from the SQLite database
/// for display.
class NormalizedSearchDataSource {
  bool _isInitialized = false;
  Future<void>? _initializationFuture;
  sqflite.Database? _quranDb;

  // Prebuilt normalized index for fast search
  // Maps normalized content -> list of {surah_number, verse_number}
  List<_NormalizedVerse>? _normalizedVerses;

  NormalizedSearchDataSource();

  /// Initialize: prepare the normalized index and DB connection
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
      // Build the normalized index from the hardcoded data
      _buildNormalizedIndex();

      // Open the Quran DB for fetching actual text
      final dbPath = await _copyDatabaseFromAssets();
      _quranDb = await sqflite.openDatabase(dbPath);

      // Initialize search history table
      await _initializeSearchHistoryTable();

      _isInitialized = true;
      logger.log(
          '📖 NormalizedSearchDataSource initialized (${_normalizedVerses!.length} verses indexed)');
    } catch (e) {
      _isInitialized = false;
      logger.log('❌ Failed to initialize NormalizedSearchDataSource: $e');
      rethrow;
    }
  }

  /// Build normalized index from the hardcoded quran_text_normal list
  void _buildNormalizedIndex() {
    _normalizedVerses = <_NormalizedVerse>[];
    for (final entry in quran_text_normal) {
      final surahNumber = entry['surah_number'] as int;
      final verseNumber = entry['verse_number'] as int;
      final content = entry['content'] as String;

      // Pre-normalize for faster search
      final normalized = _normalizeForSearch(content);

      _normalizedVerses!.add(_NormalizedVerse(
        surahNumber: surahNumber,
        verseNumber: verseNumber,
        normalizedContent: normalized,
        originalContent: content,
      ));
    }
    logger.log('📖 Built normalized index: ${_normalizedVerses!.length} verses');
  }

  /// Normalize text for search matching
  /// This strips diacritics and normalizes common letter variations
  /// to match how users naturally type Arabic
  String _normalizeForSearch(String text) {
    if (text.isEmpty) return text;

    // Remove Arabic diacritical marks (tashkeel)
    String result = text.replaceAll(
        RegExp(
            r'[\u064B-\u065F\u0610-\u061A\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0670\u08D4-\u08E1\u08E3-\u08FF\uFE70-\uFE7F]'),
        '');

    // Remove tatweel
    result = result.replaceAll('\u0640', '');

    // Normalize alef forms
    result = result.replaceAll(RegExp(r'[\u0622\u0623\u0625\u0671\u0672\u0673\u0675]'), '\u0627');
    // Normalize alef maksura -> ya
    result = result.replaceAll('\u0649', '\u064A');
    // Normalize teh marbuta -> heh
    result = result.replaceAll('\u0629', '\u0647');
    // Normalize waw with hamza -> waw
    result = result.replaceAll('\u0624', '\u0648');
    // Normalize ya with hamza -> ya
    result = result.replaceAll('\u0626', '\u064A');

    // Remove extra whitespace
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();

    return result;
  }

  /// Copy database from assets to app directory
  Future<String> _copyDatabaseFromAssets() async {
    final databasesPath = await sqflite.getDatabasesPath();
    final dbPath = path.join(databasesPath, 'quran_search.db');

    final exists = await File(dbPath).exists();

    if (!exists) {
      logger.log('📖 Copying Quran database from assets...');
      final data = await rootBundle.load('assets/quran/db/Quraan.db');
      final bytes = data.buffer.asUint8List();
      await File(dbPath).writeAsBytes(bytes, flush: true);
      logger.log('📖 Database copied successfully');
    }

    return dbPath;
  }

  Future<void> _initializeSearchHistoryTable() async {
    if (_quranDb == null) return;
    await _quranDb!.execute('''
      CREATE TABLE IF NOT EXISTS search_history (
        keyword TEXT PRIMARY KEY,
        updated_at INTEGER NOT NULL
      )
    ''');
  }

  /// Search the Quran using the normalized text data
  ///
  /// Searches against the normalized content in quran_mormalized.dart,
  /// then fetches the actual Quranic text from the database for display.
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  }) async {
    await initialize();

    if (_quranDb == null || _normalizedVerses == null) {
      throw Exception('Search data source not initialized');
    }

    final normalizedQuery = _normalizeForSearch(keyword);
    final isArabic = _containsArabic(keyword);

    logger.log(
        '🔍 Normalized search: "$keyword" -> normalized: "$normalizedQuery"');

    if (normalizedQuery.isEmpty) {
      return _emptyResponse(keyword, normalizedQuery, isArabic, exactSearch);
    }

    // Search against normalized verses
    final matches = <_NormalizedVerse>[];
    final queryTerms =
        normalizedQuery.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

    if (exactSearch) {
      // Exact phrase search
      for (final verse in _normalizedVerses!) {
        if (verse.normalizedContent.contains(normalizedQuery)) {
          matches.add(verse);
        }
      }
    } else {
      // Tiered search: exact phrase > all terms > any term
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

    // Apply pagination
    final paginatedMatches = matches.skip(offset).take(limit).toList();

    // Load surah metadata
    final surahMetadata = await _loadSurahMetadata();

    // Build ayah results with actual Quranic text from DB
    final ayahs = <SearchAyah>[];
    for (final match in paginatedMatches) {
      // Fetch the actual Quranic text from the database
      final actualText = await _getActualQuranText(
        match.surahNumber,
        match.verseNumber,
      );

      final surahInfo = surahMetadata[match.surahNumber];
      final surahName =
          await _getSurahName(match.surahNumber) ?? 'سورة ${match.surahNumber}';

      // Calculate global ayah number
      final globalNumber =
          await _calculateGlobalAyahNumber(match.surahNumber, match.verseNumber);
      final metadata = _calculateAyahMetadata(globalNumber);

      ayahs.add(SearchAyah(
        number: globalNumber,
        text: actualText ?? match.originalContent,
        surah: SearchSurah(
          number: match.surahNumber,
          name: surahName,
          englishName: surahInfo?['transliteration'] ?? '',
          englishNameTranslation: surahInfo?['translation'] ?? '',
          revelationType: surahInfo?['type'] ?? 'Meccan',
          numberOfAyahs: surahInfo?['total_verses'] ?? 0,
        ),
        numberInSurah: match.verseNumber,
        juz: metadata['juz']!,
        manzil: metadata['manzil']!,
        page: metadata['page']!,
        ruku: metadata['ruku']!,
        hizbQuarter: metadata['hizbQuarter']!,
        sajda: false,
      ));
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

  /// Get the actual Quranic text from the database (with full diacritics)
  Future<String?> _getActualQuranText(int surahNumber, int verseNumber) async {
    if (_quranDb == null) return null;

    try {
      final results = await _quranDb!.rawQuery(
        'SELECT AYA FROM `ALL` WHERE SURA_num = ? AND AYA_num = ? LIMIT 1',
        [surahNumber, verseNumber],
      );

      if (results.isNotEmpty) {
        String text = results.first['AYA'] as String;
        // Remove trailing verse number marker like " (1) "
        text = text.replaceAll(RegExp(r'\s*\(\d+\)\s*$'), '');
        return text.trim();
      }
    } catch (e) {
      logger.log('❌ Error fetching actual Quran text: $e');
    }
    return null;
  }

  /// Get surah name from the database
  Future<String?> _getSurahName(int surahNumber) async {
    if (_quranDb == null) return null;

    try {
      final results = await _quranDb!.rawQuery(
        'SELECT DISTINCT SURA FROM `ALL` WHERE SURA_num = ? LIMIT 1',
        [surahNumber],
      );

      if (results.isNotEmpty) {
        return results.first['SURA'] as String?;
      }
    } catch (e) {
      logger.log('❌ Error fetching surah name: $e');
    }
    return null;
  }

  /// Load surah metadata from JSON
  Map<int, Map<String, dynamic>>? _surahMetadataCache;

  Future<Map<int, Map<String, dynamic>>> _loadSurahMetadata() async {
    if (_surahMetadataCache != null) return _surahMetadataCache!;

    final jsonString = await rootBundle.loadString('assets/quran/surah.json');
    final List<dynamic> surahs = jsonDecode(jsonString) as List<dynamic>;

    _surahMetadataCache = {};
    for (int i = 0; i < surahs.length; i++) {
      final surah = surahs[i];
      final surahNumber =
          int.tryParse(surah['index']?.toString() ?? '') ?? (i + 1);
      _surahMetadataCache![surahNumber] = {
        'transliteration': surah['title'] as String? ?? '',
        'translation': surah['titleEn'] as String? ?? '',
        'arabicName': surah['titleAr'] as String? ?? '',
        'type': surah['type'] as String? ?? 'Makkiyah',
        'total_verses': _asInt(surah['count']) ?? 0,
      };
    }

    return _surahMetadataCache!;
  }

  /// Calculate global ayah number from surah and verse number
  Future<int> _calculateGlobalAyahNumber(
    int surahNumber,
    int numberInSurah,
  ) async {
    if (_quranDb == null) return 0;

    final result = await _quranDb!.rawQuery(
      '''
      SELECT COUNT(*) as total 
      FROM `ALL` 
      WHERE SURA_num < ?
    ''',
      [surahNumber],
    );

    return (_asInt(result.first['total']) ?? 0) + numberInSurah;
  }

  int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, int> _calculateAyahMetadata(int globalNumber) {
    const totalAyahs = 6236;

    return {
      'juz': ((globalNumber - 1) * 30 ~/ totalAyahs) + 1,
      'manzil': ((globalNumber - 1) * 7 ~/ totalAyahs) + 1,
      'page': ((globalNumber - 1) * 604 ~/ totalAyahs) + 1,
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
    if (_quranDb == null) {
      throw Exception('Database not initialized');
    }

    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    await _quranDb!.insert(
      'search_history',
      {'keyword': trimmed, 'updated_at': now},
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );

    // Keep only latest 10 history records.
    await _quranDb!.execute('''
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
    if (_quranDb == null) {
      throw Exception('Database not initialized');
    }

    final rows = await _quranDb!.rawQuery('''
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
    if (_quranDb == null) {
      throw Exception('Database not initialized');
    }
    await _quranDb!.delete('search_history');
  }

  /// Dispose resources
  Future<void> dispose() async {
    await _quranDb?.close();
    _quranDb = null;
    _isInitialized = false;
    _normalizedVerses = null;
  }
}

/// Internal model representing a normalized verse for search
class _NormalizedVerse {
  final int surahNumber;
  final int verseNumber;
  final String normalizedContent;
  final String originalContent;

  _NormalizedVerse({
    required this.surahNumber,
    required this.verseNumber,
    required this.normalizedContent,
    required this.originalContent,
  });
}
