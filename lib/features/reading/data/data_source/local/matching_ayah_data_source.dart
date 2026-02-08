import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:furqan/features/reading/data/models/similar_ayah_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class MatchingAyahLocalDataSource {
  Database? _database;
  String? _databasePath;

  static const String _fileName = 'matching-ayah.db';
  static const String _assetPath = 'assets/matching_sqlites/$_fileName';

  Future<void> init() async {
    await _openDatabase();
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
      return targetPath;
    }

    try {
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes, flush: true);
      log('✅ Copied matching ayah database');
    } catch (e) {
      log('❌ Failed to copy matching ayah database: $e');
      rethrow;
    }

    return targetPath;
  }

  Future<Database> _openDatabase() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    final dbPath = await _ensureDatabaseExists();
    _database = await openDatabase(dbPath, readOnly: true);
    return _database!;
  }

  Future<List<SimilarAyahModel>> getSimilarAyahs(
    int surahNo,
    int ayahNo,
  ) async {
    try {
      final db = await _openDatabase();
      final verseKey = '$surahNo:$ayahNo';
      final paddedKey =
          '${surahNo.toString().padLeft(3, '0')}:${ayahNo.toString().padLeft(3, '0')}';

      final results = await db.query(
        'similar_ayahs',
        where: 'verse_key = ? OR verse_key = ?',
        whereArgs: [verseKey, paddedKey],
        orderBy: 'score DESC',
      );

      return results.map((map) => SimilarAyahModel.fromMap(map)).toList();
    } catch (e) {
      log('❌ Error getting similar ayahs: $e');
      return [];
    }
  }

  Future<void> dispose() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
