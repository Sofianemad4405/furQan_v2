import 'dart:developer';

import 'package:furqan/features/reading/data/data_source/data/local_tafsir_data_source.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/core/models/external_models/audio_model.dart';
import 'package:furqan/core/models/external_models/surah_base.dart';
import 'package:furqan/core/models/external_models/surah_model.dart';
import 'package:furqan/core/network/retrofit_client.dart';
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';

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
}

class ReadingDataSourceImpl implements ReadingDataSource {
  final ApiService _api;
  final LocalTafsirDataSource _localTafsirDataSource;
  ReadingDataSourceImpl(this._api, this._localTafsirDataSource);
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
      final response = await _api.getSurahWithAudioAndTranslation(surahNo);
      return response;
    } catch (e) {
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
    log("🔄 ReadingDataSource: Getting local tafsir for $surahNo:$ayahNumber (tafsir ID: $tafseerId)");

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

      log(
        "✅ ReadingDataSource: Got ${response.length} local tafsir providers",
      );

      return response;
    } catch (e) {
      log("❌ ReadingDataSource: Error getting local tafsir providers: ${e.toString()}");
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
}
