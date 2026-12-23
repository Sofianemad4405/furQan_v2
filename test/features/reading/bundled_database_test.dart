import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/data/data_source/local/bundled_database.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/reading/data/repos/mushaf_text_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory documents;
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    documents = await Directory.systemTemp.createTemp();
    messenger.setMockMethodCallHandler(channel, (_) async => documents.path);
  });
  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    await documents.delete(recursive: true);
  });

  for (final (asset, version, query) in [
    (
      'quran/db/Quraan.db',
      3,
      'SELECT * FROM "ALL" WHERE SURA_num = 2 ORDER BY AYA_num',
    ),
    (
      'quran/db/qpc-hafs-tajweed.db',
      1,
      'SELECT text FROM words WHERE surah = 2 AND ayah = 255 ORDER BY word',
    ),
    (
      'matching_sqlites/matching-ayah.db',
      1,
      "SELECT * FROM similar_ayahs WHERE verse_key = '2:255' OR verse_key = '002:255' ORDER BY score DESC",
    ),
    (
      'syllables/syllables-transliteration.db',
      1,
      'SELECT text FROM transliterations WHERE sura = 2 AND ayah = 255 LIMIT 1',
    ),
  ]) {
    test('upgrades $asset once and uses the lookup index', () async {
      final path = '${documents.path}/${asset.split('/').last}';
      final old = await databaseFactory.openDatabase(path);
      await old.setVersion(version - 1);
      await old.close();
      final copy = BundledDatabase('assets/$asset', version: version);
      addTearDown(copy.close);
      final handles = await Future.wait([copy.open(), copy.open()]);
      expect(handles.first, same(handles.last));
      final db = handles.first;
      expect(await db.getVersion(), version);
      final plan = await db.rawQuery('EXPLAIN QUERY PLAN $query');
      expect(plan.first['detail'], contains('USING INDEX idx_lookup'));
      await copy.close();

      // A current copy must reopen even when the bundle is unavailable.
      final current = BundledDatabase(
        'missing/${asset.split('/').last}',
        version: version,
      );
      addTearDown(current.close);
      expect(await (await current.open()).getVersion(), version);
    });
  }

  test('failed replacement leaves the old database intact', () async {
    final path = '${documents.path}/missing.db';
    final old = await databaseFactory.openDatabase(path);
    await old.execute('CREATE TABLE original (id INTEGER)');
    await old.close();
    final copy = BundledDatabase('missing.db', version: 1);
    await expectLater(copy.open(), throwsA(anything));
    final db = await databaseFactory.openDatabase(path);
    addTearDown(db.close);
    expect(await db.query('original'), isEmpty);
  });

  test('Mushaf uses warmed Quran rows and keeps global verse order', () async {
    final db = await databaseFactory.openDatabase(
      File('assets/quran/db/Quraan.db').absolute.path,
      options: OpenDatabaseOptions(readOnly: true),
    );
    final source = QuranDbDataSource(database: db);
    addTearDown(source.dispose);
    final rows = await source.getAllAyahs();
    await db.close();
    // Any redundant SQL read would now have to install a fresh asset.
    (await source.getAyahsBySurah(1)).clear();
    expect(await source.getAyah(1, 1), same(rows.first));
    expect(await source.getAyah(1, 8), isNull);
    final repo = MushafTextRepository(quranDb: source);
    final surahs = await repo.loadAllSurahs();
    expect(surahs, hasLength(114));
    expect(documents.listSync(), isEmpty);
    for (final row in rows.indexed) {
      final ayah = repo.getAyahByGlobalIndex(row.$1)!;
      expect(ayah.arabicText, row.$2.ayahText);
      expect(ayah.surahNumber, row.$2.surahNumber);
      expect(ayah.ayahNumber, row.$2.ayahNumber);
    }
    expect(
      repo.getAyahByGlobalIndex(0)!.translationText,
      'In the name of God, the Gracious, the Merciful.',
    );
    expect(repo.getAyahByGlobalIndex(6235)!.translationText, isNotEmpty);
  });

  test(
    'Tajweed page ranges return only the requested words in order',
    () async {
      final source = TajweedLocalDataSource();
      addTearDown(source.close);
      final page = await source.getAyahsBySurah(2, start: 6, end: 16);
      expect(page.keys, List.generate(11, (i) => i + 6));
      expect(page[6], await source.getAyah(2, 6));
      expect(page[16], await source.getAyah(2, 16));
    },
  );
}
