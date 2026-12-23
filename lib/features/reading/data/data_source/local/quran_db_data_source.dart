import 'dart:developer';

import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:sqflite/sqflite.dart';

import 'bundled_database.dart';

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
  final BundledDatabase _database;
  static const String _tableName = 'ALL';
  Future<List<QuranAyahRow>>? _allAyahs;
  final _bySurah = <int, List<QuranAyahRow>>{};

  QuranDbDataSource({Database? database})
    : _database = BundledDatabase(
        'assets/quran/db/Quraan.db',
        version: 3,
        directory: 'quran_databases',
        database: database,
      );

  /// Initialize the database (call on app startup) and warm the shared
  /// synchronous verse cache in [QuranDataService].
  Future<void> init() async {
    final rows = await getAllAyahs();
    populateVerseCache({
      for (final row in rows)
        '${row.surahNumber}:${row.ayahNumber}': row.ayahText,
    });
  }

  /// Get all 6,236 ayahs ordered by surah and ayah number.
  /// Cached in memory after the first read.
  Future<List<QuranAyahRow>> getAllAyahs() => _allAyahs ??= _readAllAyahs();

  Future<List<QuranAyahRow>> _readAllAyahs() async {
    try {
      final db = await _database.open();
      final results = await db.query(
        _tableName,
        orderBy: 'SURA_num ASC, AYA_num ASC',
      );
      final rows = results.map(QuranAyahRow.fromMap).toList();
      for (final row in rows) {
        (_bySurah[row.surahNumber] ??= []).add(row);
      }
      return List.unmodifiable(rows);
    } catch (_) {
      _allAyahs = null;
      rethrow;
    }
  }

  /// Get all ayahs for a specific surah
  Future<List<QuranAyahRow>> getAyahsBySurah(int surahNumber) async {
    try {
      await getAllAyahs();
      return List.of(_bySurah[surahNumber] ?? const []);
    } catch (e) {
      log('❌ QuranDB: Error getting ayahs for surah $surahNumber: $e');
      return [];
    }
  }

  /// Get a single ayah by surah and ayah number
  Future<QuranAyahRow?> getAyah(int surahNumber, int ayahNumber) async {
    try {
      // Topic and matching screens resolve many references in a row.
      final cached = _bySurah[surahNumber];
      if (cached != null) {
        return cached.where((row) => row.ayahNumber == ayahNumber).firstOrNull;
      }
      final db = await _database.open();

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
      final db = await _database.open();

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
      final db = await _database.open();

      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM "$_tableName" WHERE SURA_num = ?',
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
      final db = await _database.open();

      final results = await db.rawQuery(
        'SELECT DISTINCT SURA_num, SURA FROM "$_tableName" ORDER BY SURA_num ASC',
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
      final db = await _database.open();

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
    // Let an in-flight read finish before invalidating its grouped rows.
    try {
      await _allAyahs;
    } finally {
      _allAyahs = null;
      _bySurah.clear();
      await _database.close();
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
