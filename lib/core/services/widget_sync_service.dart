import 'package:home_widget/home_widget.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class WidgetSyncService {
  static const String _groupId =
      'group.com.furqan.app'; // Update this for iOS App Groups
  static const String _androidWidgetName = 'FurqanWidgetProvider';
  static const String _iosWidgetName = 'FurqanWidget';

  /// Syncs data to the home screen widgets
  static Future<void> syncWidgetData({
    required String nextPrayerName,
    required String nextPrayerTime,
    required double dailyProgress, // 0.0 to 1.0
    required int dhikrCount,
    required String readingStatus,
    required int streakDays,
  }) async {
    try {
      if (Platform.isIOS) {
        await HomeWidget.setAppGroupId(_groupId);
      }

      // Save values - using strings for complex types to be safe
      await HomeWidget.saveWidgetData('next_prayer_name', nextPrayerName);
      await HomeWidget.saveWidgetData('next_prayer_time', nextPrayerTime);
      await HomeWidget.saveWidgetData('daily_progress', dailyProgress);
      await HomeWidget.saveWidgetData('dhikr_count', dhikrCount);
      await HomeWidget.saveWidgetData('reading_status', readingStatus);
      await HomeWidget.saveWidgetData('streak_days', streakDays);

      // Trigger update
      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: _iosWidgetName,
      );
    } catch (e) {
      debugPrint('WidgetSyncService Sync Error: $e');
    }
  }
}
