import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/reading/presentation/widgets/qcf_tajweed_page.dart';

/// Serves deliberately long verses so the page cannot fit at the
/// width-derived font size.
class _LongVersesSource extends TajweedLocalDataSource {
  @override
  Future<Map<int, List<String>>> getAyahsBySurah(int surahNumber) async => {
        for (var ayah = 1; ayah <= 300; ayah++)
          ayah: List.filled(
            40,
            '<rule class=ghunnah>وَإِذْ</rule> قَالَ رَبُّكَ لِلْمَلَٰٓئِكَةِ',
          ),
      };
}

void main() {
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
        reason: 'At scale $scale the last ${position.maxScrollExtent}px '
            'would be unreachable.',
      );
    }
  });
}
