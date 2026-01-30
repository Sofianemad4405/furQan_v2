import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class TransliterationLocalDataSource {
  Database? _database;
  String? _databasePath;

  static const String _fileName = 'syllables-transliteration.db';
  static const String _assetPath = 'assets/syllables/$_fileName';

  Future<bool> isAvailable() async {
    final dbPath = await _getDatabasePath();
    final targetPath = p.join(dbPath, _fileName);
    return await File(targetPath).exists();
  }

  /// Get the path to the database directory
  Future<String> _getDatabasePath() async {
    if (_databasePath != null) return _databasePath!;

    final appDir = await getApplicationDocumentsDirectory();
    _databasePath = p.join(appDir.path, 'syllables_databases');

    // Create directory if it doesn't exist
    final dir = Directory(_databasePath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    return _databasePath!;
  }

  /// Copy database from assets to documents directory if not exists
  Future<String> _ensureDatabaseExists() async {
    final dbPath = await _getDatabasePath();
    final targetPath = p.join(dbPath, _fileName);

    // Check if file already exists
    if (await File(targetPath).exists()) {
      return targetPath;
    }

    // Copy from assets
    try {
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes, flush: true);
      log('✅ Copied transliteration database');
    } catch (e) {
      log('❌ Failed to copy transliteration database: $e');
      rethrow;
    }

    return targetPath;
  }

  /// Open the transliteration database
  Future<Database> _openDatabase() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    final dbPath = await _ensureDatabaseExists();
    _database = await openDatabase(dbPath, readOnly: true);
    return _database!;
  }

  /// Get transliteration for a specific ayah
  Future<String?> getTransliteration(int surahNo, int ayahNo) async {
    log(
      '🔄 TransliterationLocalDataSource: Getting transliteration for $surahNo:$ayahNo',
    );

    try {
      final db = await _openDatabase();

      final results = await db.query(
        'transliterations',
        columns: ['text'],
        where: 'sura = ? AND ayah = ?',
        whereArgs: [surahNo, ayahNo],
        limit: 1,
      );

      if (results.isEmpty) {
        log('⚠️ No transliteration found for ayah $surahNo:$ayahNo');
        return null;
      }

      final text = results.first['text'] as String?;
      log('✅ TransliterationLocalDataSource: Found transliteration');
      return text;
    } catch (e) {
      log(
        '❌ TransliterationLocalDataSource: Error getting transliteration: $e',
      );
      return null;
    }
  }

  /// Close database
  Future<void> dispose() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
