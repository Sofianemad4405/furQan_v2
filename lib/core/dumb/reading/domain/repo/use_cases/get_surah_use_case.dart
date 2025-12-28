import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/repo/reading_repo.dart';

class GetSurahUseCase {
  final ReadingRepository repository;

  GetSurahUseCase(this.repository);

  Future<Surah> call(String surahIndex) {
    return repository.getSurah(surahIndex);
  }
}
