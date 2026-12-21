import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/surah_download_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'duplicates and immediate retries cannot take over a pending file',
    () async {
      final directory = await Directory.systemTemp.createTemp();
      final ready = Completer<String>();
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (_) {
        calls++;
        return ready.future;
      });
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await directory.delete(recursive: true);
      });

      final service = SurahDownloadService.instance;
      Future<String?> start() => service.downloadSurah(
        audioUrl: 'https://example.invalid/audio',
        surahNumber: 1,
        reciterId: 2,
        moshafId: 3,
        reciterName: 'Test',
        surahName: 'Test',
      );
      final first = start();
      final duplicate = start();
      service.cancelDownload(surahNumber: 1, reciterId: 2, moshafId: 3);
      final retry = start();
      ready.complete(directory.path);
      expect(
        await Future.wait([first, duplicate, retry]),
        everyElement(isNull),
      );
      expect(calls, 1);
      expect(service.singleState.value.isDownloading, isFalse);
    },
  );

  test('only accepts a matching final range for resumed audio', () {
    const size = SurahDownloadService.resumedFileSize;
    expect(size('bytes 400-999/1000', 400), 1000);
    for (final range in [
      null,
      'bytes 0-999/1000',
      'bytes 400-799/1000',
      'bytes 401-999/1000',
      'bytes 400-999/*',
      'bytes 400-399/400',
    ]) {
      expect(() => size(range, 400), throwsFormatException, reason: range);
    }
  });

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
      expect(validate(bytesOnDisk: 1001), isNotNull);
    });
  });
}
