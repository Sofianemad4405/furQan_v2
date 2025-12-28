import 'package:furqan/core/dumb/reading/data/data_source/remote/liked_ayahs_remote_data_source.dart';

class ToggleVerseLikeUseCase {
  final LikedAyahsRemoteDataSource repository;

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
