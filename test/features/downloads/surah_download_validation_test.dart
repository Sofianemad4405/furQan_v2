import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/surah_download_service.dart';

void main() {
  String? validate({
    bool cancelled = false,
    bool streamCompleted = true,
    int bytesOnDisk = 1000,
    int? expectedBytes = 1000,
  }) => SurahDownloadService.validateCompletedDownload(
    cancelled: cancelled,
    streamCompleted: streamCompleted,
    bytesOnDisk: bytesOnDisk,
    expectedBytes: expectedBytes,
  );

  group('SurahDownloadService.validateCompletedDownload', () {
    test('accepts a complete download', () {
      expect(validate(), isNull);
      expect(validate(expectedBytes: null), isNull);
    });

    test('rejects a partial file left by a cancel during retry backoff', () {
      expect(
        validate(cancelled: true, streamCompleted: false, bytesOnDisk: 400),
        isNotNull,
      );
    });

    test('rejects a loop that ended without finishing the stream', () {
      expect(validate(streamCompleted: false), isNotNull);
    });

    test('rejects empty and truncated files', () {
      expect(validate(bytesOnDisk: 0), isNotNull);
      expect(validate(bytesOnDisk: 999), isNotNull);
    });
  });
}
