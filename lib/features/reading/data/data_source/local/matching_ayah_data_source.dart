import 'dart:developer';

import 'package:furqan/features/reading/domain/entities/similar_ayah_model.dart';

import 'bundled_database.dart';

class MatchingAyahLocalDataSource {
  final _database = BundledDatabase(
    'assets/matching_sqlites/matching-ayah.db',
    version: 1,
    directory: 'quran_databases',
  );
  Future<void> init() async {
    await _database.open();
  }

  Future<List<SimilarAyahModel>> getSimilarAyahs(
    int surahNo,
    int ayahNo,
  ) async {
    try {
      final db = await _database.open();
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

  Future<void> dispose() => _database.close();
}
