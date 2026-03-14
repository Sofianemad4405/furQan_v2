import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/hadith/data/models/book_model.dart';
import 'package:furqan/features/hadith/data/models/chapter_model.dart';
import 'package:furqan/features/hadith/data/models/hadith_model.dart';
import 'package:furqan/features/hadith/data/repositories/hadith_repository.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';

/// Cubit for managing Ahadith state
class AhadithCubit extends Cubit<AhadithState> {
  final HadithRepository repository;

  AhadithCubit({HadithRepository? repository})
    : repository = repository ?? HadithRepository(),
      super(const AhadithInitial());

  /// Initialize and load books
  Future<void> init() async {
    await loadBooks();
  }

  /// Load all hadith books
  Future<void> loadBooks() async {
    //emit(const AhadithBooksLoading());

    try {
      final books = await repository.getAllBooks();
      final filteredBooks = books.where((book) {
        final name = book.name.toLowerCase();
        final en = book.titleEn.toLowerCase();
        final ar = book.titleAr;

        final isNawawi =
            name.contains('nawawi') ||
            name.contains('40') ||
            en.contains('nawawi') ||
            en.contains('forty') ||
            ar.contains('الأربعون النووية');

        return !isNawawi;
      }).toList();

      emit(AhadithBooksLoaded(books: filteredBooks));
    } catch (e) {
      log('🔴 Error loading hadith books: $e');
      emit(const AhadithError(message: 'errors_general'));
    }
  }

  /// Load chapters for a book
  Future<void> loadChapters(BookModel book) async {
    //emit(AhadithChaptersLoading(book: book));

    try {
      final chapters = await repository.getChapters(book.id);
      emit(AhadithChaptersLoaded(book: book, chapters: chapters));
    } catch (e) {
      log('🔴 Error loading chapters: $e');
      emit(const AhadithError(message: 'errors_general'));
    }
  }

  /// Load hadiths for a chapter
  Future<void> loadHadiths({
    required BookModel book,
    required ChapterModel chapter,
  }) async {
    // emit(AhadithHadithsLoading(book: book, chapter: chapter));

    try {
      final hadiths = await repository.getHadithsByChapter(
        bookId: book.id,
        chapterId: chapter.id,
      );
      emit(
        AhadithHadithsLoaded(book: book, chapter: chapter, hadiths: hadiths),
      );
    } catch (e) {
      log('🔴 Error loading hadiths: $e');
      emit(const AhadithError(message: 'errors_general'));
    }
  }

  /// Search hadiths
  Future<void> searchHadiths({
    required String query,
    int? bookId,
    int page = 1,
  }) async {
    if (query.trim().isEmpty) return;

    emit(AhadithSearching(query: query));

    try {
      final results = await repository.searchHadiths(
        query: query,
        bookId: bookId,
        page: page,
      );
      final totalCount = await repository.getSearchResultCount(
        query: query,
        bookId: bookId,
      );
      emit(
        AhadithSearchResults(
          query: query,
          results: results,
          totalCount: totalCount,
        ),
      );
    } catch (e) {
      log('🔴 Error searching hadiths: $e');
      emit(const AhadithError(message: 'errors_general'));
    }
  }

  /// Get random hadith
  Future<HadithModel?> getRandomHadith({int? bookId}) async {
    try {
      return await repository.getRandomHadith(bookId: bookId);
    } catch (e) {
      log('🔴 Error getting random hadith: $e');
      return null;
    }
  }

  /// Go back to books
  void goToBooks() {
    loadBooks();
  }
}
