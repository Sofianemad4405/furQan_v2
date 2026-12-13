import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// Data source for accessing the main Quran database (Quraan.db)
/// This replaces the individual JSON files in assets/quran/surah/
///
/// Database Schema:
/// Table: ALL
/// Columns:
///   - SURA_num (INTEGER): Surah number (1-114)
///   - SURA (TEXT): Surah name in Arabic
///   - AYA_num (INTEGER): Ayah number within the surah (1-based)
///   - AYA (TEXT): The ayah text in Arabic (includes inline number markers)
class QuranDbDataSource {
  Database? _database;
  String? _databasePath;
  List<QuranAyahRow>? _allAyahsCache;

  QuranDbDataSource({Database? database}) : _database = database;

  static const String _fileName = 'Quraan.db';
  static const String _assetPath = 'assets/quran/db/$_fileName';
  static const String _tableName = 'ALL';
  static const int _expectedDbVersion = 2;

  /// Initialize the database (call on app startup) and warm the shared
  /// synchronous verse cache in [QuranDataService].
  Future<void> init() async {
    await _openDatabase();
    final rows = await getAllAyahs();
    populateVerseCache({
      for (final row in rows) '${row.surahNumber}:${row.ayahNumber}': row.ayahText,
    });
  }

  Future<String> _getDatabasePath() async {
    if (_databasePath != null) return _databasePath!;

    final appDir = await getApplicationDocumentsDirectory();
    _databasePath = p.join(appDir.path, 'quran_databases');

    final dir = Directory(_databasePath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    return _databasePath!;
  }

  Future<String> _ensureDatabaseExists() async {
    final dbPath = await _getDatabasePath();
    final targetPath = p.join(dbPath, _fileName);

    if (await File(targetPath).exists()) {
      if (await _isDatabaseCurrent(targetPath)) {
        return targetPath;
      }
      log('🔄 QuranDB: Upgrading cached Quran database to v$_expectedDbVersion');
    }

    try {
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes, flush: true);
      log('✅ QuranDB: Copied Quran database to $targetPath');
    } catch (e) {
      log('❌ QuranDB: Failed to copy Quran database: $e');
      rethrow;
    }

    return targetPath;
  }

  Future<bool> _isDatabaseCurrent(String dbPath) async {
    Database? db;
    try {
      db = await openDatabase(dbPath, readOnly: true);
      final result = await db.rawQuery('PRAGMA user_version');
      final version = result.first.values.first as int? ?? 0;
      return version >= _expectedDbVersion;
    } catch (_) {
      return false;
    } finally {
      await db?.close();
    }
  }

