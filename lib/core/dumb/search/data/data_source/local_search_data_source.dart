import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/utils/arabic_normalizer.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/core/dumb/search/data/models/search_response.dart';
import 'dart:developer' as logger;

/// Local search data source that searches the Quran offline using SQLite
class LocalSearchDataSource {
  final AppDatabase _db;
  bool _isInitialized = false;
  
  // Version for the normalization algorithm - increment when normalizer changes
  static const int _normalizerVersion = 2;

  LocalSearchDataSource(this._db);

  /// Create the Quran search tables if they don't exist
  Future<void> _createTables() async {
    // Create surah table
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS quran_surah_table (
        number INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        transliteration TEXT NOT NULL,
        revelation_type TEXT NOT NULL,
        total_verses INTEGER NOT NULL
      )
    ''');

    // Create ayah table with normalizer version
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS quran_ayah_table (
        surah_number INTEGER NOT NULL,
        number_in_surah INTEGER NOT NULL,
        text TEXT NOT NULL,
        text_normalized TEXT NOT NULL,
        normalizer_version INTEGER DEFAULT 1,
        PRIMARY KEY (surah_number, number_in_surah)
      )
    ''');

    // Add normalizer_version column if it doesn't exist (for existing databases)
    try {
      await _db.customStatement('''
        ALTER TABLE quran_ayah_table ADD COLUMN normalizer_version INTEGER DEFAULT 1
      ''');
    } catch (e) {
      // Column already exists, ignore the error
    }

