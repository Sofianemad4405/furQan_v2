import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io';

/// Data source for reading Quran text with Tajweed markers from SQLite database
/// Database path: assets/quran/db/qpc-hafs-tajweed.db
///
/// Database schema:
/// CREATE TABLE words (
///   id INTEGER,
///   location TEXT,     -- Format: "surah:ayah:word" e.g., "1:1:1"
///   surah INTEGER,
///   ayah INTEGER,
///   word INTEGER,
///   text TEXT          -- The actual word text with Tajweed markers (e.g., <rule class=madda_normal>ـٰ</rule>)
/// );
class TajweedLocalDataSource {
  static const String _dbAssetPath = 'assets/quran/db/qpc-hafs-tajweed.db';
  static const String _dbName = 'qpc-hafs-tajweed.db';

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
      log('📖 Copying Tajweed database from assets...');

      // Copy from assets
      final data = await rootBundle.load(_dbAssetPath);
      final bytes = data.buffer.asUint8List();
      await dbFile.writeAsBytes(bytes, flush: true);

      log('✅ Tajweed database copied to: $dbPath');
    }

    return openDatabase(dbPath, readOnly: true);
  }

  /// Get all ayahs for a specific surah with Tajweed markers
  /// Returns a map of ayahNumber -> list of words with Tajweed
  ///
  /// Example result:
  /// {
  ///   1: ["بِسۡمِ", "<rule class=ham_wasl>ٱ</rule>للَّهِ", ...]
  /// }
  Future<Map<int, List<String>>> getAyahsBySurah(int surahNumber) async {
    final db = await database;

    final results = await db.query(
      'words',
      where: 'surah = ?',
      whereArgs: [surahNumber],
      orderBy: 'ayah ASC, word ASC',
    );

    final Map<int, List<String>> ayahMap = {};

    for (final row in results) {
      final ayahNumber = row['ayah'] as int;
      final wordText = row['text'] as String;

      if (!ayahMap.containsKey(ayahNumber)) {
        ayahMap[ayahNumber] = [];
      }
      ayahMap[ayahNumber]!.add(wordText);
    }

    return ayahMap;
  }

  /// Get a single ayah with Tajweed markers
  /// Returns a list of words for the specified ayah
  Future<List<String>?> getAyah(int surahNumber, int ayahNumber) async {
    final db = await database;

    final results = await db.query(
      'words',
      where: 'surah = ? AND ayah = ?',
      whereArgs: [surahNumber, ayahNumber],
      orderBy: 'word ASC',
    );

    if (results.isEmpty) return null;

    return results.map((row) => row['text'] as String).toList();
  }

  /// Close database connection
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
