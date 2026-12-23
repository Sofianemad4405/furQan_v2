import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_page_controls.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('one-handed controls preserve $direction swipes and taps', (
      tester,
    ) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: controller,
                    itemCount: 3,
                    itemBuilder: (_, index) => Center(child: Text('$index')),
                  ),
                ),
                MushafPageControls(
                  controller: controller,
                  color: Colors.black,
                  child: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.dragFrom(
        tester.getCenter(find.byType(PageView)),
        Offset(direction == TextDirection.ltr ? -600 : 600, 0),
      );
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      await tester.tap(find.byIcon(Icons.arrow_forward_ios_rounded));
      await tester.pumpAndSettle();
      expect(controller.page, 2);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
