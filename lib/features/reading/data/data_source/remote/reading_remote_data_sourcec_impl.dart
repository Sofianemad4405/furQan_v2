import 'dart:developer';
import 'dart:typed_data';

import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/data/data_source/remote/reading_remote_data_source_abstract.dart';

class ReadingRemoteDataSourceImpl implements ReadingRemoteDataSource {
  final RecitationLocalDataSource _recitationDataSource;

  ReadingRemoteDataSourceImpl(this._recitationDataSource);

  @override
  Future<Uint8List> downloadVerseAudio({
    required String surahIndex,
    required int verseNumber,
    String? reciterId,
  }) async {
    final reciter = reciterId ?? RecitationLocalDataSource.defaultReciterId;
    final surahNumber = int.parse(surahIndex);

    log(
      '🎵 Fetching audio for surah $surahNumber verse $verseNumber from reciter: $reciter',
    );

    // Get the audio URL from local SQLite database
    final audioInfo = await _recitationDataSource.getVerseAudioInfo(
      reciterId: reciter,
      surahNumber: surahNumber,
      ayahNumber: verseNumber,
    );

    if (audioInfo == null) {
      throw Exception(
        'Audio not found for surah $surahNumber verse $verseNumber',
      );
    }

    // Download the audio from the URL
    final bytes = await _recitationDataSource.downloadAudioFromUrl(
      audioInfo.audioUrl,
    );

    if (bytes == null) {
      throw Exception('Failed to download audio from ${audioInfo.audioUrl}');
    }

    return bytes;
  }
}
