import 'package:furqan/core/dumb/reading/data/models/surah_meta_model.dart';
import 'package:furqan/core/dumb/reading/data/models/surah_model.dart';
import 'package:furqan/core/dumb/reading/data/models/verse_audio_model.dart';

abstract class ReadingLocalDataSource {
  Future<SurahModel> getSurah(String surahIndex);

  Future<VerseAudioModel> getVerseAudio(String surahIndex, int verseNumber);

  Future<List<SurahMetaModel>> getAllSurahMeta();
}
