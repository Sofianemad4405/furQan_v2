import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/tafsir_book.dart';
import '../../domain/repositories/tafsir_repository.dart';
import 'tafsir_books_state.dart';

class TafsirBooksCubit extends Cubit<TafsirBooksState> {
  final TafsirRepository repository;

  TafsirBooksCubit(this.repository) : super(TafsirBooksLoading());

  /// [userLocale] — BCP-47 language code of the current app locale (e.g. 'ar', 'en').
  /// Books in the user's language appear first, sorted by popularity.
  Future<void> loadBooks({String userLocale = 'ar'}) async {
    emit(TafsirBooksLoading());
    try {
      final books = await repository.getAvailableBooks(userLocale: userLocale);

      // Check which ones are already downloaded
      final updatedBooks = <TafsirBook>[];
      for (var book in books) {
        final isDownloaded = await repository.isBookDownloaded(book.id);
        updatedBooks.add(book.copyWith(isDownloaded: isDownloaded));
      }

      emit(TafsirBooksLoaded(books: updatedBooks));
    } catch (e) {
      emit(TafsirBooksError('Failed to load books: $e'));
    }
  }

  Future<void> downloadBook(TafsirBook book) async {
    if (state is! TafsirBooksLoaded) return;

    final currentState = state as TafsirBooksLoaded;
    final progressMap = Map<String, double>.from(currentState.downloadProgress);
    progressMap[book.id] = 0.0;
    emit(currentState.copyWith(downloadProgress: progressMap));

    try {
      await repository.downloadBook(
        book,
        onProgress: (progress) {
          if (isClosed) return;
          if (state is TafsirBooksLoaded) {
            final st = state as TafsirBooksLoaded;
            final map = Map<String, double>.from(st.downloadProgress);
            map[book.id] = progress;
            emit(st.copyWith(downloadProgress: map));
          }
        },
      );

      if (isClosed) return;

      if (state is TafsirBooksLoaded) {
        final st = state as TafsirBooksLoaded;
        final updatedBooks = st.books.map((b) {
          if (b.id == book.id) return b.copyWith(isDownloaded: true);
          return b;
        }).toList();

        final map = Map<String, double>.from(st.downloadProgress);
        map.remove(book.id);

        emit(st.copyWith(books: updatedBooks, downloadProgress: map));
      }
    } catch (e) {
      if (isClosed) return;
      if (state is TafsirBooksLoaded) {
        final st = state as TafsirBooksLoaded;
        final map = Map<String, double>.from(st.downloadProgress);
        map.remove(book.id);
        emit(st.copyWith(downloadProgress: map));
      }
      throw Exception('Failed to download: $e');
    }
  }

  Future<void> deleteBook(String bookId) async {
    if (state is! TafsirBooksLoaded) return;
    try {
      await repository.deleteBook(bookId);
      final st = state as TafsirBooksLoaded;
      final updatedBooks = st.books.map((b) {
        if (b.id == bookId) return b.copyWith(isDownloaded: false);
        return b;
      }).toList();
      emit(st.copyWith(books: updatedBooks));
    } catch (e) {
      throw Exception('Failed to delete book: $e');
    }
  }
}
