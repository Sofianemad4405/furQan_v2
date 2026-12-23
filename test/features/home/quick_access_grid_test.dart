import 'package:flutter/services.dart';
import 'package:furqan/features/home/presentation/home_prayer_clock.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/home/presentation/widgets/quick_access_grid.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

void main() {
  testWidgets('Home opens bundled Ramadan readings and the Zakat calculator', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    tester.view.physicalSize = const Size(520, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Decode the large bundled asset outside the fake widget clock.
    await tester.runAsync(
      () => rootBundle.loadString('assets/data/ramadan_admonitions.json'),
    );
    final clock = HomePrayerClock(
      UnifiedPrayerTimesRepository(await SharedPreferences.getInstance()),
    );
    addTearDown(clock.dispose);
    await tester.pumpWidget(
      localizedApp(
        Scaffold(
          body: SingleChildScrollView(
            child: QuickAccessGrid(isDark: false, clock: clock),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Ramadan', 'Zakat Calculator']) {
      final button = find.text(label);
      expect(button, findsOneWidget);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      if (label == 'Ramadan') {
        expect(find.text('Daily reflections'), findsOneWidget);
        await tester.tap(find.text('Daily reflections'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Sincerity in Fasting'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      } else {
        expect(find.byType(TextField), findsWidgets);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
  for (final language in ['en', 'ar']) {
    testWidgets('quick access cards wrap at large text sizes in $language', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final clock = HomePrayerClock(
        UnifiedPrayerTimesRepository(await SharedPreferences.getInstance()),
      );
      addTearDown(clock.dispose);
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: QuickAccessGrid(isDark: true, clock: clock),
              ),
            ),
          ),
          language: language,
          scale: 1.5,
        ),
      );
      await tester.pumpAndSettle();
      final label = find.text('home_quick_adhkar_and_duaas_subtitle'.tr());
      expect(tester.widget<Text>(label).maxLines, isNull);
      expect(tester.getSize(label).height, greaterThan(20));
    });
  }
}
