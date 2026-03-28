import 'package:furqan/features/search/data/data_source/normalized_search_data_source.dart';
import 'package:furqan/features/search/data/models/search_response.dart';

class SearchRepository {
  final NormalizedSearchDataSource normalizedSearchDataSource;

  SearchRepository(this.normalizedSearchDataSource);

  /// Search Quran ayahs using the normalized text data source
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  }) async {
    return await normalizedSearchDataSource.search(
      keyword: keyword,
      exactSearch: exactSearch,
      limit: limit,
      offset: offset,
    );
  }

  Future<void> saveSearchQuery(String keyword) async {
    await normalizedSearchDataSource.saveSearchQuery(keyword);
  }

  Future<List<String>> getSearchHistory() async {
    return await normalizedSearchDataSource.getSearchHistory();
  }

  Future<void> clearSearchHistory() async {
    await normalizedSearchDataSource.clearSearchHistory();
  }
}
