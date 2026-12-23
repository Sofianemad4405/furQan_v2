import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/entities/timings_entity.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'prayer_list_item.dart';

enum PrayerStatus { next, passed, upcoming }

List<PrayerListItem> prayerRows(
  TimingsEntity timings,
  SharedPreferences prefs,
  DateTime now,
) {
  final day = PrayerScheduleSource(prefs).day(now, supplied: timings.schedule);
  final sunriseTime =
      prefs.getString('custom_time_prayer_sunrise') ?? timings.sunrise;
  bool isCust(String key) => prefs.containsKey('custom_time_$key');
  final dhuhrKey = now.weekday == DateTime.friday
      ? 'prayer_jumuah'
      : 'prayer_dhuhr';
  final lastThirdTime = _calculateLastThird(day.isha, day.fajr, now);
  return [
    PrayerListItem(
      'prayer_fajr',
      'prayer_fajr'.tr(),
      day.fajr,
      'prayer_dawn_prayer'.tr(),
      FlutterIslamicIcons.crescentMoon,
      isCustomized: isCust('prayer_fajr'),
    ),
    PrayerListItem(
      'prayer_sunrise',
      'prayer_sunrise'.tr(),
      sunriseTime,
      'prayer_sunrise_no_prayer'.tr(),
      FlutterIslamicIcons.ramadan,
      isCustomized: isCust('prayer_sunrise'),
    ),
    // Show Jumu'ah on Fridays, Dhuhr on other days
    PrayerListItem(
      dhuhrKey,
      dhuhrKey.tr(),
      day.dhuhr,
      now.weekday == DateTime.friday
          ? 'prayer_friday_prayer'.tr()
          : 'prayer_midday_prayer'.tr(),
      FlutterIslamicIcons.mosque,
      isCustomized: isCust(dhuhrKey),
    ),
    PrayerListItem(
      'prayer_asr',
      'prayer_asr'.tr(),
      day.asr,
      'prayer_afternoon_prayer'.tr(),
      FlutterIslamicIcons.prayer,
      isCustomized: isCust('prayer_asr'),
    ),
    PrayerListItem(
      'prayer_maghrib',
      'prayer_maghrib'.tr(),
      day.maghrib,
      'prayer_sunset_prayer'.tr(),
      FlutterIslamicIcons.crescentMoon,
      isCustomized: isCust('prayer_maghrib'),
    ),
    PrayerListItem(
      'prayer_isha',
      'prayer_isha'.tr(),
      day.isha,
      'prayer_night_prayer'.tr(),
      FlutterIslamicIcons.crescentMoon,
      isCustomized: isCust('prayer_isha'),
    ),
    PrayerListItem(
      'prayer_last_third',
      'prayer_last_third'.tr(),
      lastThirdTime,
      'prayer_last_third_benefit'.tr(),
      FlutterIslamicIcons.lantern,
      isCustomized: false, // last third is calculated
    ),
  ];
}

PrayerStatus prayerStatus(
  PrayerListItem prayer,
  List<PrayerListItem> prayers,
  String? nextKey,
  DateTime now,
) {
  if (prayer.key == 'prayer_last_third') {
    return _getLastThirdStatus(prayers, now);
  }
  if (prayer.key == nextKey) return PrayerStatus.next;
  final timeParts = prayer.time.split(':');
  final prayerMinutes = int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);
  return prayerMinutes < now.hour * 60 + now.minute
      ? PrayerStatus.passed
      : PrayerStatus.upcoming;
}

/// Determine the status of the last third of the night.
/// Night = Isha → Fajr(next day). Last third = Isha + 2/3 * nightDuration.
/// We must NOT rely on midnight as a day boundary.
PrayerStatus _getLastThirdStatus(List<PrayerListItem> prayers, DateTime now) {
  try {
    // Get Isha and Fajr times
    final ishaPrayer = prayers.firstWhere((p) => p.key == 'prayer_isha');
    final fajrPrayer = prayers.firstWhere((p) => p.key == 'prayer_fajr');
    final lastThirdPrayer = prayers.firstWhere(
      (p) => p.key == 'prayer_last_third',
    );

    final ishaParts = ishaPrayer.time.split(':');
    final fajrParts = fajrPrayer.time.split(':');
    final lastThirdParts = lastThirdPrayer.time.split(':');

    final ishaMinutes = int.parse(ishaParts[0]) * 60 + int.parse(ishaParts[1]);
    final fajrMinutes = int.parse(fajrParts[0]) * 60 + int.parse(fajrParts[1]);
    final lastThirdMinutes =
        int.parse(lastThirdParts[0]) * 60 + int.parse(lastThirdParts[1]);
    final currentMinutes = now.hour * 60 + now.minute;

    // Normalize everything relative to Isha as "start of night".
    // Fajr is always < Isha in clock terms (e.g., Isha 20:00, Fajr 05:00).
    // Add 24h (1440 min) to values that wrapped past midnight.
    int normalizeFajr = fajrMinutes < ishaMinutes
        ? fajrMinutes + 1440
        : fajrMinutes;
    int normalizeLastThird = lastThirdMinutes < ishaMinutes
        ? lastThirdMinutes + 1440
        : lastThirdMinutes;
    int normalizeCurrent = currentMinutes < ishaMinutes
        ? currentMinutes + 1440
        : currentMinutes;

    // Before Isha in real clock AND also before Fajr?
    // This means daytime - after Fajr but before Isha.
    if (currentMinutes >= fajrMinutes && currentMinutes < ishaMinutes) {
      // Daytime: last third has passed (it ended at Fajr)
      return PrayerStatus.passed;
    }

    // Now we are in the night period (after Isha or before Fajr).
    if (normalizeCurrent >= ishaMinutes &&
        normalizeCurrent < normalizeLastThird) {
      // Between Isha and last third start → upcoming
      return PrayerStatus.upcoming;
    }

    if (normalizeCurrent >= normalizeLastThird &&
        normalizeCurrent < normalizeFajr) {
      // Inside last third → next/active
      return PrayerStatus.next;
    }

    // After Fajr (normalized) → passed
    return PrayerStatus.passed;
  } catch (e) {
    // Fallback to default behavior
    return PrayerStatus.upcoming;
  }
}

String _calculateLastThird(String ishaTime, String fajrTime, DateTime now) {
  try {
    final ishaParts = ishaTime.split(':');
    final isha = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(ishaParts[0]),
      int.parse(ishaParts[1]),
    );

    final fajrParts = fajrTime.split(':');
    var fajr = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(fajrParts[0]),
      int.parse(fajrParts[1]),
    );

    // Fajr is always the next day relative to Isha
    // e.g. Isha 20:00, Fajr 05:00 - Fajr must be tomorrow
    if (fajr.isBefore(isha) || fajr.isAtSameMomentAs(isha)) {
      fajr = fajr.add(const Duration(days: 1));
    }

    final nightDuration = fajr.difference(isha);
    final twoThirds = Duration(seconds: (nightDuration.inSeconds * 2) ~/ 3);

    final lastThirdStart = isha.add(twoThirds);

    final hour = lastThirdStart.hour.toString().padLeft(2, '0');
    final minute = lastThirdStart.minute.toString().padLeft(2, '0');

    return "$hour:$minute";
  } catch (e) {
    return "00:00";
  }
}
