import 'dart:developer';

import 'bundled_database.dart';

class TransliterationLocalDataSource {
  final _database = BundledDatabase(
    'assets/syllables/syllables-transliteration.db',
    version: 1,
    directory: 'syllables_databases',
  );
  Future<bool> isAvailable() => _database.isInstalled();

  /// Get transliteration for a specific ayah
  Future<String?> getTransliteration(int surahNo, int ayahNo) async {
    log(
      '🔄 TransliterationLocalDataSource: Getting transliteration for $surahNo:$ayahNo',
    );

    try {
      final db = await _database.open();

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
  Future<void> dispose() => _database.close();
}
