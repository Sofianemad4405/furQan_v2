import 'dart:io';
import 'dart:typed_data';

import 'package:furqan/features/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';

class ReadingCacheDataSourceImpl implements ReadingCacheDataSource {
  final Directory cacheDir;

  ReadingCacheDataSourceImpl(this.cacheDir);

  String _filePath(String surahIndex, int verseNumber) {
    // surahIndex can be either pure number (e.g., "001") or reciter-prefixed (e.g., "reciter_001")
    // Keep the format for proper caching per reciter
    final sanitizedIndex = surahIndex.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    return '${cacheDir.path}/s${sanitizedIndex}_v$verseNumber.mp3';
  }

  @override
  Future<bool> isVerseCached({
    required String surahIndex,
    required int verseNumber,
  }) async {
    return File(_filePath(surahIndex, verseNumber)).exists();
  }

  @override
  Future<String> getCachedVersePath({
    required String surahIndex,
    required int verseNumber,
  }) async {
    return _filePath(surahIndex, verseNumber);
  }

  @override
  Future<String> cacheVerseAudio({
    required String surahIndex,
    required int verseNumber,
    required Uint8List bytes,
  }) async {
    final file = File(_filePath(surahIndex, verseNumber));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<void> removeCachedVerse({
    required String surahIndex,
    required int verseNumber,
  }) async {
    final file = File(_filePath(surahIndex, verseNumber));
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<List<({String surahIndex, int verseNumber, String? reciterId})>>
  listCachedVerses() async {
    if (!await cacheDir.exists()) return [];

    final List<({String surahIndex, int verseNumber, String? reciterId})>
    cached = [];
    final files = cacheDir.listSync();

    for (final file in files) {
      if (file is File && file.path.endsWith('.mp3')) {
        final fileName = file.path.split('/').last;
        // Expected formats:
        // - Simple: s001_v1.mp3 or s1_v1.mp3
        // - With reciter: sreciter-id_001_v1.mp3

        // Try simple format first: s{surahIndex}_v{verseNumber}.mp3
        final simpleRegex = RegExp(r'^s(\d+)_v(\d+)\.mp3$');
        var match = simpleRegex.firstMatch(fileName);

        if (match != null) {
          final surahIndex = match.group(1)!;
          final verseNumber = int.parse(match.group(2)!);
          cached.add((
            surahIndex: surahIndex,
            verseNumber: verseNumber,
            reciterId: null,
          ));
        } else {
          // Try reciter-prefixed format: s{reciterId}_{surahIndex}_v{verseNumber}.mp3
          final reciterRegex = RegExp(r'^s([a-zA-Z0-9_-]+)_(\d+)_v(\d+)\.mp3$');
          match = reciterRegex.firstMatch(fileName);

          if (match != null) {
            final reciterId = match.group(1)!;
            final surahIndex = match.group(2)!;
            final verseNumber = int.parse(match.group(3)!);
            cached.add((
              surahIndex: surahIndex,
              verseNumber: verseNumber,
              reciterId: reciterId,
            ));
          }
        }
      }
    }
    return cached;
  }
}
