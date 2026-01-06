import 'package:dio/dio.dart';
import 'package:furqan/core/utils/constants.dart';
import 'package:furqan/core/utils/parse_error_logger.dart';
import 'package:retrofit/http.dart';
import 'package:furqan/core/dumb/search/data/models/search_response.dart';

part 'search_data_source.g.dart';

@RestApi(baseUrl: searchBaseUrl)
abstract class SearchClient {
  factory SearchClient(
    Dio dio, {
    String? baseUrl,
    ParseErrorLogger? errorLogger,
  }) = _SearchClient;

  @GET("/search/{keyword}")
  Future<SearchResponse> search(
    @Path("keyword") String keyword,
    @Query("exactSearch") bool exactSearch,
    @Query("limit") int limit,
    @Query("offset") int offset,
  );
}
