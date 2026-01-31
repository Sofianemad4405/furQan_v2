import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:furqan/core/utils/arabic_normalizer.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Singleton class for managing the Hadith SQLite database
class HadithDatabase {
  static final HadithDatabase instance = HadithDatabase._init();
  static Database? _database;

  HadithDatabase._init();

  /// Database version - increment when schema changes
  static const int _dbVersion = 5;

  /// Key for tracking initialization status
  static const String _initKey = 'hadith_db_initialized_v$_dbVersion';

  // Existing collections list...
  static const List<String> _collections = [
    'bukhari',
    'muslim',
    'tirmidhi',
    'abudawud',
    'nasai',
    'ibnmajah',
    'malik',
    'ahmed',
    'darimi',
  ];

  /// Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hadith.db');
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Create database tables
  Future<void> _createDB(Database db, int version) async {
    log('📦 [HadithDB] Creating database tables...');

    // Books/Collections table
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        title_ar TEXT NOT NULL,
        title_en TEXT NOT NULL,
        author_ar TEXT,
        author_en TEXT,
        hadith_count INTEGER DEFAULT 0
      )
    ''');

    // Chapters table
    await db.execute('''
      CREATE TABLE chapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        title_ar TEXT NOT NULL,
        title_en TEXT NOT NULL,
        FOREIGN KEY (book_id) REFERENCES books (id),
        UNIQUE(book_id, chapter_id)
      )
    ''');

    // Index for faster chapter lookups
    await db.execute('CREATE INDEX idx_chapters_book ON chapters (book_id)');

    // Hadiths table
    await db.execute('''
      CREATE TABLE hadiths (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hadith_id INTEGER NOT NULL,
        id_in_book INTEGER NOT NULL,
        chapter_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        arabic TEXT NOT NULL,
        arabic_normalized TEXT,
        narrator_en TEXT,
        text_en TEXT,
        text_en_normalized TEXT,
        FOREIGN KEY (book_id) REFERENCES books (id),
        FOREIGN KEY (chapter_id) REFERENCES chapters (id),
        UNIQUE(book_id, hadith_id)
      )
    ''');

    // Indexes for faster queries
    await db.execute('CREATE INDEX idx_hadiths_book ON hadiths (book_id)');
    await db.execute(
      'CREATE INDEX idx_hadiths_chapter ON hadiths (chapter_id)',
    );
    await db.execute(
      'CREATE INDEX idx_hadiths_book_chapter ON hadiths (book_id, chapter_id)',
    );
    await db.execute(
      'CREATE INDEX idx_hadiths_arabic_normalized ON hadiths (arabic_normalized)',
    );
    await db.execute(
      'CREATE INDEX idx_hadiths_text_en_normalized ON hadiths (text_en_normalized)',
    );

    log('✅ [HadithDB] Database tables created successfully');
  }

  /// Handle database upgrades
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    log('📦 [HadithDB] Upgrading database from v$oldVersion to v$newVersion');

    // Drop old tables and indexes
    await db.execute('DROP TABLE IF EXISTS hadiths');
    await db.execute('DROP TABLE IF EXISTS chapters');
    await db.execute('DROP TABLE IF EXISTS books');
    await db.execute(
      'DROP TABLE IF EXISTS hadiths_fts',
    ); // Remove old FTS table if exists

    // Clear initialization flag for all previous versions to be safe
    final prefs = await SharedPreferences.getInstance();
    for (int i = 1; i <= oldVersion; i++) {
      await prefs.remove('hadith_db_initialized_v$i');
    }

    // Recreate tables
    await _createDB(db, newVersion);
  }

  /// Check if database is already populated
  Future<bool> isInitialized() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final prefFlag = prefs.getBool(_initKey) ?? false;

      // Also verify actual data in database to handle edge cases
      // where prefs were cleared but database still has data
      if (!prefFlag) {
        final db = await database;
        final result = await db.rawQuery('SELECT COUNT(*) as count FROM books');
        final count = result.first['count'] as int? ?? 0;
        if (count >= _collections.length) {
          // Database has all collections, mark as initialized
          await _markInitialized();
          return true;
        }
      }
      return prefFlag;
    } catch (e) {
      return false;
    }
  }

  /// Mark database as initialized
  Future<void> _markInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_initKey, true);
  }

  /// Initialize database with JSON data (call once on first launch)
  Future<void> initializeFromJson({
    void Function(String collection, int current, int total)? onProgress,
  }) async {
    if (await isInitialized()) {
      log('✅ [HadithDB] Database already initialized, skipping import');
      return;
    }

    log('📦 [HadithDB] Starting JSON to SQLite migration...');
    final db = await database;
    final stopwatch = Stopwatch()..start();

    try {
      for (int i = 0; i < _collections.length; i++) {
        final collection = _collections[i];
        onProgress?.call(collection, i + 1, _collections.length);
        await _importCollection(db, collection);
      }

      await _markInitialized();
      stopwatch.stop();
      log(
        '✅ [HadithDB] Migration completed in ${stopwatch.elapsedMilliseconds}ms',
      );
    } catch (e) {
      log('❌ [HadithDB] Migration failed: $e');
      rethrow;
    }
  }

  /// Import a single hadith collection
  Future<void> _importCollection(Database db, String collectionName) async {
    log('📖 [HadithDB] Importing $collectionName...');

    try {
      // Load JSON in chunks to avoid memory issues
      final jsonString = await rootBundle.loadString(
        'assets/quran/$collectionName.json',
      );

      final Map<String, dynamic> data = json.decode(jsonString);

      // Start transaction for batch insert
      await db.transaction((txn) async {
        // Insert book metadata
        final metadata = data['metadata'] as Map<String, dynamic>;
        final bookId = data['id'] as int;

        await txn.insert('books', {
          'id': bookId,
          'name': collectionName,
          'title_ar': metadata['arabic']['title'] ?? '',
          'title_en': metadata['english']['title'] ?? '',
          'author_ar': metadata['arabic']['author'] ?? '',
          'author_en': metadata['english']['author'] ?? '',
          'hadith_count': metadata['length'] ?? 0,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);

        // Insert chapters - use index+1 if id is null
        final chapters = data['chapters'] as List<dynamic>;
        final chapterBatch = txn.batch();

        for (int i = 0; i < chapters.length; i++) {
          final chapter = chapters[i];
          // Use chapter id if available, otherwise use index + 1
          final chapterId = chapter['id'] ?? (i + 1);

          chapterBatch.insert('chapters', {
            'chapter_id': chapterId,
            'book_id': chapter['bookId'] ?? bookId,
            'title_ar': chapter['arabic'] ?? '',
            'title_en': chapter['english'] ?? '',
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        await chapterBatch.commit(noResult: true);

        // Insert hadiths in batches of 500 for performance
        final hadiths = data['hadiths'] as List<dynamic>;
        const batchSize = 500;

        for (int i = 0; i < hadiths.length; i += batchSize) {
          final end = (i + batchSize < hadiths.length)
              ? i + batchSize
              : hadiths.length;
          final batch = txn.batch();

          for (int j = i; j < end; j++) {
            final hadith = hadiths[j];
            final english = hadith['english'] as Map<String, dynamic>?;
            final arabicText = hadith['arabic'] ?? '';
            final enText = english?['text'] ?? '';

            // Normalize texts for search
            final arabicNormalized = ArabicNormalizer.normalize(arabicText);
            final enNormalized = enText.toLowerCase();

            batch.insert('hadiths', {
              'hadith_id': hadith['id'] ?? (j + 1),
              'id_in_book': hadith['idInBook'] ?? (j + 1),
              'chapter_id': hadith['chapterId'] ?? 1,
              'book_id': hadith['bookId'] ?? bookId,
              'arabic': arabicText,
              'arabic_normalized': arabicNormalized,
              'narrator_en': english?['narrator'] ?? '',
              'text_en': enText,
              'text_en_normalized': enNormalized,
            }, conflictAlgorithm: ConflictAlgorithm.ignore);
          }

          await batch.commit(noResult: true);
        }
      });

      log('✅ [HadithDB] Imported $collectionName');
    } catch (e) {
      log('❌ [HadithDB] Error importing $collectionName: $e');
      rethrow;
    }
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Reset database (for debugging/testing)
  Future<void> reset() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hadith.db');

    await close();
    await deleteDatabase(path);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_initKey);

    _database = null;
    log('🗑️ [HadithDB] Database reset');
  }
}
