import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/search/data/data_source/normalized_search_data_source.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'retries index initialization after a Quran database read fails',
    () async {
      final quranDb = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(singleInstance: false),
      );
      addTearDown(quranDb.close);
      final historyDb = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(singleInstance: false),
      );
      final dataSource = NormalizedSearchDataSource(
        quranDb: QuranDbDataSource(database: quranDb),
        historyDb: historyDb,
      );
      addTearDown(dataSource.dispose);

      await expectLater(
        dataSource.initialize(),
        throwsA(isA<DatabaseException>()),
      );
      await quranDb.execute(
        'CREATE TABLE "ALL" (SURA_num INTEGER, SURA TEXT, AYA_num INTEGER, AYA TEXT)',
      );
      await quranDb.insert('ALL', {
        'SURA_num': 1,
        'SURA': 'الفاتحة',
        'AYA_num': 1,
        'AYA': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      });

      final result = await dataSource.search(keyword: 'بسم الله');
      expect(result.data.count, 1);
    },
  );

  test('history is independent of verse data and ranked results stay literal', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    addTearDown(db.close);
    final history = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    final source = NormalizedSearchDataSource(
      quranDb: QuranDbDataSource(database: db),
      historyDb: history,
    );
    addTearDown(source.dispose);
    await source.saveSearchQuery('history');
    expect(await source.getSearchHistory(), ['history']);
    await db.execute(
      'CREATE TABLE "ALL" (SURA_num INTEGER, SURA TEXT, AYA_num INTEGER, AYA TEXT)',
    );
    const verses = ['بسم', 'الله بسم', 'بسم الله', 'الله', 'بسم الله'];
    for (final (index, text) in verses.indexed) {
      await db.insert('ALL', {'SURA_num': 1, 'AYA_num': index + 1, 'AYA': text});
    }
    final results = await Future.wait([
      source.search(keyword: 'بِسْمِ   اللَّهِ'),
      source.search(keyword: 'بسم الله', exactSearch: true),
      source.search(keyword: 'بسم الله', offset: 1, limit: 2),
      source.search(keyword: '.*'),
    ]);
    expect(results[0].data.ayahs.map((a) => a.number), [3, 5, 2, 1, 4]);
    expect(results[1].data.ayahs.map((a) => a.number), [3, 5]);
    expect(results[2].data.count, 5);
    expect(results[2].data.ayahs.map((a) => a.number), [5, 2]);
    expect(results[3].data.count, 0);
  });

  test('Arabic normalization folds variants and preserves other characters', () {
    expect(
      NormalizedSearchDataSource.normalizeForSearch('  أإآٱ ـَ  ة\nؤئى 😀  '),
      'اااا ه ويي 😀',
    );
  });

  group('NormalizedSearchDataSource backed by Quraan.db', () {
    late Database quranDb;
    late Database historyDb;
    late NormalizedSearchDataSource searchDataSource;

    setUpAll(() async {
      final dbPath = File('assets/quran/db/Quraan.db').absolute.path;
      quranDb = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(readOnly: true),
      );
      addTearDown(quranDb.close);
      historyDb = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      searchDataSource = NormalizedSearchDataSource(
        quranDb: QuranDbDataSource(database: quranDb),
        historyDb: historyDb,
      );
      addTearDown(searchDataSource.dispose);
      await searchDataSource.initialize();
    });

    test('finds standard Imlaei Arabic phrases with accurate page and juz', () async {
      final res = await searchDataSource.search(
        keyword: 'تشيع الفاحشة',
        exactSearch: true,
      );

      expect(res.data.count, 1);
      final ayah = res.data.ayahs.single;
      expect(ayah.surah.number, 24);
      expect(ayah.numberInSurah, 19);
      expect(ayah.page, 351);
      expect(ayah.juz, 18);
      expect(ayah.text, contains('تَشِيعَ الْفَاحِشَةُ'));
    });

    test('finds repaired An-Naml 27:30 via multi-term search', () async {
      final res = await searchDataSource.search(
        keyword: 'سليمان بسم الله',
      );

      expect(res.data.count, greaterThan(0));
      expect(
        res.data.ayahs.any((a) => a.surah.number == 27 && a.numberInSurah == 30),
        isTrue,
      );
    });

    test('matches standard Arabic spelling like الرحمن الرحيم and ذلك الكتاب', () async {
      final rahman = await searchDataSource.search(
        keyword: 'الرحمن الرحيم',
        exactSearch: true,
      );
      expect(rahman.data.count, greaterThanOrEqualTo(4));
      expect(
        rahman.data.ayahs.any((a) => a.surah.number == 1 && a.numberInSurah == 1),
        isTrue,
      );

      final kitab = await searchDataSource.search(
        keyword: 'ذلك الكتاب لا ريب فيه',
        exactSearch: true,
      );
      expect(kitab.data.count, 1);
      expect(kitab.data.ayahs.single.surah.number, 2);
      expect(kitab.data.ayahs.single.numberInSurah, 2);
    });

    test('persists, caps at 10, and clears search history', () async {
      await searchDataSource.clearSearchHistory();
      for (int i = 1; i <= 12; i++) {
        await searchDataSource.saveSearchQuery('query_$i');
        // Ensure distinct timestamps.
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }

      final history = await searchDataSource.getSearchHistory();
      expect(history.length, 10);
      expect(history.first, 'query_12');
      expect(history.last, 'query_3');

      await searchDataSource.clearSearchHistory();
      expect(await searchDataSource.getSearchHistory(), isEmpty);
    });
  });
}
