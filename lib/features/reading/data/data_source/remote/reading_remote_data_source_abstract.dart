import 'dart:typed_data';

abstract class ReadingRemoteDataSource {
  /// Download verse audio bytes
  /// [reciterId] - ID of the reciter (from RecitationLocalDataSource.availableReciters)
  Future<Uint8List> downloadVerseAudio({
    required String surahIndex,
    required int verseNumber,
    String? reciterId,
  });
}
