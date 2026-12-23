import 'package:furqan/features/reading/domain/tajweed_words.dart';
import 'package:sqflite/sqflite.dart';

import 'bundled_database.dart';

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
class TajweedLocalDataSource implements TajweedWords {
  final _database = BundledDatabase(
    'assets/quran/db/qpc-hafs-tajweed.db',
    version: 1,
  );
  Future<Database> get database => _database.open();

  /// Get a surah or an inclusive page range with Tajweed markers.
  /// Returns a map of ayahNumber -> list of words with Tajweed
  ///
  /// Example result:
  /// {
  ///   1: ["بِسۡمِ", "<rule class=ham_wasl>ٱ</rule>للَّهِ", ...]
  /// }
  @override
  Future<Map<int, List<String>>> getAyahsBySurah(
    int surahNumber, {
    int? start,
    int? end,
  }) async {
    final db = await database;

    final results = await db.query(
      'words',
      columns: ['ayah', 'text'],
      where: [
        'surah = ?',
        if (start != null) 'ayah >= ?',
        if (end != null) 'ayah <= ?',
      ].join(' AND '),
      whereArgs: [surahNumber, if (start != null) start, if (end != null) end],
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
      columns: ['text'],
      where: 'surah = ? AND ayah = ?',
      whereArgs: [surahNumber, ayahNumber],
      orderBy: 'word ASC',
    );

    if (results.isEmpty) return null;

    return results.map((row) => row['text'] as String).toList();
  }

  /// Close database connection
  Future<void> close() => _database.close();
}
