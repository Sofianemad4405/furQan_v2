import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:furqan/core/utils/arabic_normalizer.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'dart:developer' as logger;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;

/// Local search data source that searches the Quran offline using SQLite FTS
class LocalSearchDataSource {
  bool _isInitialized = false;
  Future<void>? _initializationFuture;
  sqflite.Database? _quranDb;
  String _ftsModule = 'fts5';

  // Version for the FTS normalization - increment when normalizer changes
  static const int _ftsVersion = 3;

  LocalSearchDataSource();

  /// Initialize Quran database with SQLite FTS (prefers FTS5, falls back to FTS4)
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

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
      // Copy Quraan.db from assets to app directory
      final dbPath = await _copyDatabaseFromAssets();

      // Open the database
      _quranDb = await sqflite.openDatabase(dbPath);

      // Detect the best available FTS module for this SQLite build
      _ftsModule = await _detectBestFtsModule();

      // Check if FTS table exists and is up to date
      await _initializeFTS();

      _isInitialized = true;
      logger.log('📖 Quran $_ftsModule search initialized successfully');
    } catch (e) {
      _isInitialized = false;
      logger.log('❌ Failed to initialize Quran search: $e');
      rethrow;
    }
  }

  /// Copy database from assets to app directory
  Future<String> _copyDatabaseFromAssets() async {
    final databasesPath = await sqflite.getDatabasesPath();
    final dbPath = path.join(databasesPath, 'quran_search.db');

    // Check if database exists
    final exists = await File(dbPath).exists();

    if (!exists) {
      // Copy from assets
      logger.log('📖 Copying Quran database from assets...');
      final data = await rootBundle.load('assets/quran/db/Quraan.db');
      final bytes = data.buffer.asUint8List();
      await File(dbPath).writeAsBytes(bytes, flush: true);
      logger.log('📖 Database copied successfully');
    }

    return dbPath;
  }

  /// Initialize FTS virtual table for fast search
  Future<void> _initializeFTS() async {
    if (_quranDb == null) return;

    // Check if FTS table exists
    final tables = await _quranDb!.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='quran_fts'",
    );

    if (tables.isEmpty) {
      logger.log('📖 Creating $_ftsModule table for fast search...');
      await _createFTSTable();
      return;
    }

    // Check metadata table and FTS version
    final metaTableExists = (await _quranDb!.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='quran_fts_meta'",
    )).isNotEmpty;

    if (!metaTableExists) {
      logger.log('📖 FTS metadata missing, rebuilding index...');
      await _rebuildFTSTable();
      return;
    }

    final versionCheck = await _quranDb!.rawQuery(
      "SELECT fts_version FROM quran_fts_meta LIMIT 1",
    );

    final storedVersion = versionCheck.isEmpty
        ? null
        : _asInt(versionCheck.first['fts_version']);

    if (storedVersion == null || storedVersion < _ftsVersion) {
      logger.log('📖 Rebuilding $_ftsModule table with updated normalizer...');
      await _rebuildFTSTable();
    }
  }

  /// Pick the best supported FTS module on the current device.
  Future<String> _detectBestFtsModule() async {
    if (_quranDb == null) return 'fts4';

    for (final module in ['fts5', 'fts4']) {
      final probeTable =
          'quran_fts_probe_${module}_${DateTime.now().microsecondsSinceEpoch}';
      try {
        await _quranDb!.execute(
          'CREATE VIRTUAL TABLE $probeTable USING $module(test)',
        );
        await _quranDb!.execute('DROP TABLE IF EXISTS $probeTable');
        if (module != 'fts5') {
          logger.log('⚠️ FTS5 unavailable. Falling back to $module.');
        }
        return module;
      } catch (_) {
        try {
          await _quranDb!.execute('DROP TABLE IF EXISTS $probeTable');
        } catch (_) {
          // Ignore cleanup failures while probing module support.
        }
      }
    }

    throw Exception('No supported SQLite FTS module found (tried fts5, fts4)');
  }

  /// Create virtual FTS table
  Future<void> _createFTSTable() async {
    if (_quranDb == null) return;

    if (_ftsModule == 'fts5') {
      await _quranDb!.execute('''
        CREATE VIRTUAL TABLE quran_fts USING fts5(
          SURA_num UNINDEXED,
          SURA UNINDEXED,
          AYA_num UNINDEXED,
          AYA,
          AYA_normalized,
          content=`ALL`,
          tokenize='unicode61'
        );
      ''');
    } else {
      await _quranDb!.execute('''
        CREATE VIRTUAL TABLE quran_fts USING fts4(
          SURA_num,
          SURA,
          AYA_num,
          AYA,
          AYA_normalized,
          tokenize=unicode61
        );
      ''');
    }

    // Create metadata table
    await _quranDb!.execute('''
      CREATE TABLE IF NOT EXISTS quran_fts_meta (
        fts_version INTEGER PRIMARY KEY
      );
    ''');

    // Populate FTS table
    await _populateFTSTable();
  }

  /// Rebuild FTS table
  Future<void> _rebuildFTSTable() async {
    if (_quranDb == null) return;

    // Drop existing FTS table
    await _quranDb!.execute('DROP TABLE IF EXISTS quran_fts');
    await _quranDb!.execute('DROP TABLE IF EXISTS quran_fts_meta');

    // Recreate
    await _createFTSTable();
  }

  /// Populate FTS table with normalized text
  Future<void> _populateFTSTable() async {
    if (_quranDb == null) return;

    logger.log('📖 Indexing Quran for $_ftsModule search...');

    // Get all ayahs
    final ayahs = await _quranDb!.rawQuery('SELECT * FROM `ALL`');

    // Batch insert for performance
    await _quranDb!.transaction((txn) async {
      for (final ayah in ayahs) {
        final text = ayah['AYA'] as String;
        final normalized = ArabicNormalizer.normalize(text);

        await txn.rawInsert(
          '''
          INSERT INTO quran_fts(SURA_num, SURA, AYA_num, AYA, AYA_normalized)
          VALUES (?, ?, ?, ?, ?)
        ''',
          [ayah['SURA_num'], ayah['SURA'], ayah['AYA_num'], text, normalized],
        );
      }
    });

    // Save FTS version
    await _quranDb!.insert('quran_fts_meta', {'fts_version': _ftsVersion});

    logger.log('📖 $_ftsModule indexing completed (${ayahs.length} ayahs)');
  }

  /// Search for ayahs using FTS full-text search
  ///
  /// [exactSearch] = true: Searches for exact phrase
  /// [exactSearch] = false: Searches for any ayah containing the words
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  }) async {
    await initialize();

    if (_quranDb == null) {
      throw Exception('Quran database not initialized');
    }

    final normalizedKeyword = ArabicNormalizer.normalize(keyword);
    final isArabic = ArabicNormalizer.containsArabic(keyword);

    logger.log(
      '🔍 $_ftsModule search: "$keyword" -> normalized: "$normalizedKeyword"',
    );

    // Build FTS query
    String ftsQuery;
    if (exactSearch) {
      // Exact phrase search using quotes
      ftsQuery = '"$normalizedKeyword"';
    } else {
      // OR search for all terms
      final terms = normalizedKeyword
          .split(' ')
          .where((t) => t.isNotEmpty)
          .toList();
      ftsQuery = terms.join(' OR ');
    }

    logger.log('🔍 $_ftsModule query: $ftsQuery');

    // Get total count using FTS
    final countResult = await _quranDb!.rawQuery(
      '''
      SELECT COUNT(*) as count 
      FROM quran_fts 
      WHERE AYA_normalized MATCH ?
    ''',
      [ftsQuery],
    );

    final totalCount = _asInt(countResult.first['count']) ?? 0;

    // Get paginated results using FTS
    final highlightExpression = _ftsModule == 'fts5'
        ? "highlight(quran_fts, 4, '<mark>', '</mark>')"
        : 'fts.AYA';

    final results = await _quranDb!.rawQuery(
      '''
      SELECT 
      fts.SURA_num,
      fts.SURA,
      fts.AYA_num,
      fts.AYA,
      bm25(quran_fts) as rank,
      $highlightExpression as highlighted
      FROM quran_fts fts
      WHERE fts.AYA_normalized MATCH ?
      ORDER BY rank
      LIMIT ? OFFSET ?
    ''',
      [ftsQuery, limit, offset],
    );

    // Load surah metadata from JSON for additional info
    final surahMetadata = await _loadSurahMetadata();

    // Build ayah results
    final ayahs = <SearchAyah>[];
    for (final row in results) {
      final surahNumber = _asInt(row['SURA_num']) ?? 0;
      final numberInSurah = _asInt(row['AYA_num']) ?? 0;
      final text = row['AYA'] as String;

      // Get surah info
      final surahInfo = surahMetadata[surahNumber];

      // Calculate global ayah number
      final globalNumber = await _calculateGlobalAyahNumber(
        surahNumber,
        numberInSurah,
      );

      // Calculate metadata
      final metadata = _calculateAyahMetadata(globalNumber);

      ayahs.add(
        SearchAyah(
          number: globalNumber,
          text: text,
          surah: SearchSurah(
            number: surahNumber,
            name: row['SURA'] as String,
            englishName: surahInfo?['transliteration'] ?? '',
            englishNameTranslation: surahInfo?['translation'] ?? '',
            revelationType: surahInfo?['type'] ?? 'Meccan',
            numberOfAyahs: surahInfo?['total_verses'] ?? 0,
          ),
          numberInSurah: numberInSurah,
          juz: metadata['juz']!,
          manzil: metadata['manzil']!,
          page: metadata['page']!,
          ruku: metadata['ruku']!,
          hizbQuarter: metadata['hizbQuarter']!,
          sajda: false,
        ),
      );
    }

    return SearchResponse(
      code: 200,
      status: 'OK',
      data: SearchData(
        keyword: keyword,
        normalizedKeyword: normalizedKeyword,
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

  /// Load surah metadata from JSON
  Map<int, Map<String, dynamic>>? _surahMetadataCache;

  Future<Map<int, Map<String, dynamic>>> _loadSurahMetadata() async {
    if (_surahMetadataCache != null) return _surahMetadataCache!;

    final jsonString = await rootBundle.loadString('assets/quran/surah.json');
    final List<dynamic> surahs = jsonDecode(jsonString) as List<dynamic>;

    _surahMetadataCache = {};
    for (final surah in surahs) {
      _surahMetadataCache![_asInt(surah['number']) ?? 0] = {
        'transliteration': surah['englishName'] as String,
        'translation': surah['englishNameTranslation'] as String,
        'type': surah['revelationType'] as String,
        'total_verses': _asInt(surah['numberOfAyahs']) ?? 0,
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

    // Count ayahs in previous surahs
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

  /// Calculate approximate metadata for an ayah
  /// These are simplified calculations; for accuracy, use a proper metadata file
  Map<String, int> _calculateAyahMetadata(int globalNumber) {
    // Approximate calculations based on standard Quran layout
    // Total: 6236 ayahs, 30 juz, 7 manzil, 604 pages, 240 hizb quarters
    const totalAyahs = 6236;

    return {
      'juz': ((globalNumber - 1) * 30 ~/ totalAyahs) + 1,
      'manzil': ((globalNumber - 1) * 7 ~/ totalAyahs) + 1,
      'page': ((globalNumber - 1) * 604 ~/ totalAyahs) + 1,
      'ruku': ((globalNumber - 1) * 556 ~/ totalAyahs) + 1,
      'hizbQuarter': ((globalNumber - 1) * 240 ~/ totalAyahs) + 1,
    };
  }

  /// Dispose resources
  Future<void> dispose() async {
    await _quranDb?.close();
    _quranDb = null;
    _isInitialized = false;
  }
}
