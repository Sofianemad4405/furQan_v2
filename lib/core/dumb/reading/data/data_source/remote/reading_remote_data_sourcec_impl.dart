import 'dart:typed_data';

import 'package:furqan/core/dumb/reading/data/data_source/remote/reading_remote_data_source_abstract.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReadingRemoteDataSourceImpl implements ReadingRemoteDataSource {
  final SupabaseClient supabase;

  ReadingRemoteDataSourceImpl(this.supabase);

  @override
  Future<Uint8List> downloadVerseAudio({
    required String surahIndex,
    required int verseNumber,
  }) async {
    final surahFormatted = int.parse(surahIndex).toString().padLeft(3, '0');
    final verseFormatted = verseNumber.toString().padLeft(3, '0');

    // Path format: audio/surah_001/001.mp3
    final filePath = 'audio/surah_$surahFormatted/$verseFormatted.mp3';

    final response = await supabase.storage
        .from('quran-audio')
        .download(filePath);

    return response;
  }
}
