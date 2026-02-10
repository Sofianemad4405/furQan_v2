import 'dart:convert';
import 'dart:developer';
import 'dart:io';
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

  /// Get database instance
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDB('hadith.db');
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    // Check if database exists in internal storage
    final exists = await databaseExists(path);

    if (!exists) {
      log(
        '📦 [HadithDB] Database not found in storage, creating from JSON...',
      );
      try {
        await Directory(dirname(path)).create(recursive: true);
      } catch (e) {
        log('❌ [HadithDB] Error creating directory: $e');
      }
    }

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Create database tables
  Future<void> _createDB(Database db, int version) async {
    // This is only called if both asset copy fails AND the file doesn't exist
    log('📦 [HadithDB] Initializing empty database tables...');

    // Books/Collections table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS books (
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
      CREATE TABLE IF NOT EXISTS chapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        title_ar TEXT NOT NULL,
        title_en TEXT NOT NULL,
        FOREIGN KEY (book_id) REFERENCES books (id),
        UNIQUE(book_id, chapter_id)
      )
    ''');

    // Hadiths table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS hadiths (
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

    // Create indexes if they don't exist
    await _createIndexes(db);

    log('✅ [HadithDB] Database initialization complete');
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_chapters_book ON chapters (book_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_hadiths_book ON hadiths (book_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_hadiths_chapter ON hadiths (chapter_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_hadiths_book_chapter ON hadiths (book_id, chapter_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_hadiths_arabic_normalized ON hadiths (arabic_normalized)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_hadiths_text_en_normalized ON hadiths (text_en_normalized)',
    );
  }

  /// Handle database upgrades
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    log('📦 [HadithDB] Upgrading database from v$oldVersion to v$newVersion');
    // For now, simplicity: recreate indexes or add new columns if needed
    await _createIndexes(db);
  }

  /// Check if database is already populated
  Future<bool> isInitialized() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'hadith.db');
      return await File(path).exists();
    } catch (e) {
      return false;
    }
  }

  /// Initialize database from JSON files in assets/ahadith/
  Future<void> initializeFromJson({
    void Function(String collection, int current, int total)? onProgress,
  }) async {
    final db = await database;
    
    // Check if already populated
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM books'),
    );
    if (count != null && count > 0) {
      log('✅ [HadithDB] Database already populated with $count books');
      return;
    }

    log('📦 [HadithDB] Starting JSON import...');

    // Import all hadith collections from JSON files
    await _importFromJson(
      db,
      'assets/ahadith/by_book/the_9_books',
      [
        'bukhari',
        'muslim',
        'abudawud',
        'tirmidhi',
        'nasai',
        'ibnmajah',
        'malik',
        'ahmed',
        'darimi',
      ],
      onProgress: onProgress,
    );

    await _importFromJson(
      db,
      'assets/ahadith/by_book/other_books',
      [
        'riyad_assalihin',
        'bulugh_almaram',
        'aladab_almufrad',
        'shamail_muhammadiyah',
        'mishkat_almasabih',
      ],
      onProgress: onProgress,
    );

    await _importFromJson(
      db,
      'assets/ahadith/by_book/forties',
      [
        'nawawi40',
      ],
      onProgress: onProgress,
    );

    log('✅ [HadithDB] JSON import complete');
  }

  /// Import hadith data from JSON files
  Future<void> _importFromJson(
    Database db,
    String basePath,
    List<String> bookNames, {
    void Function(String collection, int current, int total)? onProgress,
  }) async {
    final total = bookNames.length;
    
    for (var i = 0; i < total; i++) {
      final bookName = bookNames[i];
      final path = '$basePath/$bookName.json';
      
      onProgress?.call(bookName, i + 1, total);
      log('📖 [HadithDB] Importing $bookName...');
      
      try {
        final jsonString = await rootBundle.loadString(path);
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        
        // Extract metadata
        final bookId = jsonData['id'] as int;
        final metadata = jsonData['metadata'] as Map<String, dynamic>;
        final arabicMeta = metadata['arabic'] as Map<String, dynamic>;
        final englishMeta = metadata['english'] as Map<String, dynamic>;
        
        // Insert book record
        await db.insert(
          'books',
          {
            'id': bookId,
            'name': bookName,
            'title_ar': arabicMeta['title'] ?? '',
            'title_en': englishMeta['title'] ?? '',
            'author_ar': arabicMeta['author'] ?? '',
            'author_en': englishMeta['author'] ?? '',
            'hadith_count': (jsonData['hadiths'] as List).length,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        
        // Insert chapters
        final chapters = jsonData['chapters'] as List;
        for (final chapter in chapters) {
          final chapterMap = chapter as Map<String, dynamic>;
          await db.insert(
            'chapters',
            {
              'chapter_id': chapterMap['id'],
              'book_id': chapterMap['bookId'],
              'title_ar': chapterMap['arabic'] ?? '',
              'title_en': chapterMap['english'] ?? '',
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        
        // Insert hadiths in batches for better performance
        final hadiths = jsonData['hadiths'] as List;
        final batch = db.batch();
        
        for (final hadith in hadiths) {
          final hadithMap = hadith as Map<String, dynamic>;
          final english = hadithMap['english'] as Map<String, dynamic>?;
          
          final arabicText = hadithMap['arabic'] as String? ?? '';
          final narratorEn = english?['narrator'] as String? ?? '';
          final textEn = english?['text'] as String? ?? '';
          
          batch.insert(
            'hadiths',
            {
              'hadith_id': hadithMap['id'],
              'id_in_book': hadithMap['idInBook'],
              'chapter_id': hadithMap['chapterId'],
              'book_id': hadithMap['bookId'],
              'arabic': arabicText,
              'arabic_normalized': ArabicNormalizer.normalize(arabicText),
              'narrator_en': narratorEn,
              'text_en': textEn,
              'text_en_normalized': textEn.toLowerCase(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        
        await batch.commit(noResult: true);
        log('✅ [HadithDB] Imported ${hadiths.length} hadiths from $bookName');
      } catch (e) {
        log('❌ [HadithDB] Error loading $bookName: $e');
      }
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
