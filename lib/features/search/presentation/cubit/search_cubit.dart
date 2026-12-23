import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'package:furqan/features/search/data/repositories/search_repository.dart';

// States
abstract class SearchState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

/// State for successful Quran search
class SearchSuccess extends SearchState {
  final List<SearchAyah> results;
  final int totalCount;
  final int offset;
  final bool isLoadingMore;
  final bool hasMore;
  final String keyword;

  SearchSuccess({
    required this.results,
    required this.totalCount,
    required this.offset,
    required this.isLoadingMore,
    required this.hasMore,
    required this.keyword,
  });

  SearchSuccess copyWith({
    List<SearchAyah>? results,
    int? totalCount,
    int? offset,
    bool? isLoadingMore,
    bool? hasMore,
    String? keyword,
  }) {
    return SearchSuccess(
      results: results ?? this.results,
      totalCount: totalCount ?? this.totalCount,
      offset: offset ?? this.offset,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      keyword: keyword ?? this.keyword,
    );
  }

  @override
  List<Object?> get props => [
    results,
    totalCount,
    offset,
    isLoadingMore,
    hasMore,
    keyword,
  ];
}

class SearchEmpty extends SearchState {
  final String keyword;

  SearchEmpty(this.keyword);

  @override
  List<Object?> get props => [keyword];
}

class SearchNotSupported extends SearchState {}

class SearchError extends SearchState {
  final String message;
  final bool isNetworkError;

  SearchError(this.message, {this.isNetworkError = false});

  @override
  List<Object?> get props => [message, isNetworkError];
}

// Cubit
class SearchCubit extends Cubit<SearchState> {
  final SearchRepository repository;

  static const _limit = 20;
  int _revision = 0;
  bool _exactSearch = false;

  SearchCubit(this.repository) : super(SearchInitial());

  void showNotSupported() {
    if (isClosed) return;
    _revision++;
    emit(SearchNotSupported());
  }

  void clearSearch() {
    if (isClosed) return;
    _revision++;
    emit(SearchInitial());
  }

  Future<void> search(String keyword, {bool exactSearch = false}) async {
    if (isClosed) return;
    if (keyword.trim().isEmpty) {
      clearSearch();
      return;
    }

    _revision++;
    _exactSearch = exactSearch;
    emit(SearchLoading());
    await _fetch(keyword);
  }

  Future<void> loadMore() async {
    final current = state;
    if (isClosed ||
        current is! SearchSuccess ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    await _fetch(current.keyword, previous: current);
  }

  Future<void> _fetch(String keyword, {SearchSuccess? previous}) async {
    // A new query, mode change, or clear invalidates all earlier pages,
    // including failures. Two searches may have identical text.
    final revision = _revision;
    try {
      final response = await repository.search(
        keyword: keyword,
        exactSearch: _exactSearch,
        limit: _limit,
        offset: previous?.offset ?? 0,
      );
      if (isClosed || revision != _revision) return;

      final page = response.data.ayahs;
      if (previous == null && page.isEmpty) {
        emit(SearchEmpty(keyword));
        return;
      }
      final results = previous == null ? page : [...previous.results, ...page];
      emit(
        SearchSuccess(
          results: results,
          totalCount: response.data.count,
          offset: results.length,
          isLoadingMore: false,
          hasMore: page.isNotEmpty && results.length < response.data.count,
          keyword: keyword,
        ),
      );
    } catch (error) {
      if (isClosed || revision != _revision) return;
      if (previous != null) {
        emit(previous);
        return;
      }
      final network =
          error.toString().contains('SocketException') ||
          error.toString().contains('Failed host lookup');
      emit(
        SearchError(
          network ? 'errors_network' : 'errors_general',
          isNetworkError: network,
        ),
      );
    }
  }

  Future<void> saveSearchQuery(String keyword) async {
    await repository.saveSearchQuery(keyword);
  }

  Future<List<String>> getSearchHistory() async {
    return await repository.getSearchHistory();
  }

  Future<void> clearSearchHistory() async {
    await repository.clearSearchHistory();
  }
}
