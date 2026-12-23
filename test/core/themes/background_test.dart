import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/prefs.dart';

void main() {
  for (final dark in [true, false]) {
    testWidgets(
      'background repaints without rebuilding and respects reduced motion (dark=$dark)',
      (tester) async {
        final animations = Prefs.animationsNotifier;
        final decorations = Prefs.decorationsNotifier;
        final oldAnimation = animations.value;
        final oldDecoration = decorations.value;
        addTearDown(() {
          animations.value = oldAnimation;
          decorations.value = oldDecoration;
        });
        animations.value = true;
        decorations.value = true;
        Widget scene({bool reduced = false}) => MaterialApp(
          theme: dark ? ThemeData.dark() : ThemeData.light(),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(400, 800),
              disableAnimations: reduced,
            ),
            child: const AnimatedBackground(),
          ),
        );
        await tester.pumpWidget(scene());
        final painters = find.descendant(
          of: find.byType(AnimatedBackground),
          matching: find.byType(CustomPaint),
        );
        final initial = tester.widgetList<CustomPaint>(painters).toList();
        expect(initial, hasLength(2));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.hasScheduledFrame, isTrue);
        expect(
          tester.widgetList<CustomPaint>(painters),
          orderedEquals(initial),
        );
        animations.value = false;
        await tester.pumpAndSettle();
        expect(painters, findsOneWidget);
        await tester.pumpWidget(scene(reduced: true));
        animations.value = true;
        await tester.pumpAndSettle();
        expect(painters, findsOneWidget);
        decorations.value = false;
        await tester.pumpAndSettle();
        expect(painters, findsNothing);
      },
    );
  }
}
