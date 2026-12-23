import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/quran_renderer/rendering/qcf_font_loader.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/cached_quran_page.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/quran_page_view.dart';

void main() {
  testWidgets('the reader warms adjacent fonts without loading distant pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = PageController(initialPage: 299);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: PageView.builder(
          controller: controller,
          allowImplicitScrolling: true,
          itemCount: 604,
          itemBuilder: (_, index) =>
              CachedQuranPage(child: QuranPageView(pageNumber: index + 1)),
        ),
      ),
    );
    final fonts = QcfFontLoader.instance;
    for (var i = 0; i < 20 && ![299, 300, 301].every(fonts.isLoaded); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    expect([299, 300, 301].every(fonts.isLoaded), isTrue);
    expect(fonts.isLoaded(298), isFalse);
    expect(fonts.isLoaded(302), isFalse);
  });

  testWidgets('only the viewport and its neighbours stay mounted', (
    tester,
  ) async {
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: PageView.builder(
          controller: controller,
          allowImplicitScrolling: true,
          itemCount: 604,
          itemBuilder: (_, index) =>
              CachedQuranPage(child: Text('Page $index')),
        ),
      ),
    );
    for (var i = 1; i < 30; i++) {
      controller.jumpToPage(i);
      await tester.pumpAndSettle();
    }
    final pages = find.byType(CachedQuranPage, skipOffstage: false);
    expect(pages.evaluate().length, lessThanOrEqualTo(3));
    expect(find.text('Page 0', skipOffstage: false), findsNothing);
    controller.jumpToPage(0);
    await tester.pumpAndSettle();
    expect(find.text('Page 0'), findsOneWidget);
  });
}
