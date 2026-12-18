import 'dart:convert';
import 'package:dio/dio.dart';

class MosqueRemoteDataSource {
  final Dio dio;

  MosqueRemoteDataSource({Dio? dio}) : dio = dio ?? Dio();

  Future<List<Map<String, dynamic>>> fetchNearbyMosques(
    double lat,
    double lon,
  ) async {
    // Overpass API URL
    const String baseUrl = 'https://overpass-api.de/api/interpreter';

    // Query: Specifically look for Muslim places of worship (5km radius)
    final String query =
        '[out:json];('
        'node(around:5000,$lat,$lon)["amenity"="place_of_worship"]["religion"="muslim"];'
        'way(around:5000,$lat,$lon)["amenity"="place_of_worship"]["religion"="muslim"];'
        'rel(around:5000,$lat,$lon)["amenity"="place_of_worship"]["religion"="muslim"];'
        'node(around:5000,$lat,$lon)["building"="mosque"];'
        'way(around:5000,$lat,$lon)["building"="mosque"];'
        'rel(around:5000,$lat,$lon)["building"="mosque"];'
        'node(around:5000,$lat,$lon)["amenity"="mosque"];'
        'way(around:5000,$lat,$lon)["amenity"="mosque"];'
        'rel(around:5000,$lat,$lon)["amenity"="mosque"];'
        ');out center;';

    try {
      final response = await dio.post<dynamic>(
        baseUrl,
        data: query,
        options: Options(contentType: Headers.textPlainContentType),
      );

      if (response.statusCode == 200) {
        final raw = response.data;
        final data = raw is String ? json.decode(raw) : raw;
        final elements = data['elements'] as List;
        return List<Map<String, dynamic>>.from(elements);
      } else {
        throw Exception('Failed to load mosques: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching mosques: $e');
    }
  }
}
