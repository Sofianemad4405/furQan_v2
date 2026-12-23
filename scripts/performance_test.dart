import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_local_data_source_impl.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/reading/data/repos/mushaf_text_repository.dart';
import 'package:furqan/features/search/data/data_source/normalized_search_data_source.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/cached_quran_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bundled data workloads', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final db = await databaseFactory.openDatabase(
      File('assets/quran/db/Quraan.db').absolute.path,
      options: OpenDatabaseOptions(readOnly: true),
    );
    addTearDown(db.close);
    final samples = <String, List<int>>{};
    Future<void> measure(String name, Future<void> Function() run) async {
      final watch = Stopwatch()..start();
      await run();
      (samples[name] ??= []).add(watch.elapsedMicroseconds);
    }

    for (var run = 0; run < 5; run++) {
      final source = QuranDbDataSource(database: db);
      await measure('Quran warmup', source.init);
      final repo = MushafTextRepository(quranDb: source);
      await measure('Mushaf', () async {
        final surahs = await repo.loadAllSurahs();
        expect(surahs, hasLength(114));
        expect(repo.getAyahByGlobalIndex(6235)!.translationText, isNotEmpty);
      });
      final azkar = AzkarLocalDataSourceImpl();
      for (final phase in ['cold', 'warm']) {
        await measure('Azkar $phase', () async {
          for (var id = 1; id <= 10; id++) {
            final items = await azkar.getAzkarItems(
              categoryId: id,
              locale: 'ar',
            );
            expect(items, isNotEmpty);
          }
        });
      }
      final search = NormalizedSearchDataSource(
        quranDb: source,
        historyDb: await databaseFactory.openDatabase(inMemoryDatabasePath),
      );
      await measure('search init', search.initialize);
      await measure('10 queries', () async {
        for (final term in [
          'تشيع الفاحشة',
          'سليمان بسم الله',
          'الله',
          'قل',
          'الرحمن الرحيم',
          'الكتاب',
          'لا ريب',
          'موسى',
          'يوسف',
          'الحمد لله',
        ]) {
          final result = await search.search(keyword: term);
          expect(result.data.count, greaterThan(0));
        }
      });
      await search.dispose();
    }
    for (final entry in samples.entries) {
      entry.value.sort();
      debugPrint(
        '${entry.key} median ms ${entry.value[2] / 1000} (us ${entry.value})',
      );
    }
  });
  for (final dark in [true, false]) {
    testWidgets('animated background dark=$dark', (tester) async {
      Prefs.animationsNotifier.value = true;
      Prefs.decorationsNotifier.value = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? ThemeData.dark() : ThemeData.light(),
          home: Stack(
            children: [
              const Positioned.fill(child: AnimatedBackground()),
              ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                  child: const SizedBox(width: 400, height: 80),
                ),
              ),
            ],
          ),
        ),
      );
      final samples = <int>[];
      for (var run = 0; run < 5; run++) {
        final watch = Stopwatch()..start();
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        samples.add(watch.elapsedMicroseconds);
      }
      samples.sort();
      debugPrint('60 frames median ms ${samples[2] / 1000} (us $samples)');
    });
  }
  testWidgets('page retention', (tester) async {
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: PageView.builder(
          controller: controller,
          itemCount: 604,
          itemBuilder: (_, i) => CachedQuranPage(child: Text('$i')),
        ),
      ),
    );
    for (var i = 1; i < 30; i++) {
      controller.jumpToPage(i);
      await tester.pumpAndSettle();
    }
    debugPrint(
      'Pages mounted ${find.byType(CachedQuranPage, skipOffstage: false).evaluate().length}',
    );
  });
}
