import 'package:home_widget/home_widget.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class WidgetSyncService {
  static const String _groupId =
      'group.com.furqan.app'; // Update this for iOS App Groups
  static const String _androidWidgetName = 'FurqanWidgetProvider';
  static const String _androidChallengesWidgetName = 'ChallengesWidgetProvider';
  static const String _iosWidgetName = 'FurqanWidget';

  /// Syncs prayer times data to the home screen widgets
  static Future<void> syncWidgetData({
    required String nextPrayerName,
    required String nextPrayerTime,
    required int nextPrayerIndex, // 0-4
    required List<String> allPrayerTimes, // Fajr, Dhuhr, Asr, Maghrib, Isha
    required double dailyProgress, // 0.0 to 1.0
    required int dhikrCount,
    required String readingStatus,
    required int streakDays,
  }) async {
    try {
      if (Platform.isIOS) {
        await HomeWidget.setAppGroupId(_groupId);
      }

      // Save next prayer info
      await HomeWidget.saveWidgetData('next_prayer_name', nextPrayerName);
      await HomeWidget.saveWidgetData('next_prayer_time', nextPrayerTime);
      await HomeWidget.saveWidgetData('next_prayer_index', nextPrayerIndex);

      // Save all prayer timings
      if (allPrayerTimes.length >= 5) {
        await HomeWidget.saveWidgetData('fajr_time', allPrayerTimes[0]);
        await HomeWidget.saveWidgetData('dhuhr_time', allPrayerTimes[1]);
        await HomeWidget.saveWidgetData('asr_time', allPrayerTimes[2]);
        await HomeWidget.saveWidgetData('maghrib_time', allPrayerTimes[3]);
        await HomeWidget.saveWidgetData('isha_time', allPrayerTimes[4]);
      }

      // Save other stats
      await HomeWidget.saveWidgetData('daily_progress', dailyProgress);
      await HomeWidget.saveWidgetData('dhikr_count', dhikrCount);
      await HomeWidget.saveWidgetData('reading_status', readingStatus);
      await HomeWidget.saveWidgetData('streak_days', streakDays);

      // Trigger update for Prayer widget
      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: _iosWidgetName,
      );
    } catch (e) {
      debugPrint('WidgetSyncService Sync Error: $e');
    }
  }

  /// Syncs daily challenges data to the challenges widget
  static Future<void> syncChallengesData({
    required String challenge1Title,
    required String challenge1Progress,
    required bool challenge1Complete,
    required String challenge2Title,
    required String challenge2Progress,
    required bool challenge2Complete,
    required String challenge3Title,
    required String challenge3Progress,
    required bool challenge3Complete,
    required int completedCount,
  }) async {
    try {
      if (Platform.isIOS) {
        await HomeWidget.setAppGroupId(_groupId);
      }

      // Challenge 1
      await HomeWidget.saveWidgetData('challenge_1_title', challenge1Title);
      await HomeWidget.saveWidgetData(
        'challenge_1_progress',
        challenge1Progress,
      );
      await HomeWidget.saveWidgetData(
        'challenge_1_complete',
        challenge1Complete,
      );

      // Challenge 2
      await HomeWidget.saveWidgetData('challenge_2_title', challenge2Title);
      await HomeWidget.saveWidgetData(
        'challenge_2_progress',
        challenge2Progress,
      );
      await HomeWidget.saveWidgetData(
        'challenge_2_complete',
        challenge2Complete,
      );

      // Challenge 3
      await HomeWidget.saveWidgetData('challenge_3_title', challenge3Title);
      await HomeWidget.saveWidgetData(
        'challenge_3_progress',
        challenge3Progress,
      );
      await HomeWidget.saveWidgetData(
        'challenge_3_complete',
        challenge3Complete,
      );

      // Total completed
      await HomeWidget.saveWidgetData('challenges_completed', completedCount);

      // Trigger update for Challenges widget
      await HomeWidget.updateWidget(
        androidName: _androidChallengesWidgetName,
        iOSName: _iosWidgetName, // Use same iOS widget for now
      );
    } catch (e) {
      debugPrint('WidgetSyncService Challenges Sync Error: $e');
    }
  }
}
