import '../entities/surah.dart';
import '../entities/verse_audio.dart';
import '../entities/surah_meta.dart';

abstract class ReadingRepository {
  Future<Surah> getSurah(String surahIndex);
  Future<VerseAudio> getVerseAudio(
    String surahIndex,
    int verseNumber, {
    String? reciterId,
  });
  Future<List<SurahMeta>> getAllSurahMeta();
  Future<void> removeVerseAudio(
    String surahIndex,
    int verseNumber, {
    String? reciterId,
  });
}
