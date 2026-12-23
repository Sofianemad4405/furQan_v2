import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/widgets/spiritual_verse_card.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_cubit.dart';
import 'package:furqan/features/ramadan/presentation/screens/ramadan_page.dart';
import 'package:furqan/features/zakat/presentation/screens/zakat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../localized_app.dart';

void main() {
  for (final lang in ['ar', 'en']) {
    testWidgets('shared card remains on Ramadan and Zakat in $lang', (t) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      t.view.physicalSize = const Size(600, 1300);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        localizedApp(
          BlocProvider(
            create: (_) => RamadanCubit(() async => [])..loadCategories(),
            child: const RamadanPage(),
          ),
          language: lang,
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(SpiritualVerseCard), findsOneWidget);
      expect(
        t.widget<SpiritualVerseCard>(find.byType(SpiritualVerseCard)).isArabic,
        lang == 'ar',
      );
      await t.pumpWidget(localizedApp(const ZakatScreen(), language: lang));
      await t.pumpAndSettle();
      expect(find.byType(SpiritualVerseCard), findsOneWidget);
      expect(
        t
            .widget<SpiritualVerseCard>(find.byType(SpiritualVerseCard))
            .verseReferenceEn,
        contains('57:18'),
      );
      expect(t.takeException(), isNull);
    });
  }
}
