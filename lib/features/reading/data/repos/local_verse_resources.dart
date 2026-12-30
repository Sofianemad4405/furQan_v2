import '../../domain/entities/warsh_ayah.dart';
import '../data_source/remote/warsh_edition_service.dart';
import 'dart:developer';

import 'package:furqan/core/entities/audio_entity.dart';
import 'package:furqan/core/entities/surah_entity.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/reading/data/data_source/data/reading_data_source.dart';
import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';

import '../../domain/repo/verse_resources.dart';

class LocalVerseResources implements VerseResources {
  final ReadingDataSource _dataSource;
  List<SurahBaseEntity>? _surahsCache;

  LocalVerseResources(this._dataSource);
  late final _warsh = WarshEditionService();

  @override
  Future<List<WarshAyah>> loadWarshSurah(int surahNumber) =>
      _warsh.loadSurah(surahNumber);

  @override
  Future<List<SurahBaseEntity>> getSurahs() async {
    if (_surahsCache != null && _surahsCache!.isNotEmpty) {
      return _surahsCache!;
    }
    final surahs = await _dataSource.getSurahs();
    _surahsCache = surahs.map((surah) => surah.baseToEntity()).toList();
    return _surahsCache!;
  }

  @override
  Future<SurahEntity> getSurahWithAudioAndTranslation(int surahNo) async {
    final surah = await _dataSource.getSurahWithAudioAndTranslation(surahNo);
    return surah.modelToEntity();
  }

  @override
  Future<Map<String, AudioEntity>> getVerseAudio(
    int surahNo,
    int ayahNo,
  ) async {
    final verseAudio = await _dataSource.getVerseAudio(surahNo, ayahNo);
    return verseAudio.map((key, value) => MapEntry(key, value.toEntity()));
  }

  @override
  Future<VerseTafsirEntity> getVerseTafsir(
    int tafseerId,
    int surahNo,
    int ayahNo,
  ) async {
    final verseTafsir = await _dataSource.getVerseTafsir(
      tafseerId,
      surahNo,
      ayahNo,
    );
    return verseTafsir;
  }

  @override
  Future<List<TafsirProviderEntity>> getTafsirProviders() async {
    try {
      log("🔄 VerseResources: Calling data source to get tafsir providers...");
      final tafsirProviders = await _dataSource.getTafsirProviders();
      log(
        "✅ VerseResources: Data source returned ${tafsirProviders.length} tafsir providers",
      );
      return tafsirProviders;
    } catch (e) {
      log("❌ VerseResources: Error in getTafsirProviders: ${e.toString()}");
      log("❌ VerseResources: Error type: ${e.runtimeType}");
      return [];
    }
  }

  @override
  Future<Map<String, String>> getAvailableReciters() async {
    try {
      final reciters = await _dataSource.getAvailableReciters();
      return reciters;
    } catch (e) {
      log("error in getAvailableReciters ${e.toString()}");
      return {};
    }
  }

  @override
  Future<String?> getTransliteration(int surahNo, int ayahNo) async {
    return await _dataSource.getTransliteration(surahNo, ayahNo);
  }

  @override
  Future<bool> getTransliterationAvailable() async {
    return await _dataSource.getTransliterationAvailable();
  }
}
