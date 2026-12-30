import 'liked_ayah_display.dart';

abstract interface class SavedVerses {
  Future<List<LikedAyahDisplay>> bookmarks();
  Future<List<LikedAyahDisplay>> downloads();
  Future<void> remove(Iterable<LikedAyahDisplay> items);
}
