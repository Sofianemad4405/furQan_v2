import 'dart:math' as math;

/// Kaaba coordinates (Masjid al-Haram, Makkah).
const double kKaabaLat = 21.422487;
const double kKaabaLon = 39.826206;

/// Pure math and circular smoothing utilities for Qibla compass readings.
class QiblaCompassMath {
  /// Normalizes any angle in degrees into `[0, 360)`.
  static double normalizeDegrees(double degrees) {
    final mod = degrees % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  /// Shortest signed angular difference `(target - current)` in `[-180, 180)`.
  ///
  /// Positive means turn clockwise (right); negative means counter-clockwise (left).
  static double shortestAngleDelta(double currentDeg, double targetDeg) {
    final diff = (targetDeg - currentDeg + 540.0) % 360.0 - 180.0;
    return diff;
  }

  /// Computes the exact initial great-circle bearing from `(latitude, longitude)`
  /// to the Kaaba in degrees clockwise from True North `[0, 360)`.
  static double calculateQiblaBearing(double latitude, double longitude) {
    final phi1 = _toRadians(latitude);
    final phi2 = _toRadians(kKaabaLat);
    final deltaLambda = _toRadians(kKaabaLon - longitude);

    final y = math.sin(deltaLambda) * math.cos(phi2);
    final x =
        math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);

    final theta = math.atan2(y, x);
    return normalizeDegrees(theta * 180.0 / math.pi);
  }

  static double _toRadians(double deg) => deg * math.pi / 180.0;
}

/// Circular exponential moving average filter for magnetometer headings.
///
/// Prevents 0/360 wrap-around jumps, dampens sensor noise/drift, and reports
/// whether the magnetometer needs figure-8 calibration.
class CompassHeadingSmoother {
  /// Smoothing factor in `(0, 1]`. Lower values are smoother; higher values are
  /// more responsive.
  final double alpha;

  /// Minimum angular change (degrees) required to update the output heading.
  final double deadbandDegrees;

  double? _smoothedHeading;

  CompassHeadingSmoother({
    this.alpha = 0.2,
    this.deadbandDegrees = 0.5,
  });

  double? get currentHeading => _smoothedHeading;

  /// Resets the smoother state (e.g. on screen re-entry or restart).
  void reset() {
    _smoothedHeading = null;
  }

  /// Returns true when the compass sensor reports low or unknown accuracy
  /// (common on Android before figure-8 calibration or near magnetic metal).
  static bool needsCalibration(double? accuracyDegrees) {
    if (accuracyDegrees == null) return false;
    // Android flutter_compass reports -1 or > 15 degrees for low accuracy.
    return accuracyDegrees < 0 || accuracyDegrees > 15.0;
  }

  /// Feeds a raw [rawHeading] reading (which may be in `-180..180` or `0..360`)
  /// and returns the smoothed normalized heading in `[0, 360)`.
  double update(double rawHeading) {
    final normalized = QiblaCompassMath.normalizeDegrees(rawHeading);
    if (_smoothedHeading == null) {
      _smoothedHeading = normalized;
      return normalized;
    }

    final delta = QiblaCompassMath.shortestAngleDelta(
      _smoothedHeading!,
      normalized,
    );
    if (delta.abs() < deadbandDegrees) {
      return _smoothedHeading!;
    }

    _smoothedHeading = QiblaCompassMath.normalizeDegrees(
      _smoothedHeading! + alpha * delta,
    );
    return _smoothedHeading!;
  }
}
