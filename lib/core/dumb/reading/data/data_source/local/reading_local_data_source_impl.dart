import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/core/dumb/reading/data/models/surah_meta_model.dart';
import 'package:furqan/core/dumb/reading/data/models/surah_model.dart';
import 'package:furqan/core/dumb/reading/data/models/verse_audio_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReadingLocalDataSourceImpl implements ReadingLocalDataSource {
  final supabase = sl<SupabaseClient>();
  @override
  Future<SurahModel> getSurah(String surahIndex) async {
    // Convert to int to remove leading zeros (e.g., "002" -> "2")
    final surahNumber = int.parse(surahIndex);

    // Load Arabic text
    final jsonString = await rootBundle.loadString(
      'assets/quran/surah/surah_$surahNumber.json',
      //assets/quran/surah/surah_1.json
    );
    log("jsonString $jsonString");

    // Load English translation
    final translationString = await rootBundle.loadString(
      'assets/quran/translation/en/en_translation_$surahNumber.json',
    );

    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    final Map<String, dynamic> translationMap = json.decode(translationString);
    final likedAyahs = await _getLikedAyahsForSurah(surahIndex);

    return SurahModel.fromJson(
      jsonMap,
      likedAyahs: likedAyahs,
      translationJson: translationMap,
    );
  }

  Future<List<int>> _getLikedAyahsForSurah(String surahIndex) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return [];
    }

    final response = await supabase
        .from('user_progress')
        .select('liked_ayahs')
        .eq('user_id', user.id)
        .single();

    final Map<String, dynamic> likedMap = Map<String, dynamic>.from(
      response['liked_ayahs'] ?? {},
    );

    final List<dynamic> ayahs = likedMap[surahIndex] ?? [];

    return ayahs.cast<int>();
  }

  // Load audio info from assets/quran/audio/001/index.json
  @override
  Future<VerseAudioModel> getVerseAudio(
    String surahIndex,
    int verseNumber,
  ) async {
    // Convert to int to remove leading zeros, then format back with leading zeros
    final surahNumber = int.parse(surahIndex);
    final surahFormatted = surahNumber.toString().padLeft(3, '0');

    // Load the index.json file for this surah
    final indexJsonString = await rootBundle.loadString(
      'assets/quran/audio/$surahFormatted/index.json',
    );

    final Map<String, dynamic> indexJson = json.decode(indexJsonString);
    final Map<String, dynamic> verseMap = Map<String, dynamic>.from(
      indexJson['verse'],
    );

    final verseKey = 'verse_$verseNumber';
    final verseData = verseMap[verseKey];

    if (verseData == null) {
      throw Exception('Verse $verseNumber not found in surah $surahFormatted');
    }

    final fileName = verseData['file'];
    final audioPath = 'assets/quran/audio/$surahFormatted/$fileName';

    return VerseAudioModel(
      verseNumber: verseNumber,
      fileName: fileName,
      path: audioPath,
    );
  }

  @override
  Future<List<SurahMetaModel>> getAllSurahMeta() async {
    try {
      final jsonString = await rootBundle.loadString('assets/quran/surah.json');
      // assets/quran/surah.json

      final List list = json.decode(jsonString);
      log("konda ${list.toString()}");

      return list.map((e) => SurahMetaModel.fromJson(e)).toList();
    } on Exception catch (e) {
      log("papa ${e.toString()}");
      return [];
    }
  }
}
