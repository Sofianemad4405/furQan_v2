import 'package:furqan/core/entities/audio_entity.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/reading/data/data_source/data/local_tafsir_data_source.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'package:furqan/features/search/presentation/widgets/search_result_card.dart';
import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

class _Books extends LocalTafsirDataSource {
  final downloaded = <String>[];
  bool failDownload = false;
  Completer<void>? pending;

  @override
  Future<bool> isTafsirDownloaded(String fileName) async => downloaded.any(
    (id) => availableTafsirs.any(
      (book) => book.id == id && book.fileName == fileName,
    ),
  );

  @override
  Future<void> downloadTafsir(
    String tafsirId, {
    void Function(double)? onProgress,
  }) async {
    if (failDownload) throw StateError('Offline');
    await pending?.future;
    downloaded.add(tafsirId);
    onProgress?.call(1);
  }
}

class _Resources extends Fake implements VerseResources {
  _Resources(this.books);
  final _Books books;
  final audio = Completer<Map<String, AudioEntity>>();
  @override
  Future<Map<String, AudioEntity>> getVerseAudio(int surahNo, int ayahNo) =>
      audio.future;

  @override
  Future<String?> getTransliteration(int surahNo, int ayahNo) async =>
      'Transliteration $surahNo:$ayahNo';

  @override
  Future<List<TafsirProviderEntity>> getTafsirProviders() =>
      books.getTafsirProviders();

  @override
  Future<VerseTafsirEntity> getVerseTafsir(
    int tafseerId,
    int surahNo,
    int ayahNo,
  ) async {
    final book = books.getTafsirInfoById(tafseerId)!;
    if (!await books.isTafsirDownloaded(book.fileName)) {
      throw const TafsirNotDownloaded();
    }
    return VerseTafsirEntity(
      tafseerId: tafseerId,
      tafseerName: book.name,
      ayahUrl: '',
      ayahNumber: ayahNo,
      text: '${book.id} on $surahNo:$ayahNo',
    );
  }
}

Future<void> _showResults(WidgetTester tester, _Books books) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  addTearDown(sl.reset);
  sl.registerSingleton(Prefs(await SharedPreferences.getInstance()));
  sl.registerSingleton<LocalTafsirDataSource>(books);
  sl.registerSingleton<VerseResources>(_Resources(books));
  tester.view.physicalSize = const Size(420, 920);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final surah = SearchSurah(
    number: 1,
    name: 'الفاتحة',
    englishName: 'Al-Fatihah',
    englishNameTranslation: 'The Opening',
    revelationType: 'Meccan',
    numberOfAyahs: 7,
  );
  await tester.pumpWidget(
    localizedApp(
      Scaffold(
        body: ListView(
          children: [
            for (final verse in [1, 3])
              SearchResultCard(
                isDark: false,
                onTap: () {},
                ayah: SearchAyah(
                  number: verse,
                  text: 'نص',
                  surah: surah,
                  numberInSurah: verse,
                  juz: 1,
                  manzil: 1,
                  page: 1,
                  ruku: 1,
                  hizbQuarter: 1,
                  sajda: false,
                ),
              ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('leaving search during verse audio lookup ignores late errors', (
    tester,
  ) async {
    await _showResults(tester, _Books());
    final resources = sl<VerseResources>() as _Resources;
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    resources.audio.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('both results follow the saved transliteration preference', (
    tester,
  ) async {
    await _showResults(tester, _Books());
    final hide = find.text('search_hide_transliteration'.tr());
    final show = find.text('search_show_transliteration'.tr());
    final text = find.textContaining('Transliteration 1:');
    expect(hide, findsNWidgets(2));
    expect(text, findsNWidgets(2));

    await tester.tap(hide.first);
    await tester.pumpAndSettle();
    expect(
      Prefs(await SharedPreferences.getInstance()).showTransliteration,
      isFalse,
    );
    expect(text, findsNothing);
    expect(show, findsNWidgets(2));

    await tester.tap(show.last);
    await tester.pumpAndSettle();
    expect(
      Prefs(await SharedPreferences.getInstance()).showTransliteration,
      isTrue,
    );
    expect(text, findsNWidgets(2));
    expect(hide, findsNWidgets(2));
  });

  testWidgets(
    'missing tafsir can be downloaded and read for the selected verse',
    (tester) async {
      final books = _Books();
      await _showResults(tester, books);
      await tester.tap(find.text('search_show_tafsir'.tr()).first);
      await tester.pumpAndSettle();
      expect(books.downloaded, isEmpty);
      final download = find.text('tafsir_download_btn'.tr());
      expect(download, findsOneWidget);
      expect(find.text('errors_tafsir_load'.tr()), findsNothing);

      await tester.ensureVisible(download);
      await tester.tap(download);
      await tester.pumpAndSettle();
      expect(books.downloaded, ['arabic-al-mukhtasar']);
      expect(find.text('arabic-al-mukhtasar on 1:1'), findsOneWidget);
      expect(download, findsNothing);
    },
  );

  testWidgets('a failed download can be retried after switching books', (
    tester,
  ) async {
    final books = _Books()..failDownload = true;
    await _showResults(tester, books);
    await tester.tap(find.text('search_show_tafsir'.tr()).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(availableTafsirs.first.nameEn).last);
    await tester.pumpAndSettle();
    final download = find.text('tafsir_download_btn'.tr());
    await tester.ensureVisible(download);
    await tester.tap(download);
    await tester.pumpAndSettle();
    expect(find.text('tafsir_download_failed'.tr()), findsOneWidget);
    expect(books.downloaded, isEmpty);
    books.failDownload = false;
    await tester.ensureVisible(download);
    await tester.tap(download);
    await tester.pumpAndSettle();
    expect(books.downloaded, ['ar-tafsir-muyassar']);
    expect(find.text('ar-tafsir-muyassar on 1:1'), findsOneWidget);
  });
  testWidgets('closing a search during a tafsir download is safe', (
    tester,
  ) async {
    final books = _Books()..pending = Completer<void>();
    await _showResults(tester, books);
    await tester.tap(find.text('search_show_tafsir'.tr()).first);
    await tester.pumpAndSettle();
    final download = find.text('tafsir_download_btn'.tr());
    await tester.ensureVisible(download);
    await tester.tap(download);
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    books.pending!.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(books.downloaded, ['arabic-al-mukhtasar']);
  });
}
