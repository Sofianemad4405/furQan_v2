import '../entities/timings_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'location_service.dart';
import 'offline_prayer_times_service.dart';
import 'prayer_notification_planner.dart';

typedef PrayerTimesForDay = ({
  String fajr,
  String dhuhr,
  String asr,
  String maghrib,
  String isha,
});

extension PrayerTimesInput on TimingsEntity {
  PrayerTimesForDay get schedule =>
      (fajr: fajr, dhuhr: dhuhr, asr: asr, maghrib: maghrib, isha: isha);
}

/// Resolves the same saved location and time overrides for alerts and banners.
class PrayerScheduleSource {
  final SharedPreferences _prefs;
  final OfflinePrayerTimesService _offline;

  PrayerScheduleSource(this._prefs)
    : _offline = OfflinePrayerTimesService(_prefs);

  (double, double)? get savedCoordinates {
    (double, double)? pair(String prefix) {
      final lat = _prefs.getDouble('${prefix}_latitude');
      final lon = _prefs.getDouble('${prefix}_longitude');
      return lat == null || lon == null ? null : (lat, lon);
    }

    final useDefault = _prefs.getBool('use_default_location');
    return (useDefault == true ? pair('default') : null) ??
        pair('cached') ??
        (useDefault == null ? pair('default') : null) ??
        pair('user');
  }

  (double, double) get coordinates =>
      savedCoordinates ?? (kDefaultLatitude, kDefaultLongitude);

  List<DailyPrayerScheduleInput> daysFrom(
    DateTime now, {
    required int count,
    PrayerTimesForDay? today,
  }) => [
    for (var i = 0; i < count; i++)
      day(
        DateTime(now.year, now.month, now.day + i),
        supplied: i == 0 ? today : null,
      ),
  ];

  DailyPrayerScheduleInput day(
    DateTime date, {
    PrayerTimesForDay? supplied,
    String? city,
    String? gregorianDate,
    String? hijriDate,
  }) {
    final times = supplied ?? _calculate(date);
    String custom(String key, String fallback) =>
        _prefs.getString('custom_time_prayer_$key') ?? fallback;

    return DailyPrayerScheduleInput(
      date: date,
      fajr: custom('fajr', times.fajr),
      dhuhr: custom(
        date.weekday == DateTime.friday ? 'jumuah' : 'dhuhr',
        times.dhuhr,
      ),
      asr: custom('asr', times.asr),
      maghrib: custom('maghrib', times.maghrib),
      isha: custom('isha', times.isha),
      city: city,
      gregorianDate: gregorianDate,
      hijriDate: hijriDate,
    );
  }

  PrayerTimesForDay _calculate(DateTime date) {
    final (latitude, longitude) = coordinates;
    final times = _offline.getPrayerTimes(
      latitude: latitude,
      longitude: longitude,
      date: date,
    );
    return (
      fajr: times.fajr,
      dhuhr: times.dhuhr,
      asr: times.asr,
      maghrib: times.maghrib,
      isha: times.isha,
    );
  }
}
