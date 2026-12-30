import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import '../../../domain/repo/reading_repo.dart' show VerseText;
import 'package:furqan/features/reading/data/data_source/local/english_translation.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/data/models/surah_meta_model.dart';
import 'package:furqan/features/reading/data/models/surah_model.dart';
import 'package:furqan/features/reading/data/models/verse_model.dart';

/// Implementation of ReadingLocalDataSource that uses the SQLite Quraan.db
/// instead of individual JSON files for ayah text.
///
/// This provides better performance and smaller app size.
class ReadingLocalDataSourceImpl implements ReadingLocalDataSource {
  final QuranDbDataSource _quranDb;

  final BookmarkRepository _bookmarks;
  ReadingLocalDataSourceImpl(this._quranDb, this._bookmarks);

  @override
  Future<VerseText?> getAyah(int surahNumber, int ayahNumber) async {
    final row = await _quranDb.getAyah(surahNumber, ayahNumber);
    return row == null
        ? null
        : (surahNameArabic: row.surahNameArabic, ayahText: row.ayahText);
  }

  @override
  Future<SurahModel> getSurah(String surahIndex) async {
    // Convert to int to remove leading zeros (e.g., "002" -> "2")
    final surahNumber = int.parse(surahIndex);

    // Load Arabic text from SQLite database
    final ayahRows = await _quranDb.getAyahsBySurah(surahNumber);

    if (ayahRows.isEmpty) {
      log('⚠️ No ayahs found for surah $surahNumber in database');
      throw Exception('Surah $surahNumber not found in database');
    }

    final translationMap = await loadEnglishTranslation(surahNumber);

    // Fetch liked ayahs from local data source
    final likedAyahs = await _getLikedAyahsForSurah(surahIndex);

    // Build verses list from database rows
    // The DB starts at ayah 1 - no Bismillah injection needed.
    // This matches MushafTextRepository for consistent indexing across features.
    // Ayah 1 will be at index 0, ayah 2 at index 1, etc.

    final verses = <VerseModel>[];

    // Add all ayahs from the database (no Bismillah injection)
    for (final row in ayahRows) {
      final verseKey = 'verse_${row.ayahNumber}';
      final translation = translationMap[verseKey]?.toString() ?? '';

      verses.add(
        VerseModel(
          verseNumber: row.ayahNumber,
          text: row.ayahText,
          translation: translation,
          isLiked: likedAyahs.contains(row.ayahNumber),
        ),
      );
    }

    // Get surah metadata for the name and index
    final surahNameArabic = ayahRows.first.surahNameArabic;

    return SurahModel(
      index: surahNumber.toString().padLeft(3, '0'),
      name: surahNameArabic,
      verses: verses,
      count: ayahRows
          .length, // This is the actual ayah count (not including verse_0)
      likedAyahs: likedAyahs,
    );
  }

  Future<List<int>> _getLikedAyahsForSurah(String surahIndex) async {
    try {
      final likedAyahsMap = await _bookmarks.getLikedAyahs();

      return likedAyahsMap[int.parse(surahIndex).toString()] ?? [];
    } catch (e) {
      log('🔴 Error fetching liked ayahs locally: $e');
      return [];
    }
  }

  @override
  Future<List<SurahMetaModel>> getAllSurahMeta() async {
    try {
      // Still use surah.json for metadata (English names, revelation type, etc.)
      // The Quraan.db only has Arabic names
      final jsonString = await rootBundle.loadString('assets/quran/surah.json');
      final List list = json.decode(jsonString);
      return list.map((e) => SurahMetaModel.fromJson(e)).toList();
    } on Exception catch (e) {
      log("Error loading surah meta: ${e.toString()}");
      return [];
    }
  }
}
