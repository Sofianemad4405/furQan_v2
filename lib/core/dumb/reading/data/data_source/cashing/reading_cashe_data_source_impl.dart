import 'dart:io';
import 'dart:typed_data';

import 'package:furqan/core/dumb/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';

class ReadingCacheDataSourceImpl implements ReadingCacheDataSource {
  final Directory cacheDir;

  ReadingCacheDataSourceImpl(this.cacheDir);

  String _filePath(String surahIndex, int verseNumber) {
    // surahIndex can be either pure number (e.g., "001") or reciter-prefixed (e.g., "reciter_001")
    // Keep the format for proper caching per reciter
    final sanitizedIndex = surahIndex.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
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
  Future<List<({String surahIndex, int verseNumber})>>
  listCachedVerses() async {
    if (!await cacheDir.exists()) return [];

    final List<({String surahIndex, int verseNumber})> cached = [];
    final files = cacheDir.listSync();

    for (final file in files) {
      if (file is File && file.path.endsWith('.mp3')) {
        final fileName = file.path.split('/').last;
        // Expected format: s001_v1.mp3
        final regex = RegExp(r'^s(\d+)_v(\d+)\.mp3$');
        final match = regex.firstMatch(fileName);

        if (match != null) {
          final surahIndex = int.parse(
            match.group(1)!,
          ).toString(); // Canonicalize "001" to "1"
          final verseNumber = int.parse(match.group(2)!);
          cached.add((surahIndex: surahIndex, verseNumber: verseNumber));
        }
      }
    }
    return cached;
  }
}
