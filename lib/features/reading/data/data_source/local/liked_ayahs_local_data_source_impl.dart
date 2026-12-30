import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/data/local/databases/daos/user_progress_dao.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:drift/drift.dart';

class LikedAyahsLocalDataSourceImpl implements BookmarkRepository {
  final UserProgressDao userProgressDao;
  final String userId;

  LikedAyahsLocalDataSourceImpl(this.userProgressDao, this.userId);

  @override
  Future<Map<String, List<int>>> getLikedAyahs() async {
    final entry = await userProgressDao.getProgress(userId);
    if (entry == null) return {};

    return _normalizeMap(entry.likedAyahs);
  }

  @override
  Future<Map<String, List<int>>> toggleAyahLike({
    required String surahIndex,
    required int verseNumber,
  }) => _edit((bookmarks) {
    final key = _key(surahIndex);
    final verses = bookmarks.putIfAbsent(key, () => []);
    if (!verses.remove(verseNumber)) verses.add(verseNumber);
  });

  @override
  Future<void> removeBookmarks(Iterable<(String, int)> verses) async {
    final selection = verses.toList();
    await _edit((bookmarks) {
      for (final (surah, verse) in selection) {
        bookmarks[_key(surah)]?.remove(verse);
      }
    });
  }

  // The entire map occupies one column. Serialize the read and write together
  // so two readers cannot overwrite each other's changes.
  Future<Map<String, List<int>>> _edit(
    void Function(Map<String, List<int>>) change,
  ) => userProgressDao.transaction(() async {
    final entry = await userProgressDao.getOrCreateProgress(userId);
    final bookmarks = _normalizeMap(entry.likedAyahs);
    change(bookmarks);
    bookmarks.removeWhere((_, verses) => verses.isEmpty);
    await userProgressDao.updateProgress(
      userId,
      UserProgressTableCompanion(likedAyahs: Value(bookmarks)),
    );
    return bookmarks;
  });

  String _key(String index) => int.tryParse(index)?.toString() ?? index;

  Map<String, List<int>> _normalizeMap(Map<String, dynamic> raw) {
    final merged = <String, Set<int>>{};
    for (final entry in raw.entries) {
      final values = entry.value;
      if (values is List) {
        merged
            .putIfAbsent(_key(entry.key), () => {})
            .addAll(values.cast<int>());
      }
    }
    return merged.map((key, values) => MapEntry(key, values.toList()));
  }
}
