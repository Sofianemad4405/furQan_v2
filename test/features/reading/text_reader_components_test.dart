import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/presentation/text_pagination.dart';
import 'package:furqan/features/reading/presentation/widgets/verse_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../localized_app.dart';

void main() {
  final verses = List.generate(
    40,
    (i) => MushafTextAyah(
      surahNumber: 4,
      surahNameArabic: 'النساء',
      surahNameEnglish: 'An-Nisa',
      ayahNumber: i + 1,
      arabicText: 'نص ' * (i + 1),
      translationText: 'Translation ${i + 1}',
      globalIndex: i,
    ),
  );
  for (final landscape in [false, true]) {
    test(
      'text pagination retains each verse in order, landscape=$landscape',
      () {
        for (final size in [16.0, 24.0, 42.0]) {
          final pages = paginateText(
            verses,
            landscape,
            size,
            landscape ? 360 : 740,
            landscape ? 740 : 360,
          );
          expect(pages, hasLength(greaterThan(1)));
          expect(pages.every((p) => p.isNotEmpty), isTrue);
          expect(pages.expand((page) => page), orderedEquals(verses));
        }
      },
    );
  }

  for (final language in ['en', 'ar']) {
    testWidgets('shared reader actions use the selected verse in $language', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      var saved = false;
      var played = false;
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => VerseActions(context, ayah: verses.first).show(
                  4,
                  1,
                  bookmarked: saved,
                  onBookmark: () => saved = true,
                  onListen: () => played = true,
                ),
                child: const Text('open'),
              ),
            ),
          ),
          language: language,
        ),
      );
      await tester.pumpAndSettle();
      Future<void> command(String key) async {
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final action = find.text(key.tr());
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        await tester.pumpAndSettle();
      }

      await command('mushaf_bookmark');
      expect(saved, isTrue);
      await command('mushaf_listen');
      expect(played, isTrue);
      await command('mushaf_translation');
      expect(find.text('Translation 1'), findsOneWidget);
    });
  }
}
