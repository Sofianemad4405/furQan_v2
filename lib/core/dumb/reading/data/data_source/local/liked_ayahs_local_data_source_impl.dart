import 'package:furqan/core/dumb/reading/data/data_source/remote/liked_ayahs_remote_data_source.dart';
import 'package:furqan/data/local/databases/daos/user_progress_dao.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:drift/drift.dart';

class LikedAyahsLocalDataSourceImpl implements LikedAyahsRemoteDataSource {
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
  }) async {
    final entry = await userProgressDao.getOrCreateProgress(userId);
    final Map<String, List<int>> likedMap = _normalizeMap(entry.likedAyahs);

    final ayahs = List<int>.from(likedMap[surahIndex] ?? []);

    if (ayahs.contains(verseNumber)) {
      ayahs.remove(verseNumber);
    } else {
      ayahs.add(verseNumber);
    }

    likedMap[surahIndex] = ayahs;

    await userProgressDao.updateProgress(
      userId,
      UserProgressTableCompanion(likedAyahs: Value(likedMap)),
    );

    return likedMap;
  }

  Map<String, List<int>> _normalizeMap(dynamic raw) {
    if (raw == null) return {};
    if (raw is! Map) return {};

    final Map<String, dynamic> map = Map<String, dynamic>.from(raw);

    return map.map((key, value) {
      if (value is List) {
        return MapEntry(key, List<int>.from(value));
      }
      return MapEntry(key, <int>[]);
    });
  }
}
