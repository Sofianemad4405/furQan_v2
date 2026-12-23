import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/presentation/reading_clock.dart';

void main() {
  testWidgets(
    'verse reader saves once per minute and flushes on pause, reset and exit',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final saves = <double>[];
      var ticks = 0;
      final clock = ReadingClock(
        saveMinutes: saves.add,
        onSecond: () => ticks++,
      );
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            clock.update(context);
            return const SizedBox();
          },
        ),
      );
      await tester.pump(const Duration(seconds: 65));
      expect(ticks, 65);
      expect(saves, [1.0]);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(minutes: 2));
      expect(ticks, 65);
      expect(saves, [1.0, 5 / 60]);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 7));
      clock.reset();
      expect(clock.value, 0);
      await tester.pump(const Duration(seconds: 3));
      clock.dispose();
      expect(saves, [1.0, 5 / 60, 7 / 60, 3 / 60]);
    },
  );

  testWidgets('covered, hidden and disabled readers do not accrue time', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final saves = <double>[];
    final clock = ReadingClock(saveMinutes: saves.add);
    final nav = GlobalKey<NavigatorState>();
    var visible = true;
    var enabled = true;
    Widget app() => MaterialApp(
      navigatorKey: nav,
      home: TickerMode(
        enabled: visible,
        child: Builder(
          builder: (context) {
            clock.update(context, enabled: enabled);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 20));
    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 2));
    expect(clock.value, 20);
    expect(saves, [20 / 60]);
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    visible = false;
    await tester.pumpWidget(app());
    await tester.pump(const Duration(minutes: 2));
    visible = true;
    enabled = false;
    await tester.pumpWidget(app());
    await tester.pump(const Duration(minutes: 2));
    expect(clock.value, 30);
    clock.dispose();
    expect(saves, [20 / 60, 10 / 60]);
  });
}
