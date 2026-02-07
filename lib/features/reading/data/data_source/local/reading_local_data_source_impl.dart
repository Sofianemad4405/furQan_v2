import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';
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

  ReadingLocalDataSourceImpl({QuranDbDataSource? quranDb})
    : _quranDb = quranDb ?? sl<QuranDbDataSource>();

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

    // Load English translation (still from JSON - translations not in main DB)
    Map<String, dynamic> translationMap = {};
    try {
      final translationString = await rootBundle.loadString(
        'assets/quran/translation/en/en_translation_$surahNumber.json',
      );
      final Map<String, dynamic> translationData = json.decode(
        translationString,
      );
      translationMap = translationData['verse'] as Map<String, dynamic>? ?? {};
    } catch (e) {
      log('⚠️ Could not load translation for surah $surahNumber: $e');
    }

    // Fetch liked ayahs from local data source
    final likedAyahs = await _getLikedAyahsForSurah(surahIndex);

    // Build verses list from database rows
    // IMPORTANT: The DB starts at ayah 1 (no separate verse_0 for Bismillah)
    // But the JSON format had verse_0 as Bismillah and verse_1+ as actual ayahs
    // For Al-Fatiha, ayah 1 IS the Bismillah
    // For other surahs, we need to add Bismillah as verse 0 if not Surah 1 or 9

    final verses = <VerseModel>[];

    // Add Bismillah as verse 0 for surahs 2-114 (except 9 - At-Tawba has no Bismillah)
    if (surahNumber != 1 && surahNumber != 9) {
      verses.add(
        VerseModel(
          verseNumber: 0,
          text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          translation:
              'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
          isLiked: likedAyahs.contains(0),
        ),
      );
    }

    // Add all ayahs from the database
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
      final likedAyahsMap = await sl<LikedAyahsDataSource>().getLikedAyahs();

      // Check both padded and plain format since bookmarks may be stored either way
      // surahIndex could be "001" or "1" - check both
      final plainKey = int.parse(surahIndex).toString(); // "001" -> "1"
      final paddedKey = int.parse(
        surahIndex,
      ).toString().padLeft(3, '0'); // "1" -> "001"

      // Return whichever has data (prioritize exact match, then try other format)
      if (likedAyahsMap.containsKey(surahIndex)) {
        return likedAyahsMap[surahIndex] ?? [];
      } else if (likedAyahsMap.containsKey(plainKey)) {
        return likedAyahsMap[plainKey] ?? [];
      } else if (likedAyahsMap.containsKey(paddedKey)) {
        return likedAyahsMap[paddedKey] ?? [];
      }
      return [];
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
