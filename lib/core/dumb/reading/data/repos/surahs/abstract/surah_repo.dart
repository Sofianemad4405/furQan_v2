import 'package:furqan/core/dumb/reading/data/models/surahs/surah_text.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/surah_translation.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/verse_audio.dart';

abstract class SurahRepository {
  Future<SurahText> getSurahText(String index);
  Future<SurahTranslation> getSurahTranslation(String index);
  Future<SurahAudio> getSurahAudio(String index);
}
