import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/core/dumb/search/data/models/search_response.dart';
import 'package:furqan/core/dumb/search/data/repositories/search_repository.dart';
import 'dart:developer' as logger;

// States
abstract class SearchState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoadingMore extends SearchState {
  final List<SearchAyah> currentResults;

  SearchLoadingMore(this.currentResults);

  @override
  List<Object?> get props => [currentResults];
}

class SearchSuccess extends SearchState {
  final List<SearchAyah> results;
  final int totalCount;
  final bool hasMore;
  final String keyword;

  SearchSuccess({
    required this.results,
    required this.totalCount,
    required this.hasMore,
    required this.keyword,
  });

  @override
  List<Object?> get props => [results, totalCount, hasMore, keyword];
}

class SearchEmpty extends SearchState {
  final String keyword;

  SearchEmpty(this.keyword);

  @override
  List<Object?> get props => [keyword];
}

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

  String? _lastKeyword;
  int _currentOffset = 0;
  static const int _limit = 10;
  List<SearchAyah> _allResults = [];

  SearchCubit(this.repository) : super(SearchInitial());

  Future<void> search(String keyword, {bool exactSearch = true}) async {
    if (keyword.trim().isEmpty) {
      emit(SearchInitial());
      return;
    }

    // Reset pagination for new search
    _lastKeyword = keyword;
    _currentOffset = 0;
    _allResults = [];

    emit(SearchLoading());

    try {
      final response = await repository.search(
        keyword: keyword,
        exactSearch: exactSearch,
        limit: _limit,
        offset: _currentOffset,
      );

      if (response.data.ayahs.isEmpty) {
        emit(SearchEmpty(keyword));
      } else {
        _allResults = response.data.ayahs;
        _currentOffset = _limit;

        emit(
          SearchSuccess(
            results: _allResults,
            totalCount: response.data.count,
            hasMore: _allResults.length < response.data.count,
            keyword: keyword,
          ),
        );
      }
    } catch (e) {
      logger.log('Search error: $e');
      final isNetworkError =
          e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup');
      emit(
        SearchError(
          isNetworkError ? 'errors_network' : 'errors_general',
          isNetworkError: isNetworkError,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state is! SearchSuccess || _lastKeyword == null) return;

    final currentState = state as SearchSuccess;
    if (!currentState.hasMore) return;

    emit(SearchLoadingMore(_allResults));

    try {
      final response = await repository.search(
        keyword: _lastKeyword!,
        exactSearch: true,
        limit: _limit,
        offset: _currentOffset,
      );

      _allResults.addAll(response.data.ayahs);
      _currentOffset += _limit;

      emit(
        SearchSuccess(
          results: _allResults,
          totalCount: response.data.count,
          hasMore: _allResults.length < response.data.count,
          keyword: _lastKeyword!,
        ),
      );
    } catch (e) {
      logger.log('Load more error: $e');
      // On error, return to previous success state
      emit(currentState);
    }
  }

  void clearSearch() {
    _lastKeyword = null;
    _currentOffset = 0;
    _allResults = [];
    emit(SearchInitial());
  }
}
