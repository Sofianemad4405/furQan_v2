import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/qibla/domain/qibla_compass_math.dart';

void main() {
  group('QiblaCompassMath', () {
    test('calculates deterministic great-circle Qibla bearings for major cities', () {
      // Cairo (30.0444, 31.2357) -> ~136.1 deg
      expect(
        QiblaCompassMath.calculateQiblaBearing(30.0444, 31.2357),
        closeTo(136.1, 0.5),
      );
      // London (51.5074, -0.1278) -> ~119.0 deg
      expect(
        QiblaCompassMath.calculateQiblaBearing(51.5074, -0.1278),
        closeTo(119.0, 0.5),
      );
      // New York (40.7128, -74.0060) -> ~58.5 deg
      expect(
        QiblaCompassMath.calculateQiblaBearing(40.7128, -74.0060),
        closeTo(58.5, 0.5),
      );
      // Jakarta (-6.2088, 106.8456) -> ~295.1 deg
      expect(
        QiblaCompassMath.calculateQiblaBearing(-6.2088, 106.8456),
        closeTo(295.1, 0.5),
      );
    });

    test('normalizes negative and >360 headings cleanly', () {
      expect(QiblaCompassMath.normalizeDegrees(-90), 270);
      expect(QiblaCompassMath.normalizeDegrees(450), 90);
      expect(QiblaCompassMath.normalizeDegrees(0), 0);
    });

    test('computes shortest signed delta across 0/360 boundary', () {
      expect(QiblaCompassMath.shortestAngleDelta(355, 5), closeTo(10, 0.001));
      expect(QiblaCompassMath.shortestAngleDelta(5, 355), closeTo(-10, 0.001));
      expect(QiblaCompassMath.shortestAngleDelta(136, -170), closeTo(54, 0.001));
    });
  });

  group('CompassHeadingSmoother', () {
    test('smooths across 359 -> 1 boundary without spinning backwards', () {
      final smoother = CompassHeadingSmoother(alpha: 0.5, deadbandDegrees: 0.1);
      expect(smoother.update(359), closeTo(359, 0.001));
      // Shortest arc from 359 to 1 is +2 deg; 50% step -> 0 deg.
      final next = smoother.update(1);
      expect(next, closeTo(0, 0.001));
    });

    test('ignores micro jitter inside deadband', () {
      final smoother = CompassHeadingSmoother(alpha: 0.2, deadbandDegrees: 1.0);
      smoother.update(136.0);
      expect(smoother.update(136.4), 136.0);
      expect(smoother.update(135.5), 136.0);
    });

    test('flags low accuracy for calibration', () {
      expect(CompassHeadingSmoother.needsCalibration(-1), isTrue);
      expect(CompassHeadingSmoother.needsCalibration(25), isTrue);
      expect(CompassHeadingSmoother.needsCalibration(10), isFalse);
      expect(CompassHeadingSmoother.needsCalibration(null), isFalse);
    });
  });
}
