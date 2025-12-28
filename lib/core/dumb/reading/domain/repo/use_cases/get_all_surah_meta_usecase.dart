import 'package:furqan/core/dumb/reading/domain/entities/surah_meta.dart';
import 'package:furqan/core/dumb/reading/domain/repo/reading_repo.dart';

class GetAllSurahMetaUseCase {
  final ReadingRepository repository;

  GetAllSurahMetaUseCase(this.repository);

  Future<List<SurahMeta>> call() {
    return repository.getAllSurahMeta();
  }
}
