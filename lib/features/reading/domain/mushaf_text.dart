import 'entities/mushaf_text_surah.dart';

abstract interface class MushafText {
  Future<List<MushafTextSurah>> loadAllSurahs();
  Future<MushafTextSurah?> getSurah(int surahNumber);
}
