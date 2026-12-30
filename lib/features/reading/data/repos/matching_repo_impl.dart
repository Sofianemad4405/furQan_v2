import 'package:furqan/features/reading/domain/repo/matching_repo.dart';
import 'package:furqan/features/reading/data/data_source/local/matching_ayah_data_source.dart';
import 'package:furqan/features/reading/domain/entities/similar_ayah_model.dart';

class MatchingRepositoryImpl implements MatchingRepository {
  final MatchingAyahLocalDataSource dataSource;

  MatchingRepositoryImpl(this.dataSource);

  @override
  Future<List<SimilarAyahModel>> getSimilarAyahs(
    int surahNo,
    int ayahNo,
  ) async {
    // Only return top matches or filter? Maybe top 10?
    // For now the SQL query already sorts by score, so we can just return all or slice here.
    final list = await dataSource.getSimilarAyahs(surahNo, ayahNo);
    // Maybe filter for high scores?
    return list;
  }
}
