import 'package:furqan/features/hadith/domain/hadith_library.dart';
import 'package:furqan/features/hadith/data/database/hadith_dao.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/domain/entities/chapter_model.dart';
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';

/// Repository for accessing hadith data
class HadithRepository implements HadithLibrary {
  final HadithDao _dao;

  HadithRepository({HadithDao? dao}) : _dao = dao ?? HadithDao();

  // ============================================================
  // BOOKS
  // ============================================================

  /// Get all hadith books/collections
  @override
  Future<List<BookModel>> getAllBooks() => _dao.getAllBooks();

  /// Get book by ID
  Future<BookModel?> getBookById(int id) => _dao.getBookById(id);

  /// Get book by name (e.g., 'bukhari', 'muslim')
  Future<BookModel?> getBookByName(String name) => _dao.getBookByName(name);

  // ============================================================
  // CHAPTERS
  // ============================================================

  /// Get all chapters for a book
  @override
  Future<List<ChapterModel>> getChapters(int bookId) =>
      _dao.getChaptersByBookId(bookId);

  /// Get chapters with pagination
  Future<List<ChapterModel>> getChaptersPaginated({
    required int bookId,
    int page = 1,
    int pageSize = 20,
  }) {
    final offset = (page - 1) * pageSize;
    return _dao.getChaptersPaginated(
      bookId: bookId,
      limit: pageSize,
      offset: offset,
    );
  }

  // ============================================================
  // HADITHS
  // ============================================================

  /// Get hadiths for a chapter
  @override
  Future<List<HadithModel>> getHadithsByChapter({
    required int bookId,
    required int chapterId,
  }) => _dao.getHadithsByChapterId(bookId: bookId, chapterId: chapterId);

  /// Get hadiths with pagination
  Future<List<HadithModel>> getHadithsPaginated({
    required int bookId,
    int? chapterId,
    int page = 1,
    int pageSize = 20,
  }) {
    final offset = (page - 1) * pageSize;
    return _dao.getHadithsPaginated(
      bookId: bookId,
      chapterId: chapterId,
      limit: pageSize,
      offset: offset,
    );
  }

  /// Get hadith by its number in the book
  Future<HadithModel?> getHadithByNumber({
    required int bookId,
    required int number,
  }) => _dao.getHadithByNumber(bookId: bookId, hadithNumber: number);

  /// Get hadith count
  Future<int> getHadithCount(int bookId) => _dao.getHadithCount(bookId);

  /// Get hadith count for chapter
  Future<int> getHadithCountByChapter({
    required int bookId,
    required int chapterId,
  }) => _dao.getHadithCountByChapter(bookId: bookId, chapterId: chapterId);

  // ============================================================
  // SEARCH
  // ============================================================

  /// Search hadiths
  @override
  Future<List<HadithModel>> searchHadiths({
    required String query,
    int? bookId,
    int page = 1,
    int pageSize = 20,
  }) {
    final offset = (page - 1) * pageSize;
    return _dao.searchHadiths(
      query: query,
      bookId: bookId,
      limit: pageSize,
      offset: offset,
    );
  }

  /// Get search result count
  @override
  Future<int> getSearchResultCount({required String query, int? bookId}) =>
      _dao.getSearchResultCount(query: query, bookId: bookId);

  // ============================================================
  // RANDOM
  // ============================================================

  /// Get random hadith
  @override
  Future<HadithModel?> getRandomHadith({int? bookId}) =>
      _dao.getRandomHadith(bookId: bookId);
}
