import 'package:furqan/features/qibla/domain/qibla_direction.dart';
import 'dart:developer';
import 'dart:math' as math;

import 'package:furqan/features/qibla/domain/qibla_response.dart';
import 'package:furqan/features/qibla/domain/qibla_compass_math.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kaaba coordinates
const double kKaabaLatitude = kKaabaLat;
const double kKaabaLongitude = kKaabaLon;

class QiblaService implements QiblaDirection {
  static const String _cacheKeyDirection = 'cached_qibla_direction';
  static const String _cacheKeyLat = 'cached_qibla_lat';
  static const String _cacheKeyLon = 'cached_qibla_lon';

  final SharedPreferences _prefs;

  QiblaService(this._prefs);

  /// Computes the exact great-circle Qibla bearing locally from [latitude] and
  /// [longitude]. Deterministic, offline, and identical across screen re-entries.
  @override
  Future<QiblaData?> getQiblaDirection({
    required double latitude,
    required double longitude,
    bool forceRefresh = false,
  }) async {
    final direction = QiblaCompassMath.calculateQiblaBearing(
      latitude,
      longitude,
    );

    await _prefs.setDouble(_cacheKeyLat, latitude);
    await _prefs.setDouble(_cacheKeyLon, longitude);
    await _prefs.setDouble(_cacheKeyDirection, direction);

    log('🧭 Calculated Qibla bearing offline: ${direction.toStringAsFixed(2)}°');
    return QiblaData(
      latitude: latitude,
      longitude: longitude,
      direction: direction,
    );
  }

  /// Calculate distance to Kaaba in kilometers using the Haversine formula.
  @override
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
