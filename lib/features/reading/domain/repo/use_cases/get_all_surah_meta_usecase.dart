import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';

class GetAllSurahMetaUseCase {
  final ReadingRepository repository;

  GetAllSurahMetaUseCase(this.repository);

  Future<List<SurahMeta>> call() {
    return repository.getAllSurahMeta();
  }
}
