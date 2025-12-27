import 'package:furqan/core/dumb/reading/data/repos/surahs/abstract/liked_verse_repo.dart';
import 'package:hive/hive.dart';

class LikedVerseRepositoryImpl implements LikedVerseRepository {
  final Box<bool> box;

  LikedVerseRepositoryImpl(this.box);

  @override
  bool isLiked(String verseId) {
    return box.get(verseId, defaultValue: false)!;
  }

  @override
  Future<void> like(String verseId) async {
    await box.put(verseId, true);
  }

  @override
  Future<void> unlike(String verseId) async {
    await box.delete(verseId);
  }
}
