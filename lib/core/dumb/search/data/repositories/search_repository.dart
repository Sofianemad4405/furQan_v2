import 'package:furqan/core/dumb/search/data/data_source/local_search_data_source.dart';
import 'package:furqan/core/dumb/search/data/models/search_response.dart';

class SearchRepository {
  final LocalSearchDataSource localSearchDataSource;

  SearchRepository(this.localSearchDataSource);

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
}
