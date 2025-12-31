import 'dart:io';
import 'dart:typed_data';

import 'package:furqan/core/dumb/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';

class ReadingCacheDataSourceImpl implements ReadingCacheDataSource {
  final Directory cacheDir;

  ReadingCacheDataSourceImpl(this.cacheDir);

  String _filePath(String surahIndex, int verseNumber) {
    final surahFormatted = int.parse(surahIndex).toString().padLeft(3, '0');
    return '${cacheDir.path}/s${surahFormatted}_v$verseNumber.mp3';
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
}
