import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';

class ToggleVerseLikeUseCase {
  final LikedAyahsDataSource repository;

  ToggleVerseLikeUseCase(this.repository);

  Future<Map<String, List<int>>> call({
    required String surahIndex,
    required int verseNumber,
  }) {
    return repository.toggleAyahLike(
      surahIndex: surahIndex,
      verseNumber: verseNumber,
    );
  }
}
