import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:furqan/features/home_widget/presentation/glassy_prayer_home_widget.dart';
import 'package:furqan/features/home_widget/services/prayer_widget_schedule.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supplies Android RemoteViews and the iOS widget snapshot.
@pragma('vm:entry-point')
class HomeWidgetService {
  /// Background task entry point for periodic widget updates
  @pragma('vm:entry-point')
  static Future<void> backgroundCallback(Uri? uri) async {
    log('🔔 PrayerWidget Background Task: ${uri?.toString() ?? "update"}');
    try {
      await (await SharedPreferences.getInstance()).reload();
      await updateHomeScreenWidget();
    } catch (e, stackTrace) {
      log('❌ Prayer widget background callback error: $e\n$stackTrace');
    }
  }

  static const _androidWidgetName = 'PrayerTimesWidgetProvider';
  static const _androidProvider = 'com.sofiiiaaan.furqan.$_androidWidgetName';
  static const _iOSWidgetName = 'PrayerTimesWidget';
  static const _imageKey = 'prayer_widget_background';
  static const _countdownKey = 'next_prayer_countdown';
  static const _channel = MethodChannel('com.sofiiiaaan.furqan/widget');

  /// One-time setup – call from [main].
  static Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId('group.com.sofiiiaaan.furqan');
      if (Platform.isIOS) await GlassyPrayerHomeWidget.preloadLogo();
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
      final List<int>? rawIds = await _channel.invokeListMethod<int>(
        'getPrayerWidgetIds',
      );
      final widgetIds = rawIds ?? [];

      if (widgetIds.isNotEmpty) {
        log(
          'ℹ️ Widget already exists (ID: ${widgetIds.first}), updating instead of creating new one.',
        );
        await _publishAndUpdate();
        return true;
      }

      // Check if pin-to-home is supported (Android 8.0+)
      final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
      if (supported) {
        // The first onUpdate reads this schedule as soon as the widget is placed.
        await _publishSchedule();
        await HomeWidget.requestPinWidget(
          name: _androidWidgetName,
          qualifiedAndroidName: _androidProvider,
        );
        return true;
      }

