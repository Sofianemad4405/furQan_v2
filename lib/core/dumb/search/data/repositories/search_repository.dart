import 'package:furqan/core/dumb/search/data/data_source/search_data_source.dart';
import 'package:furqan/core/dumb/search/data/models/search_response.dart';

class SearchRepository {
  final SearchClient searchClient;

  SearchRepository(this.searchClient);

  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20, // API maximum
    int offset = 0,
  }) async {
    return await searchClient.search(keyword, exactSearch, limit, offset);
  }
}
