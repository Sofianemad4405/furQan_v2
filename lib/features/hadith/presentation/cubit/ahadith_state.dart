import 'package:equatable/equatable.dart';
import 'package:furqan/features/hadith/domain/entities/book_model.dart';
import 'package:furqan/features/hadith/domain/entities/chapter_model.dart';
import 'package:furqan/features/hadith/domain/entities/hadith_model.dart';

/// Base state for Ahadith feature
abstract class AhadithState extends Equatable {
  const AhadithState();

  @override
  List<Object?> get props => [];
}

class AhadithDownloadRequired extends AhadithState {
  const AhadithDownloadRequired();
}

class AhadithDownloading extends AhadithState {
  final double progress;
  const AhadithDownloading({required this.progress});

  @override
  List<Object?> get props => [progress];
}

class AhadithDownloadError extends AhadithState {
  final String message;
  const AhadithDownloadError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Initial state
class AhadithInitial extends AhadithState {
  const AhadithInitial();
}

/// Loading books
class AhadithBooksLoading extends AhadithState {
  const AhadithBooksLoading();
}

/// Books loaded
class AhadithBooksLoaded extends AhadithState {
  final List<BookModel> books;

  const AhadithBooksLoaded({required this.books});

  @override
  List<Object?> get props => [books];
}

/// Loading chapters
class AhadithChaptersLoading extends AhadithState {
  final BookModel book;

  const AhadithChaptersLoading({required this.book});

  @override
  List<Object?> get props => [book];
}

/// Chapters loaded
class AhadithChaptersLoaded extends AhadithState {
  final BookModel book;
  final List<ChapterModel> chapters;

  const AhadithChaptersLoaded({required this.book, required this.chapters});

  @override
  List<Object?> get props => [book, chapters];
}

/// Loading hadiths
class AhadithHadithsLoading extends AhadithState {
  final BookModel book;
  final ChapterModel chapter;

  const AhadithHadithsLoading({required this.book, required this.chapter});

  @override
  List<Object?> get props => [book, chapter];
}

/// Hadiths loaded
class AhadithHadithsLoaded extends AhadithState {
  final BookModel book;
  final ChapterModel chapter;
  final List<HadithModel> hadiths;

  const AhadithHadithsLoaded({
    required this.book,
    required this.chapter,
    required this.hadiths,
  });

  @override
  List<Object?> get props => [book, chapter, hadiths];
}

/// Searching
class AhadithSearching extends AhadithState {
  final String query;

  const AhadithSearching({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Search results
class AhadithSearchResults extends AhadithState {
  final String query;
  final List<HadithModel> results;
  final int totalCount;

  const AhadithSearchResults({
    required this.query,
    required this.results,
    required this.totalCount,
  });

  @override
  List<Object?> get props => [query, results, totalCount];
}

/// Error state
class AhadithError extends AhadithState {
  final String message;
  final AhadithState? previousState;

  const AhadithError({required this.message, this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}
