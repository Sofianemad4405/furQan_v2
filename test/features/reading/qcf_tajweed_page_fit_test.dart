import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/reading/presentation/widgets/qcf_tajweed_page.dart';

/// Serves deliberately long verses so the page cannot fit at the
/// width-derived font size.
class _LongVersesSource extends TajweedLocalDataSource {
  final reads = <(int, int?, int?)>[];

  @override
  Future<Map<int, List<String>>> getAyahsBySurah(
    int surahNumber, {
    int? start,
    int? end,
  }) async {
    reads.add((surahNumber, start, end));
    return {
      for (var ayah = start ?? 1; ayah <= (end ?? 300); ayah++)
        ayah: List.filled(
          40,
          '<rule class=ghunnah>وَإِذْ</rule> قَالَ رَبُّكَ لِلْمَلَٰٓئِكَةِ',
        ),
    };
  }
}

void main() {
  testWidgets('Tajweed reuses page data across highlight and theme changes', (
    tester,
  ) async {
    final source = _LongVersesSource();
    Future<void> show(int page, {bool dark = false}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: QcfTajweedPage(
            pageNumber: page,
            dataSource: source,
            isDark: dark,
            verseBackgroundColor: (_, _) => dark ? Colors.green : null,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(3);
    await show(3, dark: true);
    expect(source.reads, [(2, 6, 16)]);
    await show(4);
    expect(source.reads, [(2, 6, 16), (2, 17, 24)]);
  });

  group('fitTajweedFontSize', () {
    test('keeps the maximum size when content already fits', () {
      expect(
        fitTajweedFontSize(
          maxFontSize: 20,
          availableHeight: 500,
          measure: (size) => size * 10,
        ),
        20,
      );
    });

    test('shrinks until the measured height fits', () {
      final size = fitTajweedFontSize(
        maxFontSize: 30,
        availableHeight: 400,
        measure: (size) => size * 25,
      );
      expect(size * 25, lessThanOrEqualTo(400));
      expect(size, greaterThan(15.5));
    });

    test('falls back to the minimum when nothing fits', () {
      expect(
        fitTajweedFontSize(
          maxFontSize: 30,
          availableHeight: 10,
          measure: (size) => size * 25,
        ),
        12,
      );
    });
  });

  testWidgets('overflowing Tajweed page can still scroll to its last verse', (
    tester,
  ) async {
    final loader = FontLoader('Amiri')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/Amiri-Regular.ttf').readAsBytesSync(),
          ),
        ),
      );
    await loader.load();

    for (final scale in [1.0, 1.5]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: 320,
                height: 450,
                child: QcfTajweedPage(
                  pageNumber: 6,
                  dataSource: _LongVersesSource(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final state = tester.state<ScrollableState>(find.byType(Scrollable));
      final position = state.position;
      expect(
        position.maxScrollExtent == 0 ||
            position.physics.shouldAcceptUserOffset(position),
        isTrue,
        reason:
            'At scale $scale the last ${position.maxScrollExtent}px '
            'would be unreachable.',
      );
    }
  });
}
