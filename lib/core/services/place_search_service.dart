import 'dart:convert';
import 'package:dio/dio.dart';

class PlaceResult {
  final String displayName;
  final double lat;
  final double lon;
  final String? countryCode;

  PlaceResult({
    required this.displayName,
    required this.lat,
    required this.lon,
    this.countryCode,
  });

  factory PlaceResult.fromJson(Map<String, dynamic> json) {
    final address = json['address'];
    final code = address is Map ? address['country_code'] : null;
    return PlaceResult(
      countryCode: code is String && RegExp(r'^[a-zA-Z]{2}$').hasMatch(code)
          ? code.toUpperCase()
          : null,
      displayName: json['display_name'] ?? '',
      lat: double.parse(json['lat']),
      lon: double.parse(json['lon']),
    );
  }
}

class PlaceSearchService {
  // Nominatim Search API
  // https://nominatim.org/release-docs/develop/api/Search/
  static const String _baseUrl = 'https://nominatim.openstreetmap.org/search';

  final Dio _dio;

  PlaceSearchService({Dio? dio}) : _dio = dio ?? Dio();

  Future<List<PlaceResult>> searchPlace(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final response = await _dio.get<dynamic>(
        _baseUrl,
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': 5,
          'addressdetails': 1,
        },
        options: Options(
          headers: {
            'User-Agent': 'FurqanApp/1.0', // Required by Nominatim policy
          },
        ),
      );

      if (response.statusCode == 200) {
        final raw = response.data;
        final List<dynamic> data = raw is String
            ? json.decode(raw) as List<dynamic>
            : raw as List<dynamic>;
        return data.map((e) => PlaceResult.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load places: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
