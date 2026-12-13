import 'dart:convert';
import 'dart:developer';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/features/qibla/data/models/qibla_response.dart';

/// Kaaba coordinates
const double kKaabaLatitude = 21.4225;
const double kKaabaLongitude = 39.8262;

class QiblaService {
  static const String _baseUrl = 'https://api.aladhan.com/v1/qibla';
  static const String _cacheKeyDirection = 'cached_qibla_direction';
  static const String _cacheKeyLat = 'cached_qibla_lat';
  static const String _cacheKeyLon = 'cached_qibla_lon';

  final SharedPreferences _prefs;
  final Dio _dio;

  QiblaService(this._prefs, {Dio? dio}) : _dio = dio ?? Dio();

  /// Get Qibla direction from API or cache
  Future<QiblaData?> getQiblaDirection({
    required double latitude,
    required double longitude,
    bool forceRefresh = false,
  }) async {
    // Check cache first
    if (!forceRefresh) {
      final cachedLat = _prefs.getDouble(_cacheKeyLat);
      final cachedLon = _prefs.getDouble(_cacheKeyLon);
      final cachedDirection = _prefs.getDouble(_cacheKeyDirection);

      // If cached location is close to current location (within ~1km), use cached data
      if (cachedLat != null &&
          cachedLon != null &&
          cachedDirection != null &&
          _isLocationClose(latitude, longitude, cachedLat, cachedLon)) {
        log('📦 Using cached Qibla direction: $cachedDirection°');
        return QiblaData(
          latitude: cachedLat,
          longitude: cachedLon,
          direction: cachedDirection,
        );
      }
    }

    // Fetch from API
    try {
      final url = '$_baseUrl/$latitude/$longitude';
      log('🔄 Fetching Qibla direction from: $url');

      final response = await _dio.get<dynamic>(
        url,
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        final raw = response.data;
        final json = raw is String
            ? jsonDecode(raw) as Map<String, dynamic>
            : raw as Map<String, dynamic>;
        final qiblaResponse = QiblaResponse.fromJson(json);

        // Cache the result
        await _prefs.setDouble(_cacheKeyLat, latitude);
        await _prefs.setDouble(_cacheKeyLon, longitude);
        await _prefs.setDouble(
          _cacheKeyDirection,
          qiblaResponse.data.direction,
        );

        log('✅ Qibla direction fetched: ${qiblaResponse.data.direction}°');
        return qiblaResponse.data;
      } else {
        log('❌ Qibla API error: ${response.statusCode}');
        return _getCachedData();
      }
    } catch (e) {
      log('❌ Qibla fetch error: $e');
      return _getCachedData();
    }
  }

  /// Get cached data as fallback
  QiblaData? _getCachedData() {
    final cachedLat = _prefs.getDouble(_cacheKeyLat);
    final cachedLon = _prefs.getDouble(_cacheKeyLon);
    final cachedDirection = _prefs.getDouble(_cacheKeyDirection);

    if (cachedLat != null && cachedLon != null && cachedDirection != null) {
      return QiblaData(
        latitude: cachedLat,
        longitude: cachedLon,
        direction: cachedDirection,
      );
    }
    return null;
  }

  /// Check if two locations are close (within ~1km)
  bool _isLocationClose(double lat1, double lon1, double lat2, double lon2) {
    const threshold = 0.01; // ~1km
    return (lat1 - lat2).abs() < threshold && (lon1 - lon2).abs() < threshold;
  }

  /// Calculate distance to Kaaba in kilometers
  double calculateDistanceToKaaba(double latitude, double longitude) {
    const double earthRadius = 6371; // km

    final dLat = _toRadians(kKaabaLatitude - latitude);
    final dLon = _toRadians(kKaabaLongitude - longitude);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(latitude)) *
            math.cos(_toRadians(kKaabaLatitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degree) => degree * math.pi / 180;
}
