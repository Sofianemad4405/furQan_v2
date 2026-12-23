import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/data/local/databases/daos/user_progress_dao.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_local_data_source_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late UserProgressDao dao;
  late LikedAyahsLocalDataSourceImpl store;
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = UserProgressDao(db);
    store = LikedAyahsLocalDataSourceImpl(dao, 'reader');
  });
  tearDown(() => db.close());

  test('concurrent saves preserve every verse, including first use', () async {
    await Future.wait([
      for (var verse = 1; verse <= 20; verse++)
        store.toggleAyahLike(surahIndex: '4', verseNumber: verse),
    ]);
    expect(
      (await store.getLikedAyahs())['4'],
      unorderedEquals(List.generate(20, (i) => i + 1)),
    );
  });

  test(
    'legacy padded and plain surah keys merge without losing verses',
    () async {
      await dao.getOrCreateProgress('reader');
      await dao.updateProgress(
        'reader',
        const UserProgressTableCompanion(
          likedAyahs: Value({
            '004': [1, 2],
            '4': [2, 3],
          }),
        ),
      );
      expect(await store.getLikedAyahs(), {
        '4': [1, 2, 3],
      });
      await store.toggleAyahLike(surahIndex: '004', verseNumber: 2);
      expect(await store.getLikedAyahs(), {
        '4': [1, 3],
      });
    },
  );

  test('bulk removal is idempotent and preserves unrelated edits', () async {
    await store.toggleAyahLike(surahIndex: '4', verseNumber: 1);
    await store.toggleAyahLike(surahIndex: '004', verseNumber: 2);
    await Future.wait([
      store.removeBookmarks([('004', 1), ('4', 2)]),
      store.toggleAyahLike(surahIndex: '4', verseNumber: 3),
    ]);
    await store.removeBookmarks([('4', 1)]);
    expect(await store.getLikedAyahs(), {
      '4': [3],
    });
  });

  test('overlapping edits to an existing row preserve both saves', () async {
    await dao.getOrCreateProgress('reader');
    for (var n = 1; n < 20; n += 2) {
      await Future.wait([
        store.toggleAyahLike(surahIndex: '4', verseNumber: n),
        store.toggleAyahLike(surahIndex: '004', verseNumber: n + 1),
      ]);
      expect((await store.getLikedAyahs())['4'], hasLength(n + 1));
    }
  });

  test('two toggles of one verse cancel each other', () async {
    await Future.wait([
      store.toggleAyahLike(surahIndex: '4', verseNumber: 1),
      store.toggleAyahLike(surahIndex: '004', verseNumber: 1),
    ]);
    expect(await store.getLikedAyahs(), isEmpty);
  });
}
