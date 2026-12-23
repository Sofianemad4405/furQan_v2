import '../entities/surah.dart';
import '../entities/verse_audio.dart';
import '../entities/surah_meta.dart';

typedef VerseText = ({String surahNameArabic, String ayahText});

abstract class ReadingRepository {
  Future<VerseText?> getAyah(int surahNumber, int ayahNumber);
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
