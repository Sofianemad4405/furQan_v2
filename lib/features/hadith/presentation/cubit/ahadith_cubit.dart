import 'dart:async';
import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/services/hadith_download_service.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/domain/entities/chapter_model.dart';
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';
import 'package:furqan/features/hadith/data/repositories/hadith_repository.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_state.dart';

/// Cubit for managing Ahadith state
class AhadithCubit extends Cubit<AhadithState> {
  final HadithRepository repository;
  final HadithDownloadService downloadService;
  StreamSubscription? _progressSub;
  StreamSubscription? _statusSub;

  AhadithCubit({
    HadithRepository? repository,
    HadithDownloadService? downloadService,
  }) : repository = repository ?? HadithRepository(),
       downloadService = downloadService ?? HadithDownloadService.instance,
       super(const AhadithInitial());

  /// Initialize and load books
  Future<void> init() async {
    // If currently downloading, restore the downloading state
    if (downloadService.isDownloading) {
      emit(AhadithDownloading(progress: downloadService.currentProgress));
      _subscribeToDownload();
      return;
    }

    final isDownloaded = await downloadService.isDatabaseDownloaded();
    if (isDownloaded) {
      await loadBooks();
    } else {
      emit(const AhadithDownloadRequired());
    }
  }

  void _subscribeToDownload() {
    _progressSub?.cancel();
    _statusSub?.cancel();

    _progressSub = downloadService.progressStream.listen((progress) {
      emit(AhadithDownloading(progress: progress));
    });

    _statusSub = downloadService.statusStream.listen((status) {
      if (status == DownloadStatus.success) {
        loadBooks();
      } else if (status == DownloadStatus.error) {
        emit(
          AhadithDownloadError(
            message: downloadService.lastError ?? 'Unknown error',
          ),
        );
      }
    });
  }

  Future<void> downloadDatabase() async {
    emit(const AhadithDownloading(progress: 0.0));
    _subscribeToDownload();
    await downloadService.startDownload();
  }

  @override
  Future<void> close() {
    _progressSub?.cancel();
    _statusSub?.cancel();
    return super.close();
  }

  /// Load all hadith books
  Future<void> loadBooks() async {
    //emit(const AhadithBooksLoading());

    try {
      final books = await repository.getAllBooks();
      emit(AhadithBooksLoaded(books: books));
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
        chapterId: chapter.chapterId,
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
