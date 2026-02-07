import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io';

/// Data source for reading Quran text in Uthmani script from SQLite database
/// Database path: assets/rasm_sqlites/uthmani-simple.db
///
/// Database schema:
/// CREATE TABLE words (
///   id INTEGER,
///   location TEXT,     -- Format: "surah:ayah:word" e.g., "1:1:1"
///   surah INTEGER,
///   ayah INTEGER,
///   word INTEGER,
///   text TEXT          -- The actual word text in Uthmani script
/// );
class UthmaniLocalDataSource {
  static const String _dbAssetPath = 'assets/rasm_sqlites/uthmani-simple.db';
  static const String _dbName = 'uthmani-simple.db';

  Database? _database;

  /// Get database instance, copying from assets if needed
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database by copying from assets to app directory
  Future<Database> _initDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = path.join(documentsDir.path, _dbName);

    // Check if database exists
    final dbFile = File(dbPath);
    if (!await dbFile.exists()) {
      log('📖 Copying Uthmani database from assets...');

      // Copy from assets
      final data = await rootBundle.load(_dbAssetPath);
      final bytes = data.buffer.asUint8List();
      await dbFile.writeAsBytes(bytes, flush: true);

      log('✅ Uthmani database copied to: $dbPath');
    }

    return openDatabase(dbPath, readOnly: true);
  }

  /// Get all ayahs for a specific surah
  /// Returns a map of ayahNumber -> list of words
  Future<Map<int, List<String>>> getAyahsForSurah(int surahNumber) async {
    try {
      final db = await database;

      final results = await db.query(
        'words',
        where: 'surah = ?',
        whereArgs: [surahNumber],
        orderBy: 'ayah, word',
      );

      final Map<int, List<String>> ayahMap = {};

      for (final row in results) {
        final ayah = row['ayah'] as int;
        final word = row['text'] as String;

        // Skip verse number markers (single digits like ١, ٢, etc.)
        if (_isVerseNumber(word)) continue;

        if (!ayahMap.containsKey(ayah)) {
          ayahMap[ayah] = [];
        }
        ayahMap[ayah]!.add(word);
      }

      return ayahMap;
    } catch (e) {
      log('❌ Error getting ayahs for surah $surahNumber: $e');
      rethrow;
    }
  }

  /// Get the full text of a specific ayah
  Future<String> getAyahText(int surahNumber, int ayahNumber) async {
    try {
      final db = await database;

      final results = await db.query(
        'words',
        columns: ['text'],
        where: 'surah = ? AND ayah = ?',
        whereArgs: [surahNumber, ayahNumber],
        orderBy: 'word',
      );

      final words = results
          .map((row) => row['text'] as String)
          .where((word) => !_isVerseNumber(word))
          .toList();

      return words.join(' ');
    } catch (e) {
      log('❌ Error getting ayah $surahNumber:$ayahNumber: $e');
      rethrow;
    }
  }

  /// Get all surahs with their ayah counts
  Future<Map<int, int>> getSurahAyahCounts() async {
    try {
      final db = await database;

      final results = await db.rawQuery('''
        SELECT surah, MAX(ayah) as max_ayah
        FROM words
        GROUP BY surah
        ORDER BY surah
      ''');

      final Map<int, int> counts = {};
      for (final row in results) {
        counts[row['surah'] as int] = row['max_ayah'] as int;
      }

      return counts;
    } catch (e) {
      log('❌ Error getting surah ayah counts: $e');
      rethrow;
    }
  }

  /// Get the total number of surahs
  Future<int> getSurahCount() async {
    try {
      final db = await database;

      final results = await db.rawQuery('''
        SELECT COUNT(DISTINCT surah) as count FROM words
      ''');

      return results.first['count'] as int;
    } catch (e) {
      log('❌ Error getting surah count: $e');
      return 114; // Default Quran surah count
    }
  }

  /// Check if a word is a verse number marker
  bool _isVerseNumber(String word) {
    // Arabic verse number markers (Eastern Arabic numerals enclosed in special characters)
    // They're typically just the number like ١, ٢, ١٢, etc.
    final arabicNumerals = RegExp(r'^[٠١٢٣٤٥٦٧٨٩]+$');
    return arabicNumerals.hasMatch(word.trim());
  }

  /// Close the database connection
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
