import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Geocoder extends GeocodingPlatform {
  final started = Completer<void>();
  final first = Completer<List<Placemark>>();

  @override
  Future<List<Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    if (!started.isCompleted) {
      started.complete();
      return first.future;
    }
    return [const Placemark(isoCountryCode: 'EG')];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Geocoder geocoder;
  late SharedPreferences prefs;
  late PrayerTimesCubit cubit;
  setUp(() async {
    SharedPreferences.setMockInitialValues({'user_country': 'US'});
    prefs = await SharedPreferences.getInstance();
    final previous = GeocodingPlatform.instance;
    GeocodingPlatform.instance = geocoder = _Geocoder();
    cubit = PrayerTimesCubit();
    addTearDown(() async {
      if (previous != null) GeocodingPlatform.instance = previous;
      await cubit.close();
    });
  });

  test(
    'search country skips reverse lookup and leaves saved alerts alone',
    () async {
      final result = await cubit.getPrayerResponseEntity(
        null,
        countryCode: 'EG',
      );
      expect(result?.countryCode, 'EG');
      expect(geocoder.started.isCompleted, isFalse);
      expect(prefs.getString('user_country'), 'US');
    },
  );

  test(
    'after Isha and across midnight use the next calendar day’s Fajr',
    () async {
      final repo = UnifiedPrayerTimesRepository(prefs);
      Future<PrayerResponseEntity> cairo(int day) => repo.getPrayerTimes(
        latitude: 30.04,
        longitude: 31.24,
        countryCode: 'EG',
        date: DateTime(2027, 3, day),
      );
      final today = await cairo(15);
      final tomorrow = await cairo(16);
      expect(today.timings.fajr, isNot(tomorrow.timings.fajr));
      final parts = tomorrow.timings.fajr.split(':').map(int.parse).toList();
      final expected = DateTime(2027, 3, 16, parts.first, parts.last);
      for (final hour in [23, 24]) {
        final now = DateTime(2027, 3, 15, hour);
        expect(
          repo.determinePrayerStatus(today.timings, now).targetTime,
          expected,
        );
      }
      await prefs.setString('custom_time_prayer_fajr', '05:20');
      expect(
        repo
            .determinePrayerStatus(today.timings, DateTime(2027, 3, 15, 23))
            .targetTime,
        DateTime(2027, 3, 16, 5, 20),
      );
    },
  );

  test('stale location cannot replace newer times or saved country', () async {
    final old = cubit.getPrayerTimings('1-1-2027', 24, 46, 2);
    await geocoder.started.future;
    await cubit.getPrayerTimings('1-1-2027', 30, 31, 2);
    final current = cubit.state;
    expect(current, isA<PrayerTimesLoaded>());
    geocoder.first.complete([const Placemark(isoCountryCode: 'SA')]);
    await old;
    expect(cubit.state, same(current));
    expect(prefs.getString('user_country'), 'EG');
  });

  test(
    'closing during geocoding cancels publication and country changes',
    () async {
      final pending = cubit.getPrayerTimings('1-1-2027', 24, 46, 2);
      await geocoder.started.future;
      await cubit.close();
      geocoder.first.complete([const Placemark(isoCountryCode: 'SA')]);
      await pending;
      expect(prefs.getString('user_country'), 'US');
    },
  );

  test('city lookup leaves alarm country unchanged until confirmed', () async {
    final pending = cubit.getPrayerResponseEntity(null);
    await geocoder.started.future;
    geocoder.first.complete([const Placemark(isoCountryCode: 'EG')]);
    await pending;
    expect(prefs.getString('user_country'), 'US');
  });
}
