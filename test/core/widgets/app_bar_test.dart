import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/widgets/app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

void main() {
  for (final inset in [0.0, 48.0]) {
    testWidgets('home app bar preserves its height with top inset $inset', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 873);
      tester.view.padding = FakeViewPadding(top: inset);
      addTearDown(tester.view.reset);

      const bar = ModernAppBar();
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en')],
          startLocale: const Locale('en'),
          saveLocale: false,
          path: 'assets/translations',
          assetLoader: TestTranslations(),
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const Scaffold(appBar: bar),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(ModernAppBar)).height,
        inset + bar.preferredSize.height,
      );
      expect(
        tester.getTopLeft(find.byType(Image)).dy,
        greaterThanOrEqualTo(inset),
      );
    });
  }
}