  Future<Database> _openDatabase() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    final dbPath = await _ensureDatabaseExists();
    _database = await openDatabase(dbPath, readOnly: true);
    log('✅ QuranDB: Database opened successfully');
    return _database!;
  }

  /// Get all 6,236 ayahs ordered by surah and ayah number.
  /// Cached in memory after the first read.
  Future<List<QuranAyahRow>> getAllAyahs() async {
    if (_allAyahsCache != null) return _allAyahsCache!;
    try {
      final db = await _openDatabase();
      final results = await db.query(
        _tableName,
        orderBy: 'SURA_num ASC, AYA_num ASC',
      );
      _allAyahsCache = results.map((map) => QuranAyahRow.fromMap(map)).toList();
      return _allAyahsCache!;
    } catch (e) {
      log('❌ QuranDB: Error loading all ayahs: $e');
      return [];
    }
  }

  /// Get all ayahs for a specific surah
  /// Returns a list of maps with keys: SURA_num, SURA, AYA_num, AYA
  Future<List<QuranAyahRow>> getAyahsBySurah(int surahNumber) async {
    try {
      final db = await _openDatabase();

      final results = await db.query(
        _tableName,
        where: 'SURA_num = ?',
        whereArgs: [surahNumber],
        orderBy: 'AYA_num ASC',
      );

      return results.map((map) => QuranAyahRow.fromMap(map)).toList();
    } catch (e) {
      log('❌ QuranDB: Error getting ayahs for surah $surahNumber: $e');
      return [];
    }
  }

  /// Get a single ayah by surah and ayah number
  Future<QuranAyahRow?> getAyah(int surahNumber, int ayahNumber) async {
    try {
      final db = await _openDatabase();

      final results = await db.query(
        _tableName,
        where: 'SURA_num = ? AND AYA_num = ?',
        whereArgs: [surahNumber, ayahNumber],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return QuranAyahRow.fromMap(results.first);
    } catch (e) {
      log('❌ QuranDB: Error getting ayah $surahNumber:$ayahNumber: $e');
      return null;
    }
  }

  /// Get a range of ayahs within a surah
  Future<List<QuranAyahRow>> getAyahRange(
    int surahNumber,
    int startAyah,
    int endAyah,
  ) async {
    try {
      final db = await _openDatabase();

      final results = await db.query(
        _tableName,
        where: 'SURA_num = ? AND AYA_num >= ? AND AYA_num <= ?',
        whereArgs: [surahNumber, startAyah, endAyah],
        orderBy: 'AYA_num ASC',
      );

      return results.map((map) => QuranAyahRow.fromMap(map)).toList();
    } catch (e) {
      log('❌ QuranDB: Error getting ayah range: $e');
      return [];
    }
  }

  /// Get the total number of ayahs in a surah
  Future<int> getAyahCount(int surahNumber) async {
    try {
      final db = await _openDatabase();

      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM $_tableName WHERE SURA_num = ?',
        [surahNumber],
      );

      return result.first['count'] as int? ?? 0;
    } catch (e) {
      log('❌ QuranDB: Error getting ayah count: $e');
      return 0;
    }
  }

  /// Get distinct surah info (number and Arabic name)
  Future<List<SurahBasicInfo>> getAllSurahInfo() async {
    try {
      final db = await _openDatabase();

      final results = await db.rawQuery(
        'SELECT DISTINCT SURA_num, SURA FROM $_tableName ORDER BY SURA_num ASC',
      );

      return results.map((map) => SurahBasicInfo.fromMap(map)).toList();
    } catch (e) {
      log('❌ QuranDB: Error getting surah info: $e');
      return [];
    }
  }

  /// Search for ayahs containing specific text
  Future<List<QuranAyahRow>> searchAyahs(
    String query, {
    int limit = 100,
  }) async {
    try {
      final db = await _openDatabase();

      final results = await db.query(
        _tableName,
        where: 'AYA LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: 'SURA_num ASC, AYA_num ASC',
        limit: limit,
      );

      return results.map((map) => QuranAyahRow.fromMap(map)).toList();
    } catch (e) {
      log('❌ QuranDB: Error searching ayahs: $e');
      return [];
    }
  }

  /// Close the database
  Future<void> dispose() async {
    _allAyahsCache = null;
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
      log('✅ QuranDB: Database closed');
    }
  }
}

/// Represents a single row from the Quran database
class QuranAyahRow {
  final int surahNumber;
  final String surahNameArabic;
  final int ayahNumber;
  final String ayahText;

  QuranAyahRow({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.ayahNumber,
    required this.ayahText,
  });

  factory QuranAyahRow.fromMap(Map<String, dynamic> map) {
    // Clean the ayah text - remove the inline number markers like "(1) "
    String rawText = map['AYA'] as String? ?? '';
    // The DB has text like "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ (1) "
    // We need to strip the trailing " (N) " pattern
    rawText = rawText.replaceAll(RegExp(r'\s*\(\d+\)\s*$'), '');

    return QuranAyahRow(
      surahNumber: map['SURA_num'] as int? ?? 0,
      surahNameArabic: map['SURA'] as String? ?? '',
      ayahNumber: map['AYA_num'] as int? ?? 0,
      ayahText: rawText.trim(),
    );
  }

  @override
  String toString() => 'QuranAyahRow(surah: $surahNumber, ayah: $ayahNumber)';
}

/// Basic surah info from the database
class SurahBasicInfo {
  final int surahNumber;
  final String nameArabic;

  SurahBasicInfo({required this.surahNumber, required this.nameArabic});

  factory SurahBasicInfo.fromMap(Map<String, dynamic> map) {
    return SurahBasicInfo(
      surahNumber: map['SURA_num'] as int? ?? 0,
      nameArabic: map['SURA'] as String? ?? '',
    );
  }
}
