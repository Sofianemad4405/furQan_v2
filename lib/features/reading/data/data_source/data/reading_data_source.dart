import 'dart:developer';
import 'package:furqan/features/reading/data/data_source/data/local_tafsir_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/data/models/surah_model.dart'
    as local_model;
import 'package:furqan/features/reading/data/models/surah_meta_model.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/core/models/external_models/audio_model.dart';
import 'package:furqan/core/models/external_models/surah_base.dart';
import 'package:furqan/core/models/external_models/surah_model.dart';
import 'package:furqan/core/network/retrofit_client.dart';
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';
import 'package:furqan/features/reading/data/data_source/local/transliteration_local_data_source.dart';

abstract class ReadingDataSource {
  Future<List<SurahBase>> getSurahs();
  Future<SurahModel> getSurahWithAudioAndTranslation(int surahNo);
  Future<Map<String, AudioModel>> getVerseAudio(int surahNo, int ayahNo);
  Future<VerseTafsirEntity> getVerseTafsir(
    int tafseerId,
    int surahNo,
    int ayahNumber,
  );
  Future<List<TafsirProviderEntity>> getTafsirProviders();
  Future<Map<String, String>> getAvailableReciters();
  Future<String?> getTransliteration(int surahNo, int ayahNo);
  Future<bool> getTransliterationAvailable();
}

class ReadingDataSourceImpl implements ReadingDataSource {
  final ApiService _api;
  final LocalTafsirDataSource _localTafsirDataSource;
  final TransliterationLocalDataSource _transliterationLocalDataSource;
  final ReadingLocalDataSource _readingLocalDataSource;

  ReadingDataSourceImpl(
    this._api,
    this._localTafsirDataSource,
    this._transliterationLocalDataSource,
    this._readingLocalDataSource,
  );
  @override
  Future<List<SurahBase>> getSurahs() async {
    try {
      final response = await _api.getSurahs();
      return response;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<SurahModel> getSurahWithAudioAndTranslation(int surahNo) async {
    try {
      final local_model.SurahModel localSurah = await _readingLocalDataSource
          .getSurah(surahNo.toString());

      final metaList = await _readingLocalDataSource.getAllSurahMeta();
      final meta = metaList.firstWhere(
        (m) => int.tryParse(m.index) == surahNo,
        orElse: () => metaList.first,
      );

      return SurahModel(
        surahNo: surahNo,
        surahName: localSurah.name,
        surahNameArabic: meta.titleAr,
        surahNameArabicLong: meta.titleAr,
        surahNameTranslation: meta.titleEn,
        revelationPlace: meta.place,
        totalAyah: localSurah.count,
        audio: {},
        english: localSurah.verses.map((v) => v.translation).toList(),
        arabic1: localSurah.verses.map((v) => v.text).toList(),
        arabic2: [],
        bengali: [],
        urdu: [],
        turkish: [],
        uzbek: [],
      );
    } catch (e) {
      log('❌ ReadingDataSource: Error getting local surah: $e');
      throw Exception(e.toString());
    }
  }

  @override
  Future<Map<String, AudioModel>> getVerseAudio(int surahNo, int ayahNo) async {
    try {
      final response = await _api.getVerseAudio(surahNo, ayahNo);
      return response;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<VerseTafsirEntity> getVerseTafsir(
    int tafseerId,
    int surahNo,
    int ayahNumber,
  ) async {
    log(
      "🔄 ReadingDataSource: Getting local tafsir for $surahNo:$ayahNumber (tafsir ID: $tafseerId)",
    );

    try {
      final response = await _localTafsirDataSource.getVerseTafsir(
        tafseerId,
        surahNo,
        ayahNumber,
      );

      log("✅ Response received from local tafsir");
      return response;
    } catch (e, stack) {
      log("❌ Local Tafsir Error: ${e.toString()}");
      log("📋 Stack trace: $stack");
      throw Exception("Failed to fetch tafsir: ${e.toString()}");
    }
  }

  @override
  Future<List<TafsirProviderEntity>> getTafsirProviders() async {
    try {
      log("🔄 ReadingDataSource: Getting local tafsir providers...");

      final response = await _localTafsirDataSource.getTafsirProviders();

      log("✅ ReadingDataSource: Got ${response.length} local tafsir providers");

      return response;
    } catch (e) {
      log(
        "❌ ReadingDataSource: Error getting local tafsir providers: ${e.toString()}",
      );
      log("❌ ReadingDataSource: Error type: ${e.runtimeType}");
      throw Exception(e.toString());
    }
  }

  @override
  Future<Map<String, String>> getAvailableReciters() async {
    try {
      final reciters = await _api.getAvailableReciters();
      return reciters;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String?> getTransliteration(int surahNo, int ayahNo) async {
    try {
      return await _transliterationLocalDataSource.getTransliteration(
        surahNo,
        ayahNo,
      );
    } catch (e) {
      log("❌ ReadingDataSource: Error getting transliteration: $e");
      return null;
    }
  }

  @override
  Future<bool> getTransliterationAvailable() async {
    try {
      return await _transliterationLocalDataSource.isAvailable();
    } catch (e) {
      log(
        "❌ ReadingDataSource: Error checking transliteration availability: $e",
      );
      return false;
    }
  }
}
