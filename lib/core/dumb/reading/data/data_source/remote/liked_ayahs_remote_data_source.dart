abstract class LikedAyahsRemoteDataSource {
  Future<Map<String, List<int>>> getLikedAyahs();

  Future<Map<String, List<int>>> toggleAyahLike({
    required String surahIndex,
    required int verseNumber,
  });
}
