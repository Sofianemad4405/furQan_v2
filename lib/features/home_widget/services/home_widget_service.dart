import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/features/home_widget/presentation/glassy_prayer_home_widget.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service that manages rendering the Glassy Prayer Times Flutter widget
/// to an image and pushing it to the native home screen widget.
class HomeWidgetService {
  static const _androidWidgetName = 'PrayerTimesWidgetProvider';
  static const _iOSWidgetName = 'PrayerTimesWidget';
  static const _imageKey = 'prayer_widget_image';

  /// One-time setup – call from [main].
  static Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId('group.com.sofian.furqaaan');
      log('✅ HomeWidget initialized');
    } catch (e) {
      log('❌ HomeWidget init failed: $e');
    }
  }

  /// Computes current prayer data, renders the Flutter widget to a PNG,
  /// and triggers a native widget update.
  static Future<void> updateHomeScreenWidget() async {
    try {
      final widget = await _buildWidgetWithLiveData();

      // Render to image — 380×200 logical px at 3× pixel ratio = 1140×600 px
      await HomeWidget.renderFlutterWidget(
        widget,
        key: _imageKey,
        logicalSize: const Size(380, 200),
        pixelRatio: 3.0,
      );

      // Trigger native refresh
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
        // We join them or pick the most relevant one.
        // Usually line1 is City, Region
        cityName = addressList.join(isArabic ? ' - ' : ', ');
      } else {
        cityName =
            prefs.getString('user_city') ??
            (isArabic ? 'مكة المكرمة' : 'Makkah');
      }

      final response = await repo.getPrayerTimes(
        latitude: lat,
        longitude: lng,
        date: DateTime.now(),
      );

      final widget = await _fromPrayerResponse(response, cityName, isArabic);
      return widget;
    } catch (e) {
      log('⚠️ Using demo widget data: $e');
      return GlassyPrayerHomeWidget.demo();
    }
  }

  /// Maps a [PrayerResponseEntity] to the widget UI.
  static Future<GlassyPrayerHomeWidget> _fromPrayerResponse(
    PrayerResponseEntity response,
    String cityName,
    bool isArabic,
  ) async {
    final t = response.timings;
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    // Build prayer list with raw times → determine next prayer
    final rawPrayers = [
      _RawPrayer('Fajr', t.fajr, Icons.nights_stay_rounded),
      _RawPrayer('Dhuhr', t.dhuhr, Icons.wb_sunny_rounded),
      _RawPrayer('Asr', t.asr, Icons.wb_twilight_rounded),
      _RawPrayer('Maghrib', t.maghrib, Icons.wb_twilight_rounded),
      _RawPrayer('Isha', t.isha, Icons.dark_mode_rounded),
    ];

    // Find next prayer
    String nextNameKey = rawPrayers.last.name;
    String nextTimeStr = rawPrayers.last.time;
    bool foundNext = false;

    for (final p in rawPrayers) {
      final mins = _timeToMinutes(p.time);
      if (mins > currentMinutes && !foundNext) {
        nextNameKey = p.name;
        nextTimeStr = p.time;
        foundNext = true;
      }
    }

    if (!foundNext) {
      // All prayers passed – next is tomorrow's Fajr
      nextNameKey = 'Fajr';
      nextTimeStr = rawPrayers.first.time;
    }

    final nextNameLocalized = _getLocalizedPrayerName(nextNameKey, isArabic);

    // Format Next Prayer Time
    final nextTimeFormatted = _formatTime12Short(nextTimeStr, isArabic);

    // Calculate target timestamp for Native Chronometer
    final nextTimeParts = nextTimeStr.split(':');
    final nextH = int.parse(nextTimeParts[0]);
    final nextM = int.parse(nextTimeParts[1]);

    var targetDate = DateTime(now.year, now.month, now.day, nextH, nextM);
    // If target is earlier than now (plus a buffer), it must be tomorrow
    // actually _timeToMinutes logic handled the diff, but here we need absolute time.
    // If nextPrayerMinutes < currentMinutes, it's tomorrow.
    final nextPrayerMinutes = _timeToMinutes(
      nextTimeStr,
    ); // Recalculate for comparison
    if (nextPrayerMinutes < currentMinutes) {
      targetDate = targetDate.add(const Duration(days: 1));
    }

    final targetMillis = targetDate.millisecondsSinceEpoch;

    // Save data for Native Widget (if supported)
    await HomeWidget.saveWidgetData('next_prayer_timestamp', targetMillis);
    await HomeWidget.saveWidgetData('is_arabic', isArabic);

    // Calculate countdown duration
    final durationUntilNextPrayer = targetDate.difference(now);
    final diffMinutes = durationUntilNextPrayer.inMinutes;
    final diffSecs = durationUntilNextPrayer.inSeconds % 60;

    // Format for Flutter Widget (Static Text)
    // We display this as a fallback.
    // If the Native App is rebuilt, the Chronometer might overlay this.
    // Ideally we would hide this if Chronometer is active, but we can't easily detect that from here.
    // For now, we restore the text so it's not empty.
    final hours = diffMinutes ~/ 60;
    final mins = diffMinutes % 60;
    final secs = diffSecs;

    final countdown = isArabic
        ? '${_toArabicDigits(hours.toString())}س ${_toArabicDigits(mins.toString())}د ${_toArabicDigits(secs.toString())}ث'
        : '${hours}h ${mins}m ${secs}s';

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
      countdown: countdown,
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

  static String _toArabicDigits(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    String result = input;
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }
}

class _RawPrayer {
  final String name;
  final String time;
  final IconData icon;
  const _RawPrayer(this.name, this.time, this.icon);
}
