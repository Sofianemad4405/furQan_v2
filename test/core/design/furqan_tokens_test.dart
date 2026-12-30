import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/features/home/presentation/widgets/stat_card.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('FurqanPalette text tokens meet WCAG AA (4.5:1) on their surface', () {
    for (final entry in {
      'light': FurqanPalette.light,
      'dark': FurqanPalette.dark,
    }.entries) {
      final p = entry.value;
      test(entry.key, () {
        expect(_contrast(p.textPrimary, p.surface), greaterThanOrEqualTo(4.5));
        expect(_contrast(p.textMuted, p.surface), greaterThanOrEqualTo(4.5));
        expect(_contrast(p.accentText, p.surface), greaterThanOrEqualTo(4.5));
        expect(_contrast(p.goldText, p.surface), greaterThanOrEqualTo(4.5));
        // Icons and other non-text marks need 3:1.
        expect(_contrast(p.accent, p.surface), greaterThanOrEqualTo(3));
      });
    }
  });

  testWidgets('StatCard announces label and value and is a tappable button', (
    tester,
  ) async {
    var taps = 0;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [FurqanPalette.light]),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 110,
              child: StatCard(
                label: 'Ayahs',
                value: '12',
                icon: Icons.auto_stories_outlined,
                color: FurqanColors.emerald,
                onTap: () => taps++,
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(StatCard)),
      matchesSemantics(label: 'Ayahs: 12', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSize(find.byType(StatCard)).height,
      greaterThanOrEqualTo(FurqanTouch.minTarget),
    );

    await tester.tap(find.byType(StatCard));
    expect(taps, 1);
    handle.dispose();
  });
}
