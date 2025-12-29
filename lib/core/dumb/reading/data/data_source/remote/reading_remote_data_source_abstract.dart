import 'dart:typed_data';

abstract class ReadingRemoteDataSource {
  Future<Uint8List> downloadVerseAudio({
    required String surahIndex,
    required int verseNumber,
  });
}
