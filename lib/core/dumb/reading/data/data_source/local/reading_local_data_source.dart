import 'package:furqan/core/dumb/reading/data/models/surah_meta_model.dart';
import 'package:furqan/core/dumb/reading/data/models/surah_model.dart';

abstract class ReadingLocalDataSource {
  Future<SurahModel> getSurah(String surahIndex);

  // Note: getVerseAudio has been removed - audio is now fetched from Supabase storage
  // See: reading_remote_data_sourcec_impl.dart

  Future<List<SurahMetaModel>> getAllSurahMeta();
}
