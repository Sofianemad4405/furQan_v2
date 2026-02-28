import 'dart:developer';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/entities/prayer_status_entity.dart';
import 'package:furqan/core/entities/timings_entity.dart';
import 'package:furqan/core/entities/date_entity.dart';
import 'package:furqan/core/services/offline_prayer_times_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Unified Prayer Times Repository
///
/// This repository provides prayer times using offline calculation as the primary source.
/// Features:
/// - Completely offline calculation using Adhan algorithm
/// - Automatic country detection for method selection
/// - Caching for performance
/// - User preference persistence
class UnifiedPrayerTimesRepository {
  final SharedPreferences _prefs;
  late final OfflinePrayerTimesService _offlineService;

  UnifiedPrayerTimesRepository(this._prefs) {
    _offlineService = OfflinePrayerTimesService(_prefs);
  }

  /// Get prayer times for a location
  ///
  /// [latitude] and [longitude] are required for calculation
  /// [date] defaults to today if not provided
  /// [countryCode] can be provided for method selection, otherwise auto-detected
  Future<PrayerResponseEntity> getPrayerTimes({
    required double latitude,
    required double longitude,
    DateTime? date,
    String? countryCode,
  }) async {
    final targetDate = date ?? DateTime.now();

    // Try to get country code from coordinates if not provided
    String? detectedCountry = countryCode;
    if (detectedCountry == null) {
      detectedCountry = await _detectCountryFromCoordinates(
        latitude,
        longitude,
      );
      if (detectedCountry != null) {
        await _offlineService.setUserCountry(detectedCountry);
      }
    }

    // Calculate prayer times offline
    final offlineTimes = _offlineService.getPrayerTimes(
      latitude: latitude,
      longitude: longitude,
      date: targetDate,
      countryCode: detectedCountry,
    );

    log(
      '✅ Offline prayer times: Fajr=${offlineTimes.fajr}, Dhuhr=${offlineTimes.dhuhr}, Asr=${offlineTimes.asr}, Maghrib=${offlineTimes.maghrib}, Isha=${offlineTimes.isha}',
    );

    // Convert to PrayerResponseEntity for compatibility with existing code
    return _convertToEntity(offlineTimes);
  }

