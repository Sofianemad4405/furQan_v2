import 'entities/book_model.dart';
import 'entities/chapter_model.dart';
import 'entities/hadith_model.dart';

abstract interface class HadithLibrary {
  Future<List<BookModel>> getAllBooks();
  Future<List<ChapterModel>> getChapters(int bookId);
  Future<List<HadithModel>> getHadithsByChapter({
    required int bookId,
    required int chapterId,
  });
  Future<List<HadithModel>> searchHadiths({
    required String query,
    int? bookId,
    int page = 1,
    int pageSize = 20,
  });
  Future<int> getSearchResultCount({required String query, int? bookId});
  Future<HadithModel?> getRandomHadith({int? bookId});
}
