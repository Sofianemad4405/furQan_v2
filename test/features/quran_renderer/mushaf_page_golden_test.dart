// Golden images of whole Mushaf pages. They catch layout regressions that
// unit tests cannot see: line breaks, justification, headers and margins.
//
// Regenerate with: flutter test --update-goldens test/features/quran_renderer
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/quran_page_view.dart';

Future<void> _loadFont(String family, String asset) async {
  await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required int page,
  required Size size,
  int theme = 0,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await _loadFont(
      'IBM Plex Sans Arabic',
      'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    );
    await _loadFont('QCF2BSML', 'assets/uthmani_fonts/QCF2BSML.woff');
  });
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: QuranPageView(pageNumber: page, themeIndex: theme),
        ),
      ),
    ),
  );
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
  }
}

void main() {
  const phone = Size(390, 844);
  const small = Size(320, 568);
  const cases = <(int, Size, int, String)>[
    (1, phone, 0, 'p001_phone'),
    (2, phone, 0, 'p002_phone'),
    (3, phone, 0, 'p003_phone'),
    (76, phone, 0, 'p076_phone'),
    (77, phone, 0, 'p077_phone'),
    (307, phone, 2, 'p307_phone_sepia'),
    (604, phone, 3, 'p604_phone_night'),
    (3, small, 0, 'p003_small'),
    (562, phone, 4, 'p562_phone_black'),
  ];
  for (final (page, size, theme, name) in cases) {
    testWidgets('page $name', (tester) async {
      await _pumpPage(tester, page: page, size: size, theme: theme);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(QuranPageView),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
