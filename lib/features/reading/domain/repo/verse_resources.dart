import '../entities/warsh_ayah.dart';
import 'package:furqan/core/entities/audio_entity.dart';
import 'package:furqan/core/entities/surah_entity.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';

abstract class VerseResources {
  Future<List<WarshAyah>> loadWarshSurah(int surahNumber);
  Future<List<SurahBaseEntity>> getSurahs();
  Future<SurahEntity> getSurahWithAudioAndTranslation(int surahNo);
  Future<Map<String, AudioEntity>> getVerseAudio(int surahNo, int ayahNo);
  Future<VerseTafsirEntity> getVerseTafsir(
    int tafseerId,
    int surahNo,
    int ayahNo,
  );
  Future<List<TafsirProviderEntity>> getTafsirProviders();
  Future<Map<String, String>> getAvailableReciters();
  Future<String?> getTransliteration(int surahNo, int ayahNo);
  Future<bool> getTransliterationAvailable();
}
