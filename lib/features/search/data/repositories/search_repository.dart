import 'package:furqan/features/search/data/data_source/local_search_data_source.dart';
import 'package:furqan/features/search/data/models/search_response.dart';

class SearchRepository {
  final LocalSearchDataSource localSearchDataSource;

  SearchRepository(this.localSearchDataSource);

  /// Search Quran ayahs
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  }) async {
    return await localSearchDataSource.search(
      keyword: keyword,
      exactSearch: exactSearch,
      limit: limit,
      offset: offset,
    );
  }

  Future<void> saveSearchQuery(String keyword) async {
    await localSearchDataSource.saveSearchQuery(keyword);
  }

  Future<List<String>> getSearchHistory() async {
    return await localSearchDataSource.getSearchHistory();
  }

  Future<void> clearSearchHistory() async {
    await localSearchDataSource.clearSearchHistory();
  }
}
