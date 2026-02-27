import 'package:equatable/equatable.dart';
import '../../domain/entities/tafsir_book.dart';

abstract class TafsirBooksState extends Equatable {
  const TafsirBooksState();

  @override
  List<Object?> get props => [];
}

class TafsirBooksLoading extends TafsirBooksState {}

class TafsirBooksLoaded extends TafsirBooksState {
  final List<TafsirBook> books;
  final Map<String, double> downloadProgress;
  // Map of bookId -> progress (0.0 to 1.0)

  const TafsirBooksLoaded({
    required this.books,
    this.downloadProgress = const {},
  });

  @override
  List<Object?> get props => [books, downloadProgress];

  TafsirBooksLoaded copyWith({
    List<TafsirBook>? books,
    Map<String, double>? downloadProgress,
  }) {
    return TafsirBooksLoaded(
      books: books ?? this.books,
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }
}

class TafsirBooksError extends TafsirBooksState {
  final String message;
  const TafsirBooksError(this.message);

  @override
  List<Object?> get props => [message];
}
