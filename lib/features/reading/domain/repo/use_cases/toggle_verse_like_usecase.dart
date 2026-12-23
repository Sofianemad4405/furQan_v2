import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';

class ToggleVerseLikeUseCase {
  final BookmarkRepository repository;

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
