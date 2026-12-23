import 'qibla_response.dart';

abstract interface class QiblaDirection {
  Future<QiblaData?> getQiblaDirection({
    required double latitude,
    required double longitude,
    bool forceRefresh = false,
  });
  double calculateDistanceToKaaba(double latitude, double longitude);
}
