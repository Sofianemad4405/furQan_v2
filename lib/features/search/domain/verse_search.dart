import 'search_response.dart';

abstract interface class VerseSearch {
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  });
  Future<void> saveSearchQuery(String keyword);
  Future<List<String>> getSearchHistory();
  Future<void> clearSearchHistory();
}
