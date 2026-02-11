import 'package:geolocator/geolocator.dart';
import 'package:furqan/features/mosque_finder/data/datasources/mosque_remote_data_source.dart';
import 'package:furqan/features/mosque_finder/domain/entities/mosque.dart';

class MosqueRepository {
  final MosqueRemoteDataSource dataSource;

  MosqueRepository(this.dataSource);

  Future<List<Mosque>> getNearestMosques(double lat, double lon) async {
    final rawData = await dataSource.fetchNearbyMosques(lat, lon);

    final List<Mosque> mosques = [];

    for (var element in rawData) {
      double? mLat;
      double? mLon;

      if (element['lat'] != null && element['lon'] != null) {
        mLat = element['lat'];
        mLon = element['lon'];
      } else if (element['center'] != null) {
        mLat = element['center']['lat'];
        mLon = element['center']['lon'];
      }

      if (mLat != null && mLon != null) {
        final tags = element['tags'] ?? {};

        // Try to get name, or fallback to generic
        String name =
            tags['name'] ?? tags['name:en'] ?? tags['name:ar'] ?? 'Mosque';

        // Filter: Check if it's likely a mosque
        final String religion =
            tags['religion']?.toString().toLowerCase() ?? '';
        final String building =
            tags['building']?.toString().toLowerCase() ?? '';
        final String lowerName = name.toLowerCase();

        bool isLikelyMosque = religion == 'muslim' || building == 'mosque';
        if (!isLikelyMosque) {
          if (lowerName.contains('mosque') ||
              lowerName.contains('masjid') ||
              lowerName.contains('jamia') ||
              lowerName.contains('islamic') ||
              lowerName.contains('musalla') ||
              lowerName.contains('مسجد') ||
              lowerName.contains('جامع')) {
            isLikelyMosque = true;
          }
        }

        if (!isLikelyMosque) continue;

        // Calculate distance
        final double distance = Geolocator.distanceBetween(
          lat,
          lon,
          mLat,
          mLon,
        );

        mosques.add(
          Mosque(name: name, lat: mLat, lon: mLon, distance: distance),
        );
      }
    }

    // Sort by distance (nearest first)
    mosques.sort((a, b) => a.distance.compareTo(b.distance));

    // Return only the 20 nearest mosques
    if (mosques.length > 20) {
      return mosques.sublist(0, 20);
    }

    return mosques;
  }
}
