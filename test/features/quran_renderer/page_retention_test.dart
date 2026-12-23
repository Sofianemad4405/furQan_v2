import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/cached_quran_page.dart';

void main() {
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