      return false;
    } catch (e) {
      log('❌ Pin widget failed: $e');
      rethrow;
    }
  }

  static Future<void> updateHomeScreenWidget() async {
    try {
      await _publishAndUpdate();
      log('✅ Home screen widget updated');
    } catch (e) {
      log('❌ Failed to update home screen widget: $e');
    }
  }

  // ───────── private helpers ─────────

  // Pin requests must surface publication failures to the settings screen.
  static Future<void> _publishAndUpdate() async {
    await _publishSchedule();
    await HomeWidget.updateWidget(
      name: _androidWidgetName,
      qualifiedAndroidName: _androidProvider,
      iOSName: _iOSWidgetName,
    );
  }

  static Future<void> _publishSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final source = PrayerScheduleSource(prefs);
    final now = DateTime.now();

    final isArabic = (prefs.getString('locale') ?? '').contains('ar');
    final cityName = widgetCity(prefs, isArabic);

    // Use the same confirmed location and calculation method as offline alerts.
    final days = source.daysFrom(now, count: 2);
    final schedule = buildSchedule(days, cityName, isArabic);
    if (Platform.isAndroid) {
      // Publish a single consistent schedule. Android selects the next prayer
      // without decoding images or starting a Flutter engine at each alarm.
      final saved = await HomeWidget.saveWidgetData(
        'prayer_widget_schedule',
        jsonEncode(schedule),
      );
      if (saved != true) throw StateError('Could not save widget schedule');
      return;
    }

    final today = schedule.first;
    final next = PrayerWidgetSchedule.upcomingPrayers(
      now: now,
      days: days,
    ).first;
    final target = next.date;
    final dates = PrayerWidgetSchedule.formatDualDate(now, isArabic: isArabic);
    await HomeWidget.saveWidgetData(
      'next_prayer_timestamp',
      target.millisecondsSinceEpoch,
    );
    await HomeWidget.saveWidgetData('hijri_date', dates.hijri);
    await HomeWidget.saveWidgetData('gregorian_date', dates.gregorian);
    await HomeWidget.saveWidgetData('is_arabic', isArabic);
    await HomeWidget.saveWidgetData(
      _countdownKey,
      _formatCountdown(target.difference(now), isArabic),
    );
    if (ui.PlatformDispatcher.instance.implicitView == null) return;
    await GlassyPrayerHomeWidget.preloadLogo();
    const icons = [
      Icons.nights_stay_rounded,
      Icons.wb_sunny_rounded,
      Icons.wb_twilight_rounded,
      Icons.wb_twilight_rounded,
      Icons.dark_mode_rounded,
    ];
    await HomeWidget.renderFlutterWidget(
      GlassyPrayerHomeWidget(
        locationName: cityName,
        nextPrayerName: PrayerNotificationPlanner.localizedPrayerName(
          next.name,
          isArabic,
        ),
        nextPrayerTime: _formatTime12Short(target, isArabic),
        nextPrayerLabel: isArabic ? 'الصلاة القادمة' : 'Next Prayer',
        hijriDate: dates.hijri,
        gregorianDate: dates.gregorian,
        targetDate: target,
        isArabic: isArabic,
        prayers: [
          for (final (i, p) in today.prayers.indexed)
            PrayerWidgetData(
              name: p.name,
              time: p.time,
              icon: icons[i],
              isHighlighted: p.timestamp == target.millisecondsSinceEpoch,
            ),
        ],
      ),
      key: _imageKey,
      logicalSize: const Size(380, 200),
      pixelRatio: 3.0,
    );
  }

  @visibleForTesting
  static List<WidgetDay> buildSchedule(
    List<DailyPrayerScheduleInput> days,
    String city,
    bool isArabic,
  ) {
    return [
      for (final day in days)
        WidgetDay(
          date: day.date,
          city: city,
          isArabic: isArabic,
          prayers: [
            for (final (key, time) in day.prayers)
              _widgetPrayer(day.date, key, time, isArabic),
          ],
        ),
    ];
  }

  static WidgetPrayer _widgetPrayer(
    DateTime date,
    String key,
    String time,
    bool isArabic,
  ) {
    final target = PrayerWidgetSchedule.parseTimeOnDate(date, time);
    if (target == null) {
      // Android requires five valid entries. Leave the prior schedule intact.
      throw FormatException('Invalid widget prayer time for $key', time);
    }
    return WidgetPrayer(
      PrayerNotificationPlanner.localizedPrayerName(key, isArabic),
      _formatTime12Short(target, isArabic),
      target.millisecondsSinceEpoch,
    );
  }

  static String _formatTime12Short(DateTime target, bool isArabic) {
    final hour = target.hour % 12;
    final time =
        "${hour == 0 ? 12 : hour}:${target.minute.toString().padLeft(2, '0')}";
    return isArabic ? PrayerWidgetSchedule.toArabicDigits(time) : time;
  }

  static String _formatCountdown(Duration remaining, bool isArabic) {
    final safeRemaining = remaining.isNegative ? Duration.zero : remaining;
    final totalSeconds = safeRemaining.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final formatted =
        '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    return isArabic
        ? PrayerWidgetSchedule.toArabicDigits(formatted)
        : formatted;
  }

  @visibleForTesting
  static String widgetCity(SharedPreferences prefs, bool isArabic) {
    // GPS can update user_address independently of a pinned prayer location.
    final pinned =
        prefs.getBool('use_default_location') != false &&
        PrayerScheduleSource(prefs).savedCoordinates ==
            (
              prefs.getDouble('default_latitude'),
              prefs.getDouble('default_longitude'),
            );
    if (pinned) {
      // The widget has room for one city. Search can return the country in a
      // different language, so only use it if the city itself is unavailable.
      final city = prefs.getString('default_city')?.trim() ?? '';
      final country = prefs.getString('default_country')?.trim() ?? '';
      return _translateCityName(city.isEmpty ? country : city, isArabic);
    }
    final lines = prefs.getStringList('user_address') ?? const <String>[];
    final address = lines
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join(isArabic ? ' - ' : ', ');
    if (address.isNotEmpty) {
      return _translateCityName(address, isArabic);
    }
    // A GPS fix can arrive before its address or without a network connection.
    if (PrayerScheduleSource(prefs).savedCoordinates != null) return '';
    final city = prefs.getString('user_city')?.trim() ?? '';
    if (city.isEmpty ||
        const {'makkah', 'mecca'}.contains(city.toLowerCase())) {
      return isArabic ? 'مكة المكرمة' : 'Makkah';
    }
    return _translateCityName(city, isArabic);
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

class WidgetPrayer {
  final String name;
  final String time;
  final int timestamp;
  const WidgetPrayer(this.name, this.time, this.timestamp);
  Map<String, Object> toJson() => {
    'name': name,
    'time': time,
    'timestamp': timestamp,
  };
}

class WidgetDay {
  final DateTime date;
  final String city;
  final bool isArabic;
  final List<WidgetPrayer> prayers;
  const WidgetDay({
    required this.date,
    required this.city,
    required this.isArabic,
    required this.prayers,
  });
  Map<String, Object> toJson() => {
    'start': date.millisecondsSinceEpoch,
    'date': PrayerWidgetSchedule.formatDualDate(
      date,
      isArabic: isArabic,
    ).combined,
    'city': city,
    'arabic': isArabic,
    'prayers': prayers,
  };
}
