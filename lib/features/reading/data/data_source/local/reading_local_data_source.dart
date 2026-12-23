import '../../../domain/repo/reading_repo.dart' show VerseText;
import 'package:furqan/features/reading/data/models/surah_meta_model.dart';
import 'package:furqan/features/reading/data/models/surah_model.dart';

abstract class ReadingLocalDataSource {
  Future<VerseText?> getAyah(int surahNumber, int ayahNumber);
  Future<SurahModel> getSurah(String surahIndex);

  // Note: getVerseAudio has been removed - audio is now fetched from reciter databases via URLs

  Future<List<SurahMetaModel>> getAllSurahMeta();
}
