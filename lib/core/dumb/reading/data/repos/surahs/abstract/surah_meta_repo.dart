import 'package:furqan/core/dumb/reading/data/models/surahs/surah_meta.dart';

abstract class SurahMetaRepo {
  Future<List<SurahMeta>> getAllSurahs();
  Future<SurahMeta> getSurah(int index);
}
