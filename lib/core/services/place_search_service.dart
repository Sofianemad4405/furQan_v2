import 'dart:convert';
import 'package:http/http.dart' as http;

class PlaceResult {
  final String displayName;
  final double lat;
  final double lon;

  PlaceResult({
    required this.displayName,
    required this.lat,
    required this.lon,
  });

  factory PlaceResult.fromJson(Map<String, dynamic> json) {
    return PlaceResult(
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

  Future<List<PlaceResult>> searchPlace(String query) async {
    if (query.trim().isEmpty) return [];

    final q = Uri.encodeComponent(query);
    final url = Uri.parse(
      '$_baseUrl?q=$q&format=json&limit=5&addressdetails=1',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'FurqanApp/1.0', // Required by Nominatim policy
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => PlaceResult.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load places: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
