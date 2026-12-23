import 'package:furqan/features/settings/data/repos/preferences_repo_impl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'package:furqan/features/search/presentation/widgets/search_result_card.dart';
import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

class _Reading extends Fake implements VerseResources {
  @override
  Future<List<TafsirProviderEntity>> getTafsirProviders() async => [];
  @override
  Future<String?> getTransliteration(int surahNo, int ayahNo) async =>
      'example';
}

void main() {
  test(
    'an unrelated settings update preserves the search preference',
    () async {
      SharedPreferences.setMockInitialValues({'show_transliteration': true});
      final store = await SharedPreferences.getInstance();
      final settings = SettingsLocalRepositoryImpl(store);
      final original = await settings.getPreferences();
      await Prefs(store).saveShowTransliteration(false);
      await settings.savePreferences(original.copyWith(autoPlay: true));
      expect(Prefs(store).showTransliteration, isFalse);
    },
  );
  for (final language in ['en', 'ar']) {
    testWidgets('transliteration label follows visibility in $language', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'show_transliteration': false});
      await EasyLocalization.ensureInitialized();
      sl.registerSingleton(Prefs(await SharedPreferences.getInstance()));
      sl.registerSingleton<VerseResources>(_Reading());
      addTearDown(sl.reset);
      final surah = SearchSurah(
        number: 24,
        name: 'النور',
        englishName: 'An-Nur',
        englishNameTranslation: 'Light',
        revelationType: 'Medinan',
        numberOfAyahs: 64,
      );
      final ayah = SearchAyah(
        number: 2810,
        text: 'نص',
        surah: surah,
        numberInSurah: 19,
        juz: 18,
        manzil: 4,
        page: 351,
        ruku: 1,
        hizbQuarter: 1,
        sajda: false,
      );
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: SingleChildScrollView(
              child: SearchResultCard(ayah: ayah, isDark: true, onTap: () {}),
            ),
          ),
          language: language,
        ),
      );
      await tester.pumpAndSettle();
      final show = find.text('search_show_transliteration'.tr());
      expect(find.text('example'), findsNothing);
      await tester.tap(show);
      await tester.pumpAndSettle();
      expect(find.text('example'), findsOneWidget);
      expect(show, findsNothing);
      await tester.tap(find.text('search_hide_transliteration'.tr()));
      await tester.pumpAndSettle();
      expect(show, findsOneWidget);
      expect(find.text('example'), findsNothing);
    });
  }
}
