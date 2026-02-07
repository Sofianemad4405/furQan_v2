import 'package:furqan/features/reading/data/models/similar_ayah_model.dart';

abstract class MatchingRepository {
  /// Returns a list of similar ayahs with metadata.
  Future<List<SimilarAyahModel>> getSimilarAyahs(int surahNo, int ayahNo);
}
