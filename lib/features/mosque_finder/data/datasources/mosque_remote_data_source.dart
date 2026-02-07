import 'dart:convert';
import 'package:http/http.dart' as http;

class MosqueRemoteDataSource {
  final http.Client client;

  MosqueRemoteDataSource({http.Client? client})
    : client = client ?? http.Client();

  Future<List<Map<String, dynamic>>> fetchNearbyMosques(
    double lat,
    double lon,
  ) async {
    // Overpass API URL
    const String baseUrl = 'https://overpass-api.de/api/interpreter';

    // Query: Start looking for nodes, ways, and relations within 5000m radius
    // We fetch ALL places of worship AND items tagged as building=mosque
    final String query =
        '[out:json];(node(around:5000,$lat,$lon)["amenity"="place_of_worship"];way(around:5000,$lat,$lon)["amenity"="place_of_worship"];rel(around:5000,$lat,$lon)["amenity"="place_of_worship"];node(around:5000,$lat,$lon)["building"="mosque"];way(around:5000,$lat,$lon)["building"="mosque"];rel(around:5000,$lat,$lon)["building"="mosque"];);out center;';

    try {
      final response = await client.post(Uri.parse(baseUrl), body: query);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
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
