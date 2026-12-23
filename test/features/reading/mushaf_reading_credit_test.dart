import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/domain/mushaf_reading_credit.dart';

void main() {
  group('MushafReadingCredit.pageDwell', () {
    test('scales with letters within the min/max bounds', () {
      expect(MushafReadingCredit.pageDwell(0), MushafReadingCredit.minPageDwell);
      expect(MushafReadingCredit.pageDwell(400), const Duration(seconds: 20));
      expect(
        MushafReadingCredit.pageDwell(5000),
        MushafReadingCredit.maxPageDwell,
      );
    });
  });

  group('MushafReadingCredit.isSurahFinished', () {
    test('requires every page of the surah, not just the last one', () {
      expect(
        MushafReadingCredit.isSurahFinished(
          creditedPages: {49},
          firstPage: 2,
          lastPage: 49,
        ),
        isFalse,
      );
      expect(
        MushafReadingCredit.isSurahFinished(
          creditedPages: {for (var p = 2; p <= 49; p++) p},
          firstPage: 2,
          lastPage: 49,
        ),
        isTrue,
      );
    });

    test('a single-page surah is finished once that page is credited', () {
      expect(
        MushafReadingCredit.isSurahFinished(
          creditedPages: {604},
          firstPage: 604,
          lastPage: 604,
        ),
        isTrue,
      );
    });
  });
}
