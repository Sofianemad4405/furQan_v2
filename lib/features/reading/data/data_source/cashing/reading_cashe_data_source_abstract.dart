import 'dart:typed_data';

abstract class ReadingCacheDataSource {
  Future<bool> isVerseCached({
    required String surahIndex,
    required int verseNumber,
  });

  Future<String> getCachedVersePath({
    required String surahIndex,
    required int verseNumber,
  });

  Future<String> cacheVerseAudio({
    required String surahIndex,
    required int verseNumber,
    required Uint8List bytes,
  });

  Future<void> removeCachedVerse({
    required String surahIndex,
    required int verseNumber,
  });

  Future<List<({String surahIndex, int verseNumber, String? reciterId})>>
  listCachedVerses();
}
