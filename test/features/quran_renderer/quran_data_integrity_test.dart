import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Quraan.db canonical Quran source integrity', () {
    late Database db;

    setUpAll(() async {
      final dbPath = File('assets/quran/db/Quraan.db').absolute.path;
      expect(File(dbPath).existsSync(), isTrue, reason: 'Quraan.db must exist');
      db = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(readOnly: true),
      );
    });

    tearDownAll(() async {
      await db.close();
    });

    test('contains all 6,236 ayahs across 114 surahs matching surah metadata', () async {
      final rows = await db.query(
        'ALL',
        orderBy: 'SURA_num ASC, AYA_num ASC',
      );
      expect(rows.length, 6236);

      final countsBySurah = <int, int>{};
      for (final raw in rows) {
        final row = QuranAyahRow.fromMap(raw);
        expect(row.surahNumber, inInclusiveRange(1, totalSurahs));
        expect(row.surahNameArabic, isNotEmpty);
        expect(row.ayahNumber, greaterThan(0));
        expect(row.ayahText, isNotEmpty);
        expect(
          RegExp(r'\(\d+\)\s*$').hasMatch(row.ayahText),
          isFalse,
          reason: 'Trailing ayah number marker should be stripped for ${row.surahNumber}:${row.ayahNumber}',
        );
        countsBySurah[row.surahNumber] = (countsBySurah[row.surahNumber] ?? 0) + 1;
      }

      expect(countsBySurah.length, totalSurahs);
      for (int surah = 1; surah <= totalSurahs; surah++) {
        expect(
          countsBySurah[surah],
          getVerseCount(surah),
          reason: 'Surah $surah verse count mismatch between Quraan.db and surah_data',
        );
      }
    });

    test('spot-checks key verses including An-Nur 24:19 and Maryam 19:38', () async {
      Future<String> fetch(int surah, int ayah) async {
        final rows = await db.query(
          'ALL',
          where: 'SURA_num = ? AND AYA_num = ?',
          whereArgs: [surah, ayah],
          limit: 1,
        );
        expect(rows, hasLength(1));
        return QuranAyahRow.fromMap(rows.first).ayahText;
      }

      expect(
        await fetch(1, 1),
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      );
      expect(
        await fetch(24, 19),
        'إِنَّ الَّذِينَ يُحِبُّونَ أَن تَشِيعَ الْفَاحِشَةُ فِي الَّذِينَ آمَنُوا لَهُمْ عَذَابٌ أَلِيمٌ فِي الدُّنْيَا وَالْآخِرَةِ ۚ وَاللَّهُ يَعْلَمُ وَأَنتُمْ لَا تَعْلَمُونَ',
      );
      expect(
        await fetch(19, 38),
        contains('يَأْتُونَنَا'),
      );
      expect(
        await fetch(27, 30),
        'إِنَّهُ مِن سُلَيْمَانَ وَإِنَّهُ بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      );
      expect(
        await fetch(114, 6),
        'مِنَ الْجِنَّةِ وَالنَّاسِ',
      );
    });

    test('QuranDbDataSource.init populates QuranDataService.getVerse cache', () async {
      clearVerseCache();
      expect(getVerse(1, 1), '');

      final dataSource = QuranDbDataSource(database: db);
      await dataSource.init();

      expect(getVerse(1, 1), 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ');
      expect(
        getVerse(24, 19),
        'إِنَّ الَّذِينَ يُحِبُّونَ أَن تَشِيعَ الْفَاحِشَةُ فِي الَّذِينَ آمَنُوا لَهُمْ عَذَابٌ أَلِيمٌ فِي الدُّنْيَا وَالْآخِرَةِ ۚ وَاللَّهُ يَعْلَمُ وَأَنتُمْ لَا تَعْلَمُونَ',
      );
      expect(
        getVerse(27, 30),
        'إِنَّهُ مِن سُلَيْمَانَ وَإِنَّهُ بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      );
      expect(getVerse(114, 6), 'مِنَ الْجِنَّةِ وَالنَّاسِ');
      expect(() => getVerse(999, 1), throwsArgumentError);

      clearVerseCache();
    });
  });
}
