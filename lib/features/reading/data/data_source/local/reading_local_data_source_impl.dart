import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/data/models/surah_meta_model.dart';
import 'package:furqan/features/reading/data/models/surah_model.dart';

class ReadingLocalDataSourceImpl implements ReadingLocalDataSource {
  @override
  Future<SurahModel> getSurah(String surahIndex) async {
    // Convert to int to remove leading zeros (e.g., "002" -> "2")
    final surahNumber = int.parse(surahIndex);

    // Load Arabic text
    final jsonString = await rootBundle.loadString(
      'assets/quran/surah/surah_$surahNumber.json',
    );

    // Load English translation
    final translationString = await rootBundle.loadString(
      'assets/quran/translation/en/en_translation_$surahNumber.json',
    );

    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    final Map<String, dynamic> translationMap = json.decode(translationString);

    // Fetch liked ayahs from local data source
    final likedAyahs = await _getLikedAyahsForSurah(surahIndex);

    return SurahModel.fromJson(
      jsonMap,
      likedAyahs: likedAyahs,
      translationJson: translationMap,
    );
  }

  Future<List<int>> _getLikedAyahsForSurah(String surahIndex) async {
    try {
      final likedAyahsMap = await sl<LikedAyahsDataSource>().getLikedAyahs();
      
      // Check both padded and plain format since bookmarks may be stored either way
      // surahIndex could be "001" or "1" - check both
      final plainKey = int.parse(surahIndex).toString(); // "001" -> "1"
      final paddedKey = int.parse(surahIndex).toString().padLeft(3, '0'); // "1" -> "001"
      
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
      final jsonString = await rootBundle.loadString('assets/quran/surah.json');
      final List list = json.decode(jsonString);
      return list.map((e) => SurahMetaModel.fromJson(e)).toList();
    } on Exception catch (e) {
      log("Error loading surah meta: ${e.toString()}");
      return [];
    }
  }
}
