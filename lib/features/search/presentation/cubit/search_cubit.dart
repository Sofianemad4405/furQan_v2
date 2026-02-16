import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'package:furqan/features/search/data/repositories/search_repository.dart';
import 'dart:developer' as logger;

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

  String? _lastKeyword;
  int _currentOffset = 0;
  List<SearchAyah> _allResults = [];
  bool _isLoadingMore = false;
  bool _currentExactSearch = false;
  static const int _limit = 20; // API maximum

  SearchCubit(this.repository) : super(SearchInitial());

  /// Show not supported state for English search
  void showNotSupported() {
    emit(SearchNotSupported());
  }

  /// Search Quran
  Future<void> search(String keyword, {bool exactSearch = false}) async {
    if (keyword.trim().isEmpty) {
      emit(SearchInitial());
      return;
    }

    // Reset pagination for new search
    _lastKeyword = keyword;
    _currentExactSearch = exactSearch;
    _currentOffset = 0;
    _allResults = [];
    _isLoadingMore = false;

    emit(SearchLoading());

    try {
      logger.log('🔍 QURAN SEARCH REQUEST:');
      logger.log('  Keyword: "$keyword"');
      logger.log('  ExactSearch: $exactSearch');
      logger.log('  Limit: $_limit');
      logger.log('  Offset: $_currentOffset');

      final response = await repository.search(
        keyword: keyword,
        exactSearch: exactSearch,
        limit: _limit,
        offset: _currentOffset,
      );

      logger.log(
        '✅ Search successful! Found ${response.data.ayahs.length} results out of ${response.data.count} total',
      );

      if (response.data.ayahs.isEmpty) {
        emit(SearchEmpty(keyword));
      } else {
        _allResults = response.data.ayahs;
        _currentOffset = _limit; // Move to next page

        emit(
          SearchSuccess(
            results: _allResults,
            totalCount: response.data.count,
            offset: _allResults.length,
            isLoadingMore: false,
            hasMore: _allResults.length < response.data.count,
            keyword: keyword,
          ),
        );
      }
    } catch (e) {
      logger.log('❌ SEARCH ERROR: $e');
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

  /// Load more results (for pagination)
  Future<void> loadMore() async {
    if (state is! SearchSuccess || _lastKeyword == null) return;
    if (_isLoadingMore) return;

    final currentState = state as SearchSuccess;
    if (!currentState.hasMore) return;

    _isLoadingMore = true;
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      logger.log('📄 LOAD MORE QURAN:');
      logger.log('  Keyword: "$_lastKeyword"');
      logger.log('  Limit: $_limit');
      logger.log('  Offset: $_currentOffset');

      final response = await repository.search(
        keyword: _lastKeyword!,
        exactSearch: _currentExactSearch,
        limit: _limit,
        offset: _currentOffset,
      );

      logger.log('✅ Loaded ${response.data.ayahs.length} more results');

      _allResults.addAll(response.data.ayahs);
      _currentOffset = _allResults.length;
      _isLoadingMore = false;

      emit(
        SearchSuccess(
          results: _allResults,
          totalCount: response.data.count,
          offset: _currentOffset,
          isLoadingMore: false,
          hasMore: _allResults.length < response.data.count,
          keyword: _lastKeyword!,
        ),
      );
    } catch (e) {
      logger.log('❌ Load more error: $e');
      _isLoadingMore = false;
      // On error, return to previous success state
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  void clearSearch() {
    _lastKeyword = null;
    _currentOffset = 0;
    _allResults = [];
    _isLoadingMore = false;
    _currentExactSearch = false;
    emit(SearchInitial());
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