    // Create index on normalized text for faster searches
    await _db.customStatement('''
      CREATE INDEX IF NOT EXISTS idx_ayah_text_normalized 
      ON quran_ayah_table (text_normalized)
    ''');
  }

  /// Check if re-indexing is needed due to normalizer version change
  Future<bool> _needsReindex() async {
    try {
      final result = await _db.customSelect(
        'SELECT normalizer_version FROM quran_ayah_table LIMIT 1',
      ).getSingleOrNull();
      
      if (result == null) return false;
      
      final currentVersion = result.data['normalizer_version'] as int? ?? 1;
      return currentVersion < _normalizerVersion;
    } catch (e) {
      // Column might not exist in old schema
      return true;
    }
  }

  /// Initialize Quran data from JSON asset
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Create tables first
    await _createTables();

    // Check if data already exists
    final count = await _db.customSelect(
      'SELECT COUNT(*) as count FROM quran_ayah_table',
    ).getSingleOrNull();

    final hasData = count != null && (count.data['count'] as int) > 0;
    
    // Check if we need to re-index due to normalizer changes
    if (hasData) {
      final needsReindex = await _needsReindex();
      if (needsReindex) {
        logger.log('📖 Re-indexing Quran data with updated normalizer v$_normalizerVersion...');
        await _clearAndReload();
        _isInitialized = true;
        return;
      }
      
      _isInitialized = true;
      logger.log('📖 Quran search data already initialized (${count.data['count']} ayahs)');
      return;
    }

    await _loadQuranData();
    _isInitialized = true;
  }

  /// Clear existing data and reload from JSON
  Future<void> _clearAndReload() async {
    await _db.customStatement('DELETE FROM quran_ayah_table');
    await _db.customStatement('DELETE FROM quran_surah_table');
    await _loadQuranData();
  }

  /// Load Quran data from JSON asset
  Future<void> _loadQuranData() async {
    logger.log('📖 Loading Quran search data from JSON...');

    // Load from JSON
    final jsonString = await rootBundle.loadString('assets/quran/quran.json');
    final List<dynamic> surahs = jsonDecode(jsonString) as List<dynamic>;

    await _db.transaction(() async {
      for (final surah in surahs) {
        final surahNumber = surah['id'] as int;
        final surahName = surah['name'] as String;
        final transliteration = surah['transliteration'] as String;
        final revelationType = surah['type'] as String;
        final totalVerses = surah['total_verses'] as int;

        // Insert surah
        await _db.customInsert(
          '''INSERT OR REPLACE INTO quran_surah_table 
             (number, name, transliteration, revelation_type, total_verses) 
             VALUES (?, ?, ?, ?, ?)''',
          variables: [
            Variable.withInt(surahNumber),
            Variable.withString(surahName),
            Variable.withString(transliteration),
            Variable.withString(revelationType),
            Variable.withInt(totalVerses),
          ],
        );

        // Insert verses with normalizer version
        final verses = surah['verses'] as List<dynamic>;
        for (final verse in verses) {
          final verseNumber = verse['id'] as int;
          final text = verse['text'] as String;
          final textNormalized = ArabicNormalizer.normalize(text);

          await _db.customInsert(
            '''INSERT OR REPLACE INTO quran_ayah_table 
               (surah_number, number_in_surah, text, text_normalized, normalizer_version) 
               VALUES (?, ?, ?, ?, ?)''',
            variables: [
              Variable.withInt(surahNumber),
              Variable.withInt(verseNumber),
              Variable.withString(text),
              Variable.withString(textNormalized),
              Variable.withInt(_normalizerVersion),
            ],
          );
        }
      }
    });

    logger.log('📖 Quran search data loaded successfully (${surahs.length} surahs)');
  }

  /// Search for ayahs containing the keyword
  /// 
  /// [exactSearch] = true: Searches for the exact word (bounded by spaces or start/end)
  /// [exactSearch] = false: Searches for any ayah containing the keyword as substring
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  }) async {
    await initialize();

    final normalizedKeyword = ArabicNormalizer.normalize(keyword);
    final isArabic = ArabicNormalizer.containsArabic(keyword);
    
    // Extract the root/core of Arabic words by removing common prefixes/suffixes
    final searchTerms = _generateSearchVariants(normalizedKeyword);
    
    logger.log('🔍 Search: "$keyword" -> normalized: "$normalizedKeyword"');
    logger.log('🔍 Search variants: $searchTerms');

    // Build search conditions for all variants
    final conditions = <String>[];
    final variables = <Variable<Object>>[];
    
    for (final term in searchTerms) {
      if (exactSearch) {
        // Exact word match: word boundaries (space or start/end of text)
        conditions.add("(a.text_normalized LIKE ? OR a.text_normalized LIKE ? OR a.text_normalized LIKE ? OR a.text_normalized = ?)");
        variables.add(Variable.withString('% $term %')); // word in middle
        variables.add(Variable.withString('$term %'));   // word at start
        variables.add(Variable.withString('% $term'));   // word at end
        variables.add(Variable.withString(term));        // exact match
      } else {
        // Substring match
        conditions.add("a.text_normalized LIKE ?");
        variables.add(Variable.withString('%$term%'));
      }
    }
    
    final whereClause = conditions.join(' OR ');

    // Get total count
    final countResult = await _db.customSelect(
      '''SELECT COUNT(*) as count FROM quran_ayah_table a WHERE $whereClause''',
      variables: variables,
    ).getSingle();

    final totalCount = countResult.data['count'] as int;

    // Get paginated results - need to duplicate variables for the second query
    final resultsVariables = [...variables, Variable.withInt(limit), Variable.withInt(offset)];
    
    final results = await _db.customSelect(
      '''SELECT a.*, s.name as surah_name, s.transliteration, s.revelation_type, s.total_verses
         FROM quran_ayah_table a
         JOIN quran_surah_table s ON a.surah_number = s.number
         WHERE $whereClause
         ORDER BY a.surah_number, a.number_in_surah
         LIMIT ? OFFSET ?''',
      variables: resultsVariables,
    ).get();

    // Calculate global ayah numbers and additional metadata
    final ayahs = <SearchAyah>[];
    for (final row in results) {
      final surahNumber = row.data['surah_number'] as int;
      final numberInSurah = row.data['number_in_surah'] as int;

      // Calculate global ayah number (simplified calculation)
      final globalNumber = await _calculateGlobalAyahNumber(surahNumber, numberInSurah);

      // Calculate juz, page, etc. (approximate values based on standard Quran layout)
      final metadata = _calculateAyahMetadata(globalNumber);

      ayahs.add(SearchAyah(
        number: globalNumber,
        text: row.data['text'] as String,
        surah: SearchSurah(
          number: surahNumber,
          name: row.data['surah_name'] as String,
          englishName: row.data['transliteration'] as String,
          englishNameTranslation: row.data['transliteration'] as String,
          revelationType: row.data['revelation_type'] as String,
          numberOfAyahs: row.data['total_verses'] as int,
        ),
        numberInSurah: numberInSurah,
        juz: metadata['juz']!,
        manzil: metadata['manzil']!,
        page: metadata['page']!,
        ruku: metadata['ruku']!,
        hizbQuarter: metadata['hizbQuarter']!,
        sajda: false, // Can be enhanced later with sajda data
      ));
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
        surahs: [], // Not used in current implementation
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

  /// Calculate global ayah number from surah and verse number
  Future<int> _calculateGlobalAyahNumber(int surahNumber, int numberInSurah) async {
    // Get count of ayahs in previous surahs
    final result = await _db.customSelect(
      '''SELECT COALESCE(SUM(total_verses), 0) as total 
         FROM quran_surah_table WHERE number < ?''',
      variables: [Variable.withInt(surahNumber)],
    ).getSingle();

    return (result.data['total'] as int) + numberInSurah;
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

  /// Generate search variants for Arabic words
  /// Strips common prefixes/suffixes to find root-like matches
  List<String> _generateSearchVariants(String normalizedKeyword) {
    final variants = <String>{normalizedKeyword};
    
    // Common Arabic prefixes to strip
    const prefixes = [
      'ال',    // al- (the)
      'و',     // wa- (and)
      'ف',     // fa- (so/then)
      'ب',     // bi- (with/by)
      'ل',     // li- (for/to)
      'ك',     // ka- (like/as)
      'وال',   // wal- (and the)
      'فال',   // fal- (so the)
      'بال',   // bil- (with the)
      'لل',    // lil- (for the)
      'كال',   // kal- (like the)
    ];
    
    // Common Arabic suffixes to strip
    const suffixes = [
      'ون',    // -ūn (masculine plural)
      'ين',    // -īn (masculine plural/dual)
      'ات',    // -āt (feminine plural)
      'ان',    // -ān (dual)
      'ه',     // -h (his/her/it)
      'ها',    // -hā (her/it)
      'هم',    // -hum (them)
      'هن',    // -hunna (them feminine)
      'كم',    // -kum (you plural)
      'نا',    // -nā (us/our)
      'ي',     // -ī (my)
      'ك',     // -ka (your)
      'ا',     // -ā (alif ending)
      'ه',     // -ah (taa marbuta normalized)
    ];
    
    String core = normalizedKeyword;
    
    // Try stripping prefixes
    for (final prefix in prefixes) {
      if (core.startsWith(prefix) && core.length > prefix.length + 2) {
        final stripped = core.substring(prefix.length);
        variants.add(stripped);
        core = stripped;
        break; // Only strip one prefix
      }
    }
    
    // Try stripping suffixes from both original and prefix-stripped
    for (final variant in [...variants]) {
      for (final suffix in suffixes) {
        if (variant.endsWith(suffix) && variant.length > suffix.length + 2) {
          variants.add(variant.substring(0, variant.length - suffix.length));
        }
      }
    }
    
    // Filter out very short variants (less than 2 characters)
    return variants.where((v) => v.length >= 2).toList();
  }
}
