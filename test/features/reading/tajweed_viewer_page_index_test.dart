import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/presentation/screens/tajweed_viewer_screen.dart';

void main() {
  test('maps mushaf pages to portrait and landscape PageView indexes', () {
    int index(int page, Orientation o) =>
        tajweedPageIndexFor(page, o);

    expect(index(1, Orientation.portrait), 0);
    expect(index(100, Orientation.portrait), 99);

    // Spreads are (1,2), (3,4), ... so page 100 lives in spread (99,100).
    expect(index(99, Orientation.landscape), 49);
    expect(index(100, Orientation.landscape), 49);
    expect(index(604, Orientation.landscape), 301);
  });
}
