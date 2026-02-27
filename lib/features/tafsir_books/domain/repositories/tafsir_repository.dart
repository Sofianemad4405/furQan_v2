import '../entities/tafsir_book.dart';

abstract class TafsirRepository {
  /// Fetch a sorted list of all available Tafsir Books.
  /// Pass [userLocale] (e.g. 'ar', 'en') so books in the user's language
  /// appear first, ordered by popularity, followed by others alphabetically.
  Future<List<TafsirBook>> getAvailableBooks({String userLocale = 'ar'});

  /// Downloads the Tafsir JSON from CDN and saves to disk
  Future<void> downloadBook(
    TafsirBook book, {
    void Function(double)? onProgress,
  });

  /// Checks if a book is already downloaded locally
  Future<bool> isBookDownloaded(String bookId);

  /// Fetches local JSON content for a specific surah using an isolate
  Future<List<dynamic>> getTafsirForSurah(String bookId, int surahNumber);

  /// Check health / delete corrupted
  Future<void> deleteBook(String bookId);
}
