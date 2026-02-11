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

      // Try to get last known location from prefs; fallback to Cairo
      final lat = prefs.getDouble('user_latitude') ?? 30.5727787;
      final lng = prefs.getDouble('user_longitude') ?? 31.582086;
      final cityName = prefs.getString('user_city') ?? 'Cairo, Egypt';

      final response = await repo.getPrayerTimes(
        latitude: lat,
        longitude: lng,
        date: DateTime.now(),
      );

      return _fromPrayerResponse(response, cityName);
    } catch (e) {
      log('⚠️ Using demo widget data: $e');
      return GlassyPrayerHomeWidget.demo();
    }
  }

  /// Maps a [PrayerResponseEntity] to the widget UI.
  static GlassyPrayerHomeWidget _fromPrayerResponse(
    PrayerResponseEntity response,
    String cityName,
  ) {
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
    String nextName = rawPrayers.last.name;
    int nextMins = 0;
    bool foundNext = false;

    for (final p in rawPrayers) {
      final mins = _timeToMinutes(p.time);
      if (mins > currentMinutes && !foundNext) {
        nextName = p.name;
        nextMins = mins - currentMinutes;
        foundNext = true;
      }
    }

    if (!foundNext) {
      // All prayers passed – next is tomorrow's Fajr
      nextName = 'Fajr';
      final fajrMins = _timeToMinutes(rawPrayers.first.time);
      nextMins = (24 * 60 - currentMinutes) + fajrMins;
    }

    // Format countdown
    final hours = nextMins ~/ 60;
    final mins = nextMins % 60;
    final secs = 60 - now.second;
    final countdown =
        '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

    // Build prayer data list – highlight the next prayer
    final prayers = rawPrayers.map((p) {
      return PrayerWidgetData(
        name: p.name,
        time: _formatTime12Short(p.time),
        icon: p.icon,
        isHighlighted: p.name == nextName,
      );
    }).toList();

    return GlassyPrayerHomeWidget(
      locationName: cityName,
      nextPrayerName: nextName,
      countdown: countdown,
      prayers: prayers,
    );
  }

  static int _timeToMinutes(String time24) {
    // Handles "HH:mm" or "HH:mm (EET)" etc.
    final cleaned = time24.split(' ').first.split('(').first.trim();
    final parts = cleaned.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String _formatTime12Short(String time24) {
    final cleaned = time24.split(' ').first.split('(').first.trim();
    final parts = cleaned.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final h12 = hour > 12
        ? hour - 12
        : (hour == 0 ? 12 : hour);
    return '$h12:$minute';
  }
}

class _RawPrayer {
  final String name;
  final String time;
  final IconData icon;
  const _RawPrayer(this.name, this.time, this.icon);
}
