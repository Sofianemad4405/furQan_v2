import 'dart:developer';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/features/home_widget/presentation/glassy_prayer_home_widget.dart';
import 'package:furqan/features/home_widget/services/prayer_widget_schedule.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service that manages rendering the Glassy Prayer Times Flutter widget
/// to an image and pushing it to the native home screen widget.
class HomeWidgetService {
  /// Background task entry point for periodic widget updates
  @pragma('vm:entry-point')
  static Future<void> backgroundCallback(Uri? uri) async {
    log('🔔 PrayerWidget Background Task: ${uri?.toString() ?? "update"}');
    try {
      // Background callbacks run in a fresh isolate — ensure the logo
      // is loaded before we render the widget image.
      await GlassyPrayerHomeWidget.preloadLogo();
      await updateHomeScreenWidget();
    } catch (e, stackTrace) {
      log('❌ Prayer widget background callback error: $e\n$stackTrace');
    }
  }

  static const _androidWidgetName = 'PrayerTimesWidgetProvider';
  static const _iOSWidgetName = 'PrayerTimesWidget';
  static const _imageKey = 'prayer_widget_background';
  static const _countdownKey = 'next_prayer_countdown';
  static const _channel = MethodChannel('com.sofiiiaaan.furqan/widget');

  /// One-time setup – call from [main].
  static Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId('group.com.sofiiiaaan.furqan');
      // Pre-load the logo into memory so the widget image always has the
      // logo on the very first render (no dependency on locale change).
      await GlassyPrayerHomeWidget.preloadLogo();
      log('✅ HomeWidget initialized');
    } catch (e) {
      log('❌ HomeWidget init failed: $e');
    }
  }

  /// Requests to pin the widget to the home screen.
  /// If a widget is already added, updates it instead of creating a new one.
  /// Returns [true] if the widget was updated or pin requested successfully.
  /// Returns [false] if pinning is not supported.
  static Future<bool> requestPinWidget() async {
    try {
      // Check if widget already exists
      // Check if widget already exists
      final List<int>? rawIds = await _channel.invokeListMethod<int>(
        'getPrayerWidgetIds',
      );
      final widgetIds = rawIds ?? [];

      if (widgetIds.isNotEmpty) {
        log(
          'ℹ️ Widget already exists (ID: ${widgetIds.first}), updating instead of creating new one.',
        );
        await updateHomeScreenWidget();
        return true;
      }

      // Check if pin-to-home is supported (Android 8.0+)
      final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
      if (supported) {
        // Pre-render the widget image so it's ready in SharedPrefs before
        // the first onUpdate() fires after the user places the widget.
        await updateHomeScreenWidget();
        await HomeWidget.requestPinWidget(
          name: _androidWidgetName,
          qualifiedAndroidName: 'com.sofiiiaaan.furqan.$_androidWidgetName',
        );
        return true;
      }

      return false;
    } catch (e) {
      log('❌ Pin widget failed: $e');
      rethrow;
    }
  }

  /// Computes current prayer data, renders the Flutter widget to a PNG,
  /// and triggers a native widget update.
  static Future<void> updateHomeScreenWidget() async {
    try {
      final widget = await _buildWidgetWithLiveData();

      // renderFlutterWidget requires a platform view (implicitView).
      // In the WorkManager background isolate this is always null, so the
      // render is skipped but the native update (with the fresh timestamp
      // saved by _buildWidgetWithLiveData) still fires.
      if (ui.PlatformDispatcher.instance.implicitView != null) {
        try {
          await GlassyPrayerHomeWidget.preloadLogo();
          await HomeWidget.renderFlutterWidget(
            widget,
            key: _imageKey,
            logicalSize: const Size(380, 200),
            pixelRatio: 3.0,
          );
        } catch (renderErr) {
          log('⚠️ Widget image render failed: $renderErr');
          // Not fatal — native layer will keep the last PNG and use new timestamp.
        }
      }

      // Always trigger a native refresh so the Chronometer picks up the
      // updated next_prayer_timestamp even when rendering was skipped.
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: _iOSWidgetName,
      );

      log('✅ Home screen widget updated');
    } catch (e) {
      log('❌ Failed to update home screen widget: $e');
    }
  }

  // ───────── private helpers ─────────

  static Future<GlassyPrayerHomeWidget> _buildWidgetWithLiveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final repo = UnifiedPrayerTimesRepository(prefs);

      // Get cached location from LocationService keys
      final lat =
          prefs.getDouble('cached_latitude') ?? 21.4225; // Default Makkah
      final lng = prefs.getDouble('cached_longitude') ?? 39.8262;

      // Get city name from cached address
      String cityName = 'Makkah, KSA';
      final addressList = prefs.getStringList('user_address');
      final isArabic = (prefs.getString('locale') ?? '').contains('ar');

      if (addressList != null && addressList.isNotEmpty) {
        // Address is stored as [line1, line2]
        // Translate city names to match current locale
        cityName = _translateCityName(
          addressList.join(isArabic ? ' - ' : ', '),
          isArabic,
        );
      } else {
        // Fallback or explicit user city
        String storedCity = prefs.getString('user_city') ?? 'Makkah';
        // Normalize Makkah check
        if (storedCity.toLowerCase().trim() == 'makkah' ||
            storedCity.toLowerCase().trim() == 'mecca') {
          cityName = isArabic ? 'مكة المكرمة' : 'Makkah';
        } else {
          cityName = storedCity;
        }
      }

      final response = await repo.getPrayerTimes(
        latitude: lat,
        longitude: lng,
        date: DateTime.now(),
      );

      final widget = await _fromPrayerResponse(
        response,
        cityName,
        isArabic,
        prefs,
      );
      return widget;
    } catch (e) {
      log('⚠️ Using demo widget data: $e');
      // Pass locale to demo fallback
      final prefs = await SharedPreferences.getInstance();
      final isArabic = (prefs.getString('locale') ?? '').contains('ar');
      final demo = GlassyPrayerHomeWidget.demo(isArabic: isArabic);
      // Save a demo timestamp so the Chronometer has a target to count down to.
      await HomeWidget.saveWidgetData(
        'next_prayer_timestamp',
        demo.targetDate.millisecondsSinceEpoch,
      );
      return demo;
    }
  }

  /// Maps a [PrayerResponseEntity] to the widget UI.
  static Future<GlassyPrayerHomeWidget> _fromPrayerResponse(
    PrayerResponseEntity response,
    String cityName,
    bool isArabic,
    SharedPreferences prefs,
  ) async {
    final t = response.timings;

    String getCustom(String key, String def) =>
        prefs.getString('custom_time_$key') ?? def;

    final fajrTime = getCustom('prayer_fajr', t.fajr);
    final dhuhrKey = DateTime.now().weekday == DateTime.friday
        ? 'prayer_jumuah'
        : 'prayer_dhuhr';
    final dhuhrTime = getCustom(dhuhrKey, t.dhuhr);
    final asrTime = getCustom('prayer_asr', t.asr);
    final maghribTime = getCustom('prayer_maghrib', t.maghrib);
    final ishaTime = getCustom('prayer_isha', t.isha);

    // Capture a single time snapshot for all calculations
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    // Build prayer list with raw times → determine next prayer
    final rawPrayers = [
      _RawPrayer('Fajr', fajrTime, Icons.nights_stay_rounded),
      _RawPrayer('Dhuhr', dhuhrTime, Icons.wb_sunny_rounded),
      _RawPrayer('Asr', asrTime, Icons.wb_twilight_rounded),
      _RawPrayer('Maghrib', maghribTime, Icons.wb_twilight_rounded),
      _RawPrayer('Isha', ishaTime, Icons.dark_mode_rounded),
    ];

    // Find next prayer (single pass, deterministic)
    String nextNameKey = rawPrayers.first.name;
    String nextTimeStr = rawPrayers.first.time;
    bool foundNext = false;

    for (final p in rawPrayers) {
      final mins = _timeToMinutes(p.time);
      // Use strictly-greater-than: a prayer at exactly the current minute is
      // considered "just started / already fired", so skip it and show the NEXT one.
      if (mins > currentMinutes) {
        nextNameKey = p.name;
        nextTimeStr = p.time;
        foundNext = true;
        break; // First future prayer is the next one
      }
    }

    // If no prayer found in the future, wrap to tomorrow's Fajr
    final bool isTomorrow = !foundNext;
    if (isTomorrow) {
      nextNameKey = 'Fajr';
      nextTimeStr = rawPrayers.first.time;
    }

    // ── Compute all derived values from the same snapshot ──
    final nextNameLocalized = _getLocalizedPrayerName(nextNameKey, isArabic);
    final nextPrayerLabel = isArabic ? 'الصلاة القادمة' : 'Next Prayer';
    final nextTimeFormatted = _formatTime12Short(nextTimeStr, isArabic);

    // Calculate absolute target DateTime
    final nextTimeParts = nextTimeStr
        .split(' ')
        .first
        .split('(')
        .first
        .trim()
        .split(':');
    final nextH = int.parse(nextTimeParts[0]);
    final nextM = int.parse(nextTimeParts[1]);

    var targetDate = DateTime(now.year, now.month, now.day, nextH, nextM);
    // Ensure targetDate is always in the future.
    // If tomorrow-wrap flag is set, or if the computed time is already in the past,
    // advance by one day.
    if (isTomorrow ||
        targetDate.isBefore(now) ||
        targetDate.isAtSameMomentAs(now)) {
      targetDate = targetDate.add(const Duration(days: 1));
    }

    final targetMillis = targetDate.millisecondsSinceEpoch;
    final countdownText = _formatCountdown(
      targetDate.difference(now),
      isArabic,
    );

    final dualDate = PrayerWidgetSchedule.formatDualDate(
      now,
      isArabic: isArabic,
    );

    // Persist multi-day prayer timestamps so PrayerTimesWidgetProvider can
    // roll the countdown forward natively when a prayer passes, without
    // requiring a tap or waiting for a cold Flutter isolate.
    final multiDay = PrayerScheduleSource(prefs).daysFrom(
      now,
      count: 2,
      today: (
        fajr: fajrTime,
        dhuhr: dhuhrTime,
        asr: asrTime,
        maghrib: maghribTime,
        isha: ishaTime,
      ),
    );
    final upcomingTimestamps = PrayerWidgetSchedule.buildUpcomingTimestampsMs(
      now: now,
      days: multiDay,
    );

    // Save data for Native Widget (if supported)
    await HomeWidget.saveWidgetData('next_prayer_timestamp', targetMillis);
    await HomeWidget.saveWidgetData(
      'prayer_schedule_timestamps',
      upcomingTimestamps.join(','),
    );
    await HomeWidget.saveWidgetData('hijri_date', dualDate.hijri);
    await HomeWidget.saveWidgetData('gregorian_date', dualDate.gregorian);
    await HomeWidget.saveWidgetData('is_arabic', isArabic);
    await HomeWidget.saveWidgetData(_countdownKey, countdownText);

    // Build prayer data list – highlight the next prayer
    final prayers = rawPrayers.map((p) {
      return PrayerWidgetData(
        name: _getLocalizedPrayerName(p.name, isArabic),
        time: _formatTime12Short(p.time, isArabic),
        icon: p.icon,
        isHighlighted: p.name == nextNameKey,
      );
    }).toList();

    return GlassyPrayerHomeWidget(
      locationName: cityName,
      nextPrayerName: nextNameLocalized,
      nextPrayerTime: nextTimeFormatted,
      nextPrayerLabel: nextPrayerLabel,
      hijriDate: dualDate.hijri,
      gregorianDate: dualDate.gregorian,
      targetDate: targetDate,
      prayers: prayers,
      isArabic: isArabic,
    );
  }

  static int _timeToMinutes(String time24) {
    // Handles "HH:mm" or "HH:mm (EET)" etc.
    final cleaned = time24.split(' ').first.split('(').first.trim();
    final parts = cleaned.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String _formatTime12Short(String time24, bool isArabic) {
    final cleaned = time24.split(' ').first.split('(').first.trim();
    final parts = cleaned.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];

    // Standard 12h logic
    final h12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    final String timeEn = '$h12:$minute';

    if (isArabic) {
      return _toArabicDigits(timeEn);
    }
    return timeEn;
  }

  static String _getLocalizedPrayerName(String key, bool isArabic) {
    if (!isArabic) return key;
    switch (key) {
      case 'Fajr':
        return 'الفجر';
      case 'Dhuhr':
        return 'الظهر';
      case 'Asr':
        return 'العصر';
      case 'Maghrib':
        return 'المغرب';
      case 'Isha':
        return 'العشاء';
      default:
        return key;
    }
  }

  static String _formatCountdown(Duration remaining, bool isArabic) {
    final safeRemaining = remaining.isNegative ? Duration.zero : remaining;
    final totalSeconds = safeRemaining.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final formatted =
        '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    return isArabic ? _toArabicDigits(formatted) : formatted;
  }

  static String _toArabicDigits(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    String result = input;
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }

  /// Translate common city names to match locale
  static String _translateCityName(String address, bool isArabic) {
    // Map of English city names to Arabic
    const cityTranslations = {
      // Saudi Arabia
      'Makkah': 'مكة المكرمة',
      'Mecca': 'مكة المكرمة',
      'Medina': 'المدينة المنورة',
      'Madinah': 'المدينة المنورة',
      'Riyadh': 'الرياض',
      'Jeddah': 'جدة',
      'Dammam': 'الدمام',
      'Taif': 'الطائف',
      // Egypt
      'Cairo': 'القاهرة',
      'Alexandria': 'الإسكندرية',
      'Giza': 'الجيزة',
      // UAE
      'Dubai': 'دبي',
      'Abu Dhabi': 'أبوظبي',
      'Sharjah': 'الشارقة',
      // Jordan
      'Amman': 'عمان',
      // Kuwait
      'Kuwait': 'الكويت',
      'Kuwait City': 'مدينة الكويت',
      // Qatar
      'Doha': 'الدوحة',
      // Bahrain
      'Manama': 'المنامة',
      // Palestine
      'Jerusalem': 'القدس',
      'Gaza': 'غزة',
      'Ramallah': 'رام الله',
      // Lebanon
      'Beirut': 'بيروت',
      // Syria
      'Damascus': 'دمشق',
      'Aleppo': 'حلب',
      // Iraq
      'Baghdad': 'بغداد',
      'Basra': 'البصرة',
      // Other major cities
      'Istanbul': 'إسطنبول',
      'Ankara': 'أنقرة',
      'Casablanca': 'الدار البيضاء',
      'Rabat': 'الرباط',
      'Tunis': 'تونس',
      'Algiers': 'الجزائر',
      'Khartoum': 'الخرطوم',
    };

    if (isArabic) {
      // English to Arabic: Check each English key
      for (var entry in cityTranslations.entries) {
        if (address.contains(entry.key)) {
          address = address.replaceAll(entry.key, entry.value);
        }
      }
    } else {
      // Arabic to English: Check each Arabic value
      for (var entry in cityTranslations.entries) {
        if (address.contains(entry.value)) {
          address = address.replaceAll(entry.value, entry.key);
        }
      }
    }

    return address;
  }
}

class _RawPrayer {
  final String name;
  final String time;
  final IconData icon;
  const _RawPrayer(this.name, this.time, this.icon);
}
