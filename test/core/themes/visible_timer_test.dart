import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/widgets/visible_timer.dart';

void main() {
  testWidgets('a countdown refreshes once on resume and never while paused', (
    tester,
  ) async {
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    var calls = 0;
    void update() => calls++;
    final timer = VisibleTimer(
      const Duration(seconds: 1),
      update,
      onStart: update,
    );
    var enabled = true;
    Widget app() => Builder(
      builder: (context) {
        timer.update(context, enabled: enabled);
        return const SizedBox();
      },
    );
    await tester.pumpWidget(app());
    await tester.pumpWidget(app());
    expect(calls, 1);
    await tester.pump(const Duration(seconds: 5));
    expect(calls, 6);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(minutes: 1));
    expect(calls, 6);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(calls, 7);
    enabled = false;
    await tester.pumpWidget(app());
    await tester.pump(const Duration(minutes: 1));
    expect(calls, 7);
    timer.dispose();
  });
}