  /// Detect country from coordinates using reverse geocoding
  Future<String?> _detectCountryFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      ).timeout(const Duration(seconds: 5));

      if (placemarks.isNotEmpty) {
        final countryCode = placemarks.first.isoCountryCode;
        log('🌍 Detected country: $countryCode');
        return countryCode;
      }
    } catch (e) {
      log('⚠️ Could not detect country: $e');
      // Fall back to cached country
      final prefs = sl<Prefs>();
      final cachedAddress = prefs.userAddress;
      // Country is usually the last item in cached address
      if (cachedAddress != null && cachedAddress.length >= 3) {
        // We can't get ISO code from country name easily, so return null
        // The service will use the cached country code from prefs
      }
    }
    return null;
  }

  /// Convert OfflinePrayerTimes to PrayerResponseEntity
  PrayerResponseEntity _convertToEntity(OfflinePrayerTimes times) {
    final hijri = gregorianToHijri(times.date);
    return PrayerResponseEntity(
      timings: TimingsEntity(
        fajr: times.fajr,
        sunrise: times.sunrise,
        dhuhr: times.dhuhr,
        asr: times.asr,
        sunset: times.maghrib, // Sunset is same as Maghrib
        maghrib: times.maghrib,
        isha: times.isha,
        imsak: _calculateImsak(times.fajr),
        midnight: _calculateMidnight(times.maghrib, times.fajr),
        firstthird: '', // Not commonly used
        lastthird: '', // Not commonly used
      ),
      date: DateEntity(
        readable: _formatReadableDate(times.date),
        timestamp: times.date.millisecondsSinceEpoch.toString(),
        arWeekDay: _getArabicWeekDay(times.date.weekday),
        enWeekDay: _getEnglishWeekDay(times.date.weekday),
        hijriDate: '${hijri['day']}-${hijri['month']}-${hijri['year']}',
        hijriDay: hijri['day'].toString(),
        hijriMonthAr: getHijriMonthArabic(hijri['month'] as int),
        hijriMonthEn: getHijriMonthEnglish(hijri['month'] as int),
        hijriYear: hijri['year'].toString(),
      ),
      timezone: times.timezone,
    );
  }

  /// Convert Gregorian date to Hijri date using Umm al-Qura algorithm approximation
  static Map<String, int> gregorianToHijri(DateTime date) {
    // Julian Day Number calculation
    final y = date.year;
    final m = date.month;
    final d = date.day - 1;

    int jd;
    if (m <= 2) {
      jd = ((365.25 * (y - 1)) + (30.6001 * (m + 13)) + d + 1720995).floor();
    } else {
      jd = ((365.25 * y) + (30.6001 * (m + 1)) + d + 1720995).floor();
    }

    // Gregorian correction
    final a = (y / 100).floor();
    jd = jd + 2 - a + (a / 4).floor();

    // Hijri calculation
    final l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).floor();
    final l2 = l - 10631 * n + 354;
    final j =
        (((10985 - l2) / 5316).floor() * ((50 * l2 / 17719).floor())) +
        ((l2 / 5670).floor() * ((43 * l2 / 15238).floor()));
    final l3 =
        l2 -
        (((30 - j) / 15).floor() * ((17719 * j / 50).floor())) -
        ((j / 16).floor() * ((15238 * j / 43).floor())) +
        29;
    final hijriMonth = ((24 * l3 / 709).floor());
    final hijriDay = l3 - ((709 * hijriMonth / 24).floor());
    final hijriYear = 30 * n + j - 30;

    return {'year': hijriYear, 'month': hijriMonth, 'day': hijriDay};
  }

  static String getHijriMonthArabic(int month) {
    const months = [
      'مُحَرَّم',
      'صَفَر',
      'رَبيع الأوّل',
      'رَبيع الثاني',
      'جُمادى الأولى',
      'جُمادى الآخرة',
      'رَجَب',
      'شَعْبان',
      'رَمَضان',
      'شَوّال',
      'ذو القعدة',
      'ذو الحجة',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  static String getHijriMonthEnglish(int month) {
    const months = [
      'Muharram',
      'Safar',
      'Rabi\' al-Awwal',
      'Rabi\' al-Thani',
      'Jumada al-Awwal',
      'Jumada al-Thani',
      'Rajab',
      'Sha\'ban',
      'Ramadan',
      'Shawwal',
      'Dhu al-Qi\'dah',
      'Dhu al-Hijjah',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  String _getArabicWeekDay(int weekday) {
    const days = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    return days[(weekday - 1) % 7];
  }

  String _getEnglishWeekDay(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[(weekday - 1) % 7];
  }

  /// Calculate Imsak (10-15 minutes before Fajr)
  String _calculateImsak(String fajr) {
    try {
      final parts = fajr.split(':');
      if (parts.length == 2) {
        var hour = int.parse(parts[0]);
        var minute = int.parse(parts[1]) - 10; // 10 minutes before Fajr

        if (minute < 0) {
          minute += 60;
          hour -= 1;
          if (hour < 0) hour = 23;
        }

        return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
      }
    } catch (_) {}
    return '';
  }

  /// Calculate midnight (midpoint between Maghrib and Fajr)
  String _calculateMidnight(String maghrib, String fajr) {
    try {
      final maghribParts = maghrib.split(':');
      final fajrParts = fajr.split(':');

      if (maghribParts.length == 2 && fajrParts.length == 2) {
        final maghribMinutes =
            int.parse(maghribParts[0]) * 60 + int.parse(maghribParts[1]);
        var fajrMinutes =
            int.parse(fajrParts[0]) * 60 + int.parse(fajrParts[1]);

        // Fajr is next day
        if (fajrMinutes < maghribMinutes) {
          fajrMinutes += 24 * 60;
        }

        final midnightMinutes = (maghribMinutes + fajrMinutes) ~/ 2;
        final hour = (midnightMinutes ~/ 60) % 24;
        final minute = midnightMinutes % 60;

        return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
      }
    } catch (_) {}
    return '';
  }

  String _formatReadableDate(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// Get the current calculation method being used
  PrayerCalculationMethod getCurrentMethod(String? countryCode) {
    return _offlineService.getCurrentMethod(countryCode);
  }

  /// Set user's preferred calculation method (overrides auto-detection)
  Future<void> setCalculationMethod(PrayerCalculationMethod method) async {
    await _offlineService.setCalculationMethod(method);
  }

  /// Clear method override and use auto-detection
  Future<void> clearMethodOverride() async {
    await _offlineService.clearMethodOverride();
  }

  /// Set madhab for Asr calculation
  Future<void> setMadhab(String madhab) async {
    await _offlineService.setMadhab(madhab);
  }

  /// Get available calculation methods
  List<PrayerCalculationMethod> getAvailableMethods() {
    return _offlineService.getAvailableMethods();
  }

  /// Get display name for a method
  String getMethodDisplayName(PrayerCalculationMethod method, bool isArabic) {
    return _offlineService.getMethodDisplayName(method, isArabic);
  }

  // Iqama delays in minutes
  static const Map<String, int> iqamaDelays = {
    'Fajr': 15, // 20-30 min
    'Dhuhr': 10,
    'Asr': 10,
    'Maghrib': 5,
    'Isha': 15, // 10-15 min
  };

  /// Determine current prayer status (Next Prayer or Waiting for Iqama)
  PrayerStatusEntity determinePrayerStatus(
    TimingsEntity timings,
    DateTime now,
  ) {
    String getCustom(String key, String def) =>
        _prefs.getString('custom_time_$key') ?? def;

    final fajrTime = getCustom('prayer_fajr', timings.fajr);
    final dhuhrKey = DateTime.now().weekday == DateTime.friday
        ? 'prayer_jumuah'
        : 'prayer_dhuhr';
    final dhuhrTime = getCustom(dhuhrKey, timings.dhuhr);
    final asrTime = getCustom('prayer_asr', timings.asr);
    final maghribTime = getCustom('prayer_maghrib', timings.maghrib);
    final ishaTime = getCustom('prayer_isha', timings.isha);

    final prayers = [
      {'key': 'prayer_fajr', 'time': fajrTime, 'name': 'Fajr'},
      {'key': dhuhrKey, 'time': dhuhrTime, 'name': 'Dhuhr'},
      {'key': 'prayer_asr', 'time': asrTime, 'name': 'Asr'},
      {'key': 'prayer_maghrib', 'time': maghribTime, 'name': 'Maghrib'},
      {'key': 'prayer_isha', 'time': ishaTime, 'name': 'Isha'},
    ];

    for (final prayer in prayers) {
      final timeStr = prayer['time'] as String;
      // Extract just the "HH:mm" part to protect against invalid formats
      final cleanTimeStr = timeStr.split(' ').first.split('(').first.trim();
      final timeParts = cleanTimeStr.split(':');
      final prayerTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      final prayerName = prayer['name'] as String;
      final delay = iqamaDelays[prayerName] ?? 0;
      final iqamaTime = prayerTime.add(Duration(minutes: delay));

      // Check if we are in Iqama period (Adhan passed -> Waiting for Iqama)
      if (now.isAfter(prayerTime) && now.isBefore(iqamaTime)) {
        return PrayerStatusEntity(
          type: PrayerStatusType.iqama,
          prayerNameKey: prayer['key'] as String,
          targetTime: iqamaTime,
          remaining: iqamaTime.difference(now),
          nextPrayerNameKey: prayer['key'] as String,
        );
      }

      // Check if this is the next prayer (Adhan not reached yet)
      if (prayerTime.isAfter(now)) {
        return PrayerStatusEntity(
          type: PrayerStatusType.nextPrayer,
          prayerNameKey: prayer['key'] as String,
          targetTime: prayerTime,
          remaining: prayerTime.difference(now),
          nextPrayerNameKey: prayer['key'] as String,
        );
      }
    }

    // If no prayer left today, show tomorrow's Fajr
    final nextFajrTime = getCustom('prayer_fajr', timings.fajr);
    final cleanFajrStr = nextFajrTime.split(' ').first.split('(').first.trim();
    final fajrParts = cleanFajrStr.split(':');
    final tomorrowFajr = DateTime(
      now.year,
      now.month,
      now.day + 1,
      int.parse(fajrParts[0]),
      int.parse(fajrParts[1]),
    );

    return PrayerStatusEntity(
      type: PrayerStatusType.nextPrayer,
      prayerNameKey: 'prayer_fajr',
      targetTime: tomorrowFajr,
      remaining: tomorrowFajr.difference(now),
      nextPrayerNameKey: 'prayer_fajr',
    );
  }
}
