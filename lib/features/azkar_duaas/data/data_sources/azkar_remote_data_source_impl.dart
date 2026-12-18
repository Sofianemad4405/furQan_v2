import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_remote_data_source.dart';
import 'package:furqan/features/azkar_duaas/data/models/zikr_item_model.dart';

/// Implementation of remote data source for fetching azkar from API
class AzkarRemoteDataSourceImpl implements AzkarRemoteDataSource {
  final Dio dio;

  AzkarRemoteDataSourceImpl({required this.dio});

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
      final response = await dio.get<dynamic>(url);

      if (response.statusCode == 200) {
        final raw = response.data;
        final Map<String, dynamic> jsonData = raw is String
            ? json.decode(raw) as Map<String, dynamic>
            : raw as Map<String, dynamic>;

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
