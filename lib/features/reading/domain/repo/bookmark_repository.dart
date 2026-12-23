/// Surah numbers are returned as plain decimal strings, including legacy saves.
abstract class BookmarkRepository {
  Future<void> removeBookmarks(Iterable<(String, int)> verses);

  Future<Map<String, List<int>>> getLikedAyahs();

  Future<Map<String, List<int>>> toggleAyahLike({
    required String surahIndex,
    required int verseNumber,
  });
}
