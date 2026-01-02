import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:furqan/core/dumb/azkar&duaas/data/data_sources/azkar_remote_data_source.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/models/zikr_item_model.dart';

/// Implementation of remote data source for fetching azkar from API
class AzkarRemoteDataSourceImpl implements AzkarRemoteDataSource {
  final http.Client client;

  AzkarRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ZikrItemModel>> getAzkarItems({
    required int categoryId,
    required String locale,
  }) async {
    // Build the API URL based on category ID and locale
    final String langCode = locale == 'ar' ? 'ar' : 'en';
    final String url =
        'http://www.hisnmuslim.com/api/$langCode/$categoryId.json';

    try {
      final response = await client.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        // The API returns data with a dynamic key based on category title
        // Get the first key that contains the azkar list
        final List<dynamic> azkarList = jsonData.values.first as List<dynamic>;

        return azkarList
            .map((json) => ZikrItemModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load azkar: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch azkar items: $e');
    }
  }
}
