abstract class LikedVerseRepository {
  bool isLiked(String verseId);
  Future<void> like(String verseId);
  Future<void> unlike(String verseId);
}
