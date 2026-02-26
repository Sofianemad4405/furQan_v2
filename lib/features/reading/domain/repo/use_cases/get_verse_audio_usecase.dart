import 'package:furqan/features/reading/domain/entities/verse_audio.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';

class GetVerseAudioUseCase {
  final ReadingRepository repository;

  GetVerseAudioUseCase(this.repository);

  Future<VerseAudio> call(
    String surahIndex,
    int verseNumber, {
    String? reciterId,
  }) {
    return repository.getVerseAudio(
      surahIndex,
      verseNumber,
      reciterId: reciterId,
    );
  }
}
