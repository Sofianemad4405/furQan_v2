import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/adhan_service.dart';
import 'package:furqan/core/services/download_notification_service.dart';
import 'package:furqan/core/services/offline_prayer_times_service.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/surah_download_service.dart';
import 'dart:math' as math;
import 'package:path_provider/path_provider.dart';

/// Contract for notification operations used by the app.
abstract class INotificationService {
  /// Initializes timezone, plugin settings, and notification channels.

  Future<void> initialize({bool force = false});

  /// Triggers an immediate mock Adhan notification for testing.

  Future<void> triggerInstantAdhan();

  /// Schedules one daily Khatmah reminder at the given [hour] and [minute].

  Future<void> scheduleKhatmahReminder(
    int hour,
    int minute, {
    bool isArabic = false,
  });

  /// Cancels the single custom Khatmah reminder.

  Future<void> cancelKhatmahReminder();

  /// Schedules a daily Azkar reminder at the given [hour] and [minute].

  Future<void> scheduleAzkarReminder({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? payload,
  });

  /// Cancels a previously scheduled Azkar reminder by [id].

  Future<void> cancelAzkarReminder(int id);

  /// Returns and clears any pending navigation payload from tapped notifications.

  String? consumeNavigationPayload();

  /// Requests notification-related permissions from the OS.

  Future<bool> requestPermissions();

  /// Checks whether notifications are currently allowed on this device.

  Future<bool> hasNotificationPermission();

  /// Schedules all daily prayer notifications from provided prayer times.

  Future<void> schedulePrayerNotifications({
    required String fajr,
    required String dhuhr,
    required String asr,
    required String maghrib,
    required String isha,
    bool isArabic = false,
  });

  /// Cancels all prayer-time notifications (before, at-time, and post-prayer adhkar).

  Future<void> cancelPrayerNotifications({bool logAsCancelled = false});

  /// Persists and applies prayer notification enable/disable state.

  Future<void> setPrayerNotificationsEnabled(bool enabled);

  /// Returns whether prayer notifications are enabled in preferences.

  Future<bool> arePrayerNotificationsEnabled();

  /// Schedules daily challenge reminder notifications.

  Future<void> scheduleDailyChallengeReminders({bool isArabic = false});

  /// Cancels all daily challenge reminders.

  Future<void> cancelChallengeReminders({bool logAsCancelled = false});

  /// Persists and applies challenge reminder enable/disable state.

  Future<void> setChallengeRemindersEnabled(bool enabled);

  /// Returns whether challenge reminders are enabled in preferences.

  Future<bool> areChallengeRemindersEnabled();

  /// Schedules recurring Khatmah reminders (midday and evening).

  Future<void> scheduleKhatmahReminders({bool isArabic = false});

  /// Cancels recurring Khatmah reminders.

  Future<void> cancelKhatmahReminders({bool logAsCancelled = false});

  /// Persists and applies Khatmah reminder enable/disable state.

  Future<void> setKhatmahRemindersEnabled(bool enabled);

  /// Returns whether Khatmah reminders are enabled in preferences.

  Future<bool> areKhatmahRemindersEnabled();

  /// Schedules a near-time debug prayer notification.

  Future<void> scheduleDebugPrayerNotification();

  /// Shows an immediate local test notification.

  Future<void> showTestNotification({
    String title = 'Test Notification',
    String body = 'This is a test notification from FurQan',
  });

  /// Schedules test prayer notifications in quick succession.

  Future<void> sendTestPrayerNotificationsNow({bool isArabic = false});

  /// Schedules test prayer notifications one minute apart.

  Future<void> scheduleTestPrayerNotificationsEveryMinute({
    bool isArabic = false,
  });

  /// Shows all prayer notifications immediately for debugging.

  Future<void> showAllPrayerNotificationsNow({bool isArabic = false});

  /// Cancels every scheduled and displayed notification.

  Future<void> cancelAllNotifications();
}

/// Notification Service for FurQan app
/// Handles:
/// 1. Prayer time notifications (scheduled based on actual prayer times)
/// 2. Daily challenge reminders at 9am, 3pm, 9pm, and 3am
class NotificationService implements INotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // Note: _adhanService was used for legacy notification sounds, now handled by awesome_notifications

  // Notification channel IDs
  static const String _prayerChannelId = 'prayer_notifications';
  static const String _prePrayerChannelId = 'pre_prayer_notifications';
  static const String _challengeChannelId = 'challenge_reminders';
  static const String _khatmahChannelId = 'khatmah_reminders';
  static const String _azkarChannelId = 'azkar_reminders';
  static const String _prayerChannelVersion = 'v5';

  // Notification IDs
  static const int _fajrNotificationId = 1;
  static const int _dhuhrNotificationId = 2;
  static const int _asrNotificationId = 3;
  static const int _maghribNotificationId = 4;
  static const int _ishaNotificationId = 5;

  // Notification IDs for AT prayer time
  static const int _fajrAtTimeNotificationId = 11;
  static const int _dhuhrAtTimeNotificationId = 12;
  static const int _asrAtTimeNotificationId = 13;
  static const int _maghribAtTimeNotificationId = 14;
  static const int _ishaAtTimeNotificationId = 15;

  // Adhkar notification IDs (10 min after prayer)
  static const int _fajrAdhkarNotificationId = 21;
  static const int _dhuhrAdhkarNotificationId = 22;
  static const int _asrAdhkarNotificationId = 23;
  static const int _maghribAdhkarNotificationId = 24;
  static const int _ishaAdhkarNotificationId = 25;

  static const int _challenge9amId = 101;
  static const int _challenge6pmId = 102;
  static const int _challenge9pmId = 103;

  // Khatmah reminder IDs
  static const int _khatmah12pmId = 201;
  static const int _khatmah6pmId = 202;
  static const int _khatmahNotificationId =
      301; // For daily khatmah plan notification

  // SharedPreferences keys
  static const String _prayerNotificationsEnabledKey =
      'prayer_notifications_enabled';
  static const String _challengeRemindersEnabledKey =
      'challenge_reminders_enabled';
  static const String _khatmahRemindersEnabledKey = 'khatmah_reminders_enabled';

  // static const bool mockAdhanMode = true; // Disabled for production flow

  bool _isInitialized = false;
  final AdhanService _adhanService = AdhanService();

  /// Initialize the notification service
  /// Always re-initializes on hot restart to re-schedule mock adhan

  @override
  Future<void> initialize({bool force = false}) async {
    if (_isInitialized && !force) return;

    tz_data.initializeTimeZones();
    await _setLocalTimezone();

    // Initialize awesome_notifications
    await AwesomeNotifications().initialize(
      'resource://drawable/ic_notification',
      [
        // Pre-Prayer channel (silent, no vibration)
        NotificationChannel(
          channelKey: _prePrayerChannelId,
          channelName: 'Pre-Prayer Alerts',
          channelDescription: 'Alerts before prayer times',
          importance: NotificationImportance.Low,
          defaultColor: const Color(0xFF6366F1),
          ledColor: Colors.white,
          playSound: false,
          enableVibration: false,
        ),
        // Challenge channel (gentle single pulse)
        NotificationChannel(
          channelKey: _challengeChannelId,
          channelName: 'Daily Challenges',
          channelDescription: 'Reminders for daily challenges',
          importance: NotificationImportance.Default,
          defaultColor: const Color(0xFF6366F1),
          ledColor: Colors.white,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 200]),
        ),
        // Khatmah channel (gentle single pulse)
        NotificationChannel(
          channelKey: _khatmahChannelId,
          channelName: 'Khatmah Reminders',
          channelDescription: 'Daily reminders for your Khatmah plan',
          importance: NotificationImportance.Default,
          defaultColor: const Color(0xFF6366F1),
          ledColor: Colors.white,
          playSound: true,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 200]),
        ),
        // Azkar channel (gentle single pulse)
        NotificationChannel(
          channelKey: _azkarChannelId,
          channelName: 'Azkar Reminders',
          channelDescription: 'Scheduled reminders for Azkar',
          importance: NotificationImportance.Default,
          defaultColor: const Color(0xFF6366F1),
          ledColor: Colors.white,
          playSound: true,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 200]),
        ),
        // Download progress channel (silent, ongoing)
        NotificationChannel(
          channelKey: DownloadNotificationService.channelKey,
          channelName: 'Surah Downloads',
          channelDescription: 'Progress updates while downloading surah audio',
          importance: NotificationImportance.Low,
          defaultColor: const Color(0xFF10B981),
          ledColor: Colors.white,
          playSound: false,
          enableVibration: false,
        ),
      ],
      debug: true,
    );

    // Set notification action listeners
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onNotificationAction,
      onNotificationCreatedMethod: _onNotificationCreated,
      onNotificationDisplayedMethod: _onNotificationDisplayed,
      onDismissActionReceivedMethod: _onDismissAction,
    );

    _isInitialized = true;
    log('✅ NotificationService initialized with awesome_notifications');
  }

  /// Notification action handlers
  @pragma('vm:entry-point')
  static Future<void> _onNotificationAction(
    ReceivedAction receivedAction,
  ) async {
    log('📲 Notification Action: ${receivedAction.actionType}');

    // Handle stop_adhan action
    if (receivedAction.buttonKeyPressed == 'stop_adhan') {
      await AwesomeNotifications().dismiss(receivedAction.id!);
      log('🔇 Adhan stopped by user');
      return;
    }

    // Handle download cancel action
    if (receivedAction.buttonKeyPressed == 'cancel_download') {
      SurahDownloadService.instance.cancelBulkDownload();
      await DownloadNotificationService.instance.dismiss();
      log('🛑 Bulk download cancelled via notification');
      return;
    }

    if (receivedAction.buttonKeyPressed == 'cancel_single_download') {
      final state = SurahDownloadService.instance.singleState.value;
      if (state.surahNumber != null &&
          state.reciterId != null &&
          state.moshafId != null) {
        SurahDownloadService.instance.cancelDownload(
          surahNumber: state.surahNumber!,
          reciterId: state.reciterId!,
          moshafId: state.moshafId!,
        );
      }
      await DownloadNotificationService.instance.dismissSingle();
      log('🛑 Single download cancelled via notification');
      return;
    }

    // Store payload for navigation
    if (receivedAction.payload != null && receivedAction.payload!.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final payloadValue = receivedAction.payload!.values.first;
      if (payloadValue != null) {
        await prefs.setString('pending_notification_payload', payloadValue);
      }
      log('💾 Stored navigation payload: $payloadValue');
    }
  }

  @pragma('vm:entry-point')
  static Future<void> _onNotificationCreated(
    ReceivedNotification notification,
  ) async {
    log('🔔 Notification Created: ${notification.title}');
  }

  @pragma('vm:entry-point')
  static Future<void> _onNotificationDisplayed(
    ReceivedNotification notification,
  ) async {
    log('📱 Notification Displayed: ${notification.title}');
    if (notification.id == PrayerNotificationService.persistentNotificationId) {
      try {
        await PrayerNotificationService().refresh();
      } catch (e) {
        log('⚠️ Failed to chain next persistent prayer banner: $e');
      }
    }
  }

  @pragma('vm:entry-point')
  static Future<void> _onDismissAction(ReceivedAction receivedAction) async {
    log('❌ Notification Dismissed: ${receivedAction.id}');
  }

  // ============================================
  // MOCK ADHAN SCHEDULER
  // ============================================

  /// Trigger an instant Adhan notification (e.g. for testing or app open)

  @override
  Future<void> triggerInstantAdhan() async {
    log('🧪 Triggering Instant Adhan...');

    // Ensure we have a valid reciter
    final prefs = await SharedPreferences.getInstance();
    final adhanReciterId = await _getNormalizedAdhanReciterId(prefs);
    log("Selected adhan reciter: $adhanReciterId");
    final channelId =
        'prayer_notifications_${_prayerChannelVersion}_$adhanReciterId';

    final now = DateTime.now();
    log('🕒 Current Mock Time Basis: $now');

    const delay = 5; // Increased to 5s for reliability
    const name = 'Test Adhan';
    const key = 'fajr';

    // Exact time for triggering
    final triggerTime = now.add(const Duration(seconds: delay));

    log('🗓 Scheduling $name at $triggerTime (${delay}s from now)');

    final isArabic = prefs.getString('locale') == 'ar';
    final message = _getPrayerAtTimeMessage(key, isArabic);
    await _scheduleNotification(
      id: 2000 + delay,
      title: message['title']!,
      body: message['body']!,
      scheduledDate: triggerTime,
      channelId: channelId,
      payload: 'prayer_at_$key',
      prayerName: name,
      isAdhan: true,
      isArabic: isArabic,
      adhanReciterId: adhanReciterId,
    );

    log('✅ 🧪 Mock Adhan Scheduled ($delay s)');
  }

  /// Schedule daily Khatmah reminder at specific time (per-plan custom reminder)

  @override
  Future<void> scheduleKhatmahReminder(
    int hour,
    int minute, {
    bool isArabic = false,
  }) async {
    try {
      await cancelKhatmahReminder();

      // Detect locale if not provided
      if (!isArabic) {
        final prefs = await SharedPreferences.getInstance();
        isArabic = prefs.getString('locale') == 'ar';
      }

      // Get message with today's page range
      final message = await _getKhatmahReminderMessage(
        isArabic ? 'تذكير' : 'Reminder',
        isArabic,
      );

      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _scheduleNotification(
        id: _khatmahNotificationId,
        title: message['title']!,
        body: message['body']!,
        scheduledDate: scheduledDate,
        channelId: _khatmahChannelId,
        payload: message['payload'] ?? 'khatmah_reminder',
        prayerName: 'Khatmah Reminder',
        isArabic: isArabic,
      );
      log(
        'Scheduled Khatmah reminder for $hour:$minute (locale: ${isArabic ? "ar" : "en"})',
      );
    } catch (e) {
      log('Error scheduling Khatmah reminder: $e');
    }
  }

  /// Cancel Khatmah reminder

  @override
  Future<void> cancelKhatmahReminder() async {
    try {
      await AwesomeNotifications().cancel(_khatmahNotificationId);
      log('Cancelled Khatmah reminder');
    } catch (e) {
      log('Error cancelling Khatmah reminder: $e');
    }
  }

  /// Schedule Azkar reminder

  @override
  Future<void> scheduleAzkarReminder({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _scheduleNotification(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        channelId: _azkarChannelId,
        payload: payload,
        prayerName: 'Azkar Reminder',
      );
      log('Scheduled Azkar reminder ($id) for $hour:$minute');
    } catch (e) {
      log('Error scheduling Azkar reminder: $e');
    }
  }

  /// Cancel Azkar reminder

  @override
  Future<void> cancelAzkarReminder(int id) async {
    try {
      await AwesomeNotifications().cancel(id);
      log('Cancelled Azkar reminder ($id)');
    } catch (e) {
      log('Error cancelling Azkar reminder: $e');
    }
  }

  /// Set local timezone using flutter_timezone for accurate device timezone
  Future<void> _setLocalTimezone() async {
    try {
      // Get the actual device timezone name using flutter_timezone
      final String timezoneName = await FlutterTimezone.getLocalTimezone();
      log('🌍 Device timezone detected: $timezoneName');

      try {
        final location = tz.getLocation(timezoneName);
        tz.setLocalLocation(location);
        log('🌍 Timezone set to: $timezoneName');
        return;
      } catch (e) {
        log('⚠️ Could not load timezone $timezoneName: $e');
      }

      // Fallback: Use offset-based matching if exact timezone not found
      final now = DateTime.now();
      final offset = now.timeZoneOffset;
      final offsetHours = offset.inHours;
      final offsetMinutes = offset.inMinutes.remainder(60).abs();

      // Map of offsets (in hours) to a representative timezone
      final Map<int, String> offsetTimezones = {
        -12: 'Etc/GMT+12',
        -11: 'Pacific/Midway',
        -10: 'Pacific/Honolulu',
        -9: 'America/Anchorage',
        -8: 'America/Los_Angeles',
        -7: 'America/Denver',
        -6: 'America/Chicago',
        -5: 'America/New_York',
        -4: 'America/Halifax',
        -3: 'America/Sao_Paulo',
        -2: 'Atlantic/South_Georgia',
        -1: 'Atlantic/Azores',
        0: 'Europe/London',
        1: 'Europe/Paris',
        2: 'Africa/Cairo',
        3: 'Asia/Riyadh',
        4: 'Asia/Dubai',
        5: 'Asia/Karachi',
        6: 'Asia/Dhaka',
        7: 'Asia/Bangkok',
        8: 'Asia/Singapore',
        9: 'Asia/Tokyo',
        10: 'Australia/Sydney',
        11: 'Pacific/Guadalcanal',
        12: 'Pacific/Auckland',
        13: 'Pacific/Apia',
        14: 'Pacific/Kiritimati',
      };

      String? foundTimezone;

      // Handle half-hour offsets
      if (offsetMinutes == 30) {
        if (offsetHours == 3) {
          foundTimezone = 'Asia/Tehran';
        } else if (offsetHours == 4)
          // ignore: curly_braces_in_flow_control_structures
          foundTimezone = 'Asia/Kabul';
        else if (offsetHours == 5)
          // ignore: curly_braces_in_flow_control_structures
          foundTimezone = 'Asia/Kolkata';
        else if (offsetHours == 6)
          // ignore: curly_braces_in_flow_control_structures
          foundTimezone = 'Asia/Yangon';
        else if (offsetHours == 9)
          // ignore: curly_braces_in_flow_control_structures
          foundTimezone = 'Australia/Darwin';
      } else if (offsetMinutes == 45) {
        if (offsetHours == 5) {
          foundTimezone = 'Asia/Kathmandu';
        } else if (offsetHours == 8)
          // ignore: curly_braces_in_flow_control_structures
          foundTimezone = 'Australia/Eucla';
      } else {
        foundTimezone = offsetTimezones[offsetHours];
      }

      if (foundTimezone != null) {
        try {
          final location = tz.getLocation(foundTimezone);
          tz.setLocalLocation(location);
          log('🌍 Timezone set to fallback: $foundTimezone');
          return;
        } catch (e) {
          log('⚠️ Could not load fallback timezone $foundTimezone: $e');
        }
      }

      // Final Fallback to UTC
      tz.setLocalLocation(tz.getLocation('UTC'));
      log('⚠️ No matching timezone found. Defaulting to UTC.');
    } catch (e) {
      log('❌ Error setting timezone: $e');
      try {
        tz.setLocalLocation(tz.getLocation('UTC'));
      } catch (_) {}
    }
  }

  /// Get pending navigation payload and clear it

  @override
  String? consumeNavigationPayload() {
    // Not needed with awesome_notifications as payload is handled in action listener
    // Retrieve from SharedPreferences if stored
    return null;
  }

  /// Request notification permissions (mainly for iOS)

  @override
  Future<bool> requestPermissions() async {
    final isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      final granted = await AwesomeNotifications()
          .requestPermissionToSendNotifications(
            permissions: const [
              NotificationPermission.Alert,
              NotificationPermission.Sound,
              NotificationPermission.Badge,
              NotificationPermission.Vibration,
              NotificationPermission.PreciseAlarms,
            ],
          );
      return granted;
    }
    return true;
  }

  /// Check if the app has notification permission

  @override
  Future<bool> hasNotificationPermission() async {
    return await AwesomeNotifications().isNotificationAllowed();
  }

  // ============================================
  // PRAYER TIME NOTIFICATIONS
  // ============================================

  /// Schedule prayer time notifications for the day
  /// Call this method whenever you get new prayer times

  @override
  Future<void> schedulePrayerNotifications({
    required String fajr,
    required String dhuhr,
    required String asr,
    required String maghrib,
    required String isha,
    bool isArabic = false,
  }) async {
    // 🛑 INTERCEPT: If in mock mode, ignore production scheduling
    // if (mockAdhanMode) {
    //   log('⚠️ mocking enabled - ignoring production prayer schedule request');
    //   return;
    // }

    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_prayerNotificationsEnabledKey) ?? true;

    if (!enabled) {
      log('🔔 Prayer notifications disabled by user');
      return;
    }

    // Cancel existing prayer notifications
    await cancelPrayerNotifications();

    final now = DateTime.now();

    // Get selected adhan sound
    final adhanReciterId = await _getNormalizedAdhanReciterId(prefs);

    final channelId =
        'prayer_notifications_${_prayerChannelVersion}_$adhanReciterId';

    log('🔊 Using adhan reciter: $adhanReciterId for channel: $channelId');

    // Schedule each prayer notification (both 5 min before AND at prayer time)
    await _schedulePrayerNotification(
      idBefore: _fajrNotificationId,
      idAtTime: _fajrAtTimeNotificationId,
      prayerName: isArabic ? 'الفجر' : 'Fajr',
      prayerKey: 'fajr',
      timeString: fajr,
      now: now,
      isArabic: isArabic,
      channelId: channelId,
      adhanReciterId: adhanReciterId,
    );

    await _schedulePrayerNotification(
      idBefore: _dhuhrNotificationId,
      idAtTime: _dhuhrAtTimeNotificationId,
      prayerName: isArabic ? 'الظهر' : 'Dhuhr',
      prayerKey: 'dhuhr',
      timeString: dhuhr,
      now: now,
      isArabic: isArabic,
      channelId: channelId,
      adhanReciterId: adhanReciterId,
    );

    await _schedulePrayerNotification(
      idBefore: _asrNotificationId,
      idAtTime: _asrAtTimeNotificationId,
      prayerName: isArabic ? 'العصر' : 'Asr',
      prayerKey: 'asr',
      timeString: asr,
      now: now,
      isArabic: isArabic,
      channelId: channelId,
      adhanReciterId: adhanReciterId,
    );

    await _schedulePrayerNotification(
      idBefore: _maghribNotificationId,
      idAtTime: _maghribAtTimeNotificationId,
      prayerName: isArabic ? 'المغرب' : 'Maghrib',
      prayerKey: 'maghrib',
      timeString: maghrib,
      now: now,
      isArabic: isArabic,
      channelId: channelId,
      adhanReciterId: adhanReciterId,
    );

    await _schedulePrayerNotification(
      idBefore: _ishaNotificationId,
      idAtTime: _ishaAtTimeNotificationId,
      prayerName: isArabic ? 'العشاء' : 'Isha',
      prayerKey: 'isha',
      timeString: isha,
      now: now,
      isArabic: isArabic,
      channelId: channelId,
      adhanReciterId: adhanReciterId,
    );

    // Also schedule upcoming days offline so Adhan continues even if the user
    // does not open the app every day.
    await _scheduleUpcomingDaysOffline(
      prefs: prefs,
      now: now,
      isArabic: isArabic,
      channelId: channelId,
      adhanReciterId: adhanReciterId,
      startDayOffset: 1,
    );

    log('✅ Prayer notifications scheduled');
  }

  /// Schedules multi-day prayer notifications completely offline using saved
  /// coordinates (or Cairo fallback). Safe to call on startup and when the user
  /// changes the Adhan voice.
  Future<void> scheduleMultiDayPrayerNotifications({
    int days = PrayerNotificationPlanner.maxPlannedDays,
    bool? isArabic,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_prayerNotificationsEnabledKey) ?? true;
    if (!enabled) {
      log('🔔 Prayer notifications disabled by user');
      return;
    }

    await cancelPrayerNotifications();

    final now = DateTime.now();
    final arabic = isArabic ?? (prefs.getString('locale') == 'ar');
    final adhanReciterId = await _getNormalizedAdhanReciterId(prefs);
    final channelId =
        'prayer_notifications_${_prayerChannelVersion}_$adhanReciterId';

    await _scheduleUpcomingDaysOffline(
      prefs: prefs,
      now: now,
      isArabic: arabic,
      channelId: channelId,
      adhanReciterId: adhanReciterId,
      startDayOffset: 0,
      days: days,
    );

    log('✅ Multi-day offline prayer notifications scheduled ($days days)');
  }

  Future<void> _scheduleUpcomingDaysOffline({
    required SharedPreferences prefs,
    required DateTime now,
    required bool isArabic,
    required String channelId,
    required String adhanReciterId,
    required int startDayOffset,
    int days = PrayerNotificationPlanner.maxPlannedDays,
  }) async {
    try {
      final appPrefs = sl.isRegistered<Prefs>() ? sl<Prefs>() : null;
      final lat = appPrefs?.userLatitude ?? 30.0444;
      final lon = appPrefs?.userLongitude ?? 31.2357;
      final offlineService = OfflinePrayerTimesService(prefs);

      final dayInputs = <DailyPrayerScheduleInput>[];
      for (int d = startDayOffset; d < days; d++) {
        final date = DateTime(now.year, now.month, now.day).add(Duration(days: d));
        final times = offlineService.getPrayerTimes(
          latitude: lat,
          longitude: lon,
          date: date,
        );
        dayInputs.add(
          DailyPrayerScheduleInput(
            date: date,
            fajr: times.fajr,
            dhuhr: times.dhuhr,
            asr: times.asr,
            maghrib: times.maghrib,
            isha: times.isha,
          ),
        );
      }

      final alerts = PrayerNotificationPlanner.planPrayerAlerts(
        days: dayInputs,
        now: now,
      );

      for (final alert in alerts) {
        final prayerName = PrayerNotificationPlanner.localizedPrayerName(
          alert.prayerKey,
          isArabic,
        );
        switch (alert.kind) {
          case PrayerAlertKind.beforeFiveMin:
            final msg = _getPrayerBeforeMessage(alert.prayerKey, isArabic);
            await _scheduleNotification(
              id: alert.id,
              title: msg['title']!,
              body: msg['body']!,
              scheduledDate: alert.scheduledAt,
              channelId: _prePrayerChannelId,
              payload: 'prayer_before_${alert.prayerKey}',
              prayerName: '$prayerName (Before)',
              isAdhan: false,
              isArabic: isArabic,
            );
          case PrayerAlertKind.atTimeAdhan:
            final msg = _getPrayerAtTimeMessage(alert.prayerKey, isArabic);
            await _scheduleNotification(
              id: alert.id,
              title: msg['title']!,
              body: msg['body']!,
              scheduledDate: alert.scheduledAt,
              channelId: channelId,
              payload: 'prayer_at_${alert.prayerKey}',
              prayerName: '$prayerName (At time)',
              isAdhan: true,
              isArabic: isArabic,
              adhanReciterId: adhanReciterId,
            );
          case PrayerAlertKind.afterTenMinAdhkar:
            await _scheduleNotification(
              id: alert.id,
              title: isArabic
                  ? 'تذكير بأذكار ما بعد الصلاة'
                  : 'Post-Prayer Adhkar Reminder',
              body: isArabic
                  ? 'لا تنسَ أذكار ما بعد صلاة $prayerName - اضغط للوصول إلى الأذكار'
                  : 'Don\'t forget your post-$prayerName adhkar - Tap to view adhkar',
              scheduledDate: alert.scheduledAt,
              channelId: _prePrayerChannelId,
              payload: 'adhkar_25',
              prayerName: '$prayerName (Adhkar)',
              isArabic: isArabic,
            );
        }
      }
    } catch (e) {
      log('❌ Error scheduling upcoming offline prayer notifications: $e');
    }
  }

  /// Get the localized notification message for 5 MINUTES BEFORE prayer time
  Map<String, String> _getPrayerBeforeMessage(String prayerKey, bool isArabic) {
    final messages = {
      'fajr': {
        'ar_title': 'صلاة الفجر قريبة',
        'ar_body': 'باقي ٥ دقائق على الأذان، جهّز نفسك للصلاة وابدأ يومك بنور',
        'en_title': 'Fajr is Near',
        'en_body':
            '5 minutes until Fajr. Prepare yourself and start your day with light.',
      },
      'dhuhr': {
        'ar_title': 'صلاة الظهر قريبة',
        'ar_body': 'باقي ٥ دقائق على الأذان، خذ استراحة وارجع لربك',
        'en_title': 'Dhuhr is Near',
        'en_body':
            '5 minutes until Dhuhr. Take a break and return to your Lord.',
      },
      'asr': {
        'ar_title': 'صلاة العصر قريبة',
        'ar_body': 'باقي ٥ دقائق على الأذان، لا تترك صلاة العصر',
        'en_title': 'Asr is Near',
        'en_body': "5 minutes until Asr. Don't let it pass you by.",
      },
      'maghrib': {
        'ar_title': 'صلاة المغرب قريبة',
        'ar_body': 'باقي ٥ دقائق على الأذان، الشمس تغرب والرحمة تنزل',
        'en_title': 'Maghrib is Near',
        'en_body': '5 minutes until Maghrib. The sun sets and mercy descends.',
      },
      'isha': {
        'ar_title': 'صلاة العشاء قريبة',
        'ar_body': 'باقي ٥ دقائق على الأذان، اختم يومك بالصلاة وتوكل على الله',
        'en_title': 'Isha is Near',
        'en_body':
            '5 minutes until Isha. End your day with prayer and trust in Allah.',
      },
    };

    final prayerMessages =
        messages[prayerKey.toLowerCase()] ??
        {
          'ar_title': 'الصلاة قريبة',
          'ar_body': 'باقي ٥ دقائق على الصلاة',
          'en_title': 'Prayer is Near',
          'en_body': '5 minutes until prayer time.',
        };

    return {
      'title': isArabic
          ? prayerMessages['ar_title']!
          : prayerMessages['en_title']!,
      'body': isArabic
          ? prayerMessages['ar_body']!
          : prayerMessages['en_body']!,
    };
  }

  /// Get the localized notification message for AT prayer time
  Map<String, String> _getPrayerAtTimeMessage(String prayerKey, bool isArabic) {
    final messages = {
      'fajr': {
        'ar_title': 'حان وقت صلاة الفجر',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح',
        'en_title': 'Fajr Prayer Time',
        'en_body':
            'Allahu Akbar! It\'s time for Fajr prayer. Come to prayer, come to success.',
      },
      'dhuhr': {
        'ar_title': 'حان وقت صلاة الظهر',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح',
        'en_title': 'Dhuhr Prayer Time',
        'en_body':
            'Allahu Akbar! It\'s time for Dhuhr prayer. Come to prayer, come to success.',
      },
      'asr': {
        'ar_title': 'حان وقت صلاة العصر',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح',
        'en_title': 'Asr Prayer Time',
        'en_body':
            'Allahu Akbar! It\'s time for Asr prayer. Come to prayer, come to success.',
      },
      'maghrib': {
        'ar_title': 'حان وقت صلاة المغرب',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح',
        'en_title': 'Maghrib Prayer Time',
        'en_body':
            'Allahu Akbar! It\'s time for Maghrib prayer. Come to prayer, come to success.',
      },
      'isha': {
        'ar_title': 'حان وقت صلاة العشاء',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح',
        'en_title': 'Isha Prayer Time',
        'en_body':
            'Allahu Akbar! It\'s time for Isha prayer. Come to prayer, come to success.',
      },
    };

    final prayerMessages =
        messages[prayerKey.toLowerCase()] ??
        {
          'ar_title': 'حان وقت الصلاة',
          'ar_body': 'الله أكبر! حيّ على الصلاة',
          'en_title': 'Prayer Time',
          'en_body': 'Allahu Akbar! It\'s time for prayer.',
        };

    return {
      'title': isArabic
          ? prayerMessages['ar_title']!
          : prayerMessages['en_title']!,
      'body': isArabic
          ? prayerMessages['ar_body']!
          : prayerMessages['en_body']!,
    };
  }

  /// Legacy method for compatibility - returns "before" message
  Map<String, String> _getPrayerNotificationMessage(
    String prayerKey,
    bool isArabic,
  ) {
    return _getPrayerBeforeMessage(prayerKey, isArabic);
  }

  /// Schedule prayer notifications (5 minutes before AND at prayer time)
  Future<void> _schedulePrayerNotification({
    required int idBefore,
    required int idAtTime,
    required String prayerName,
    required String prayerKey,
    required String timeString,
    required DateTime now,
    required bool isArabic,
    required String channelId,
    required String adhanReciterId,
    DateTime? exactTime, // ⚡ Optional exact time for testing
  }) async {
    try {
      DateTime prayerTime;

      if (exactTime != null) {
        // Use exact time if provided (Mock Mode)
        prayerTime = exactTime;
      } else {
        // Parse time string (e.g., "05:30")
        final cleanTime = timeString.split(' ')[0];
        final parts = cleanTime.split(':');
        if (parts.length < 2) return;

        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour == null || minute == null) return;

        // Calculate actual prayer time in local timezone
        prayerTime = DateTime(now.year, now.month, now.day, hour, minute);
      }

      // Log current status for Requirement 1 & 2
      log('--- Scheduling $prayerName ---');
      log('Current Device Time: ${now.toString()} (TZ: ${now.timeZoneName})');
      log('Calculated Prayer Time: ${prayerTime.toString()}');

      // Schedule notification 5 minutes BEFORE prayer time
      // For mock mode, this will result in a time in the past (now + 10s - 5m)
      // which is fine, zonedSchedule handles past times by ignoring or scheduling next day.
      // But we just want the Adhan (At Time) for testing.
      var beforeTime = prayerTime.subtract(const Duration(minutes: 5));
      if (beforeTime.isBefore(now) && exactTime == null) {
        // Only rolling over to next day for production, not mock
        // Mock times are short-lived.
        beforeTime = beforeTime.add(const Duration(days: 1));
      }

      final beforeDiff = beforeTime.difference(now).inMinutes;
      log('Scheduled (5m before) Time: $beforeTime');
      log('Time Difference: $beforeDiff minutes');
      log('Is in Future: ${beforeTime.isAfter(now)}');

      final beforeMessage = _getPrayerBeforeMessage(prayerKey, isArabic);
      if (beforeTime.isAfter(now)) {
        await _scheduleNotification(
          id: idBefore,
          title: beforeMessage['title']!,
          body: beforeMessage['body']!,
          scheduledDate: beforeTime,
          channelId: _prePrayerChannelId, // Always silent
          payload: 'prayer_before_$prayerKey',
          prayerName: '$prayerName (Before)',
          isAdhan: false,
          isArabic: isArabic,
        );
      }

      // Schedule notification AT prayer time
      var atTime = prayerTime;
      if (atTime.isBefore(now) && exactTime == null) {
        atTime = atTime.add(const Duration(days: 1));
      }

      final atDiff = atTime.difference(now).inSeconds;
      log('Scheduled (At time) Time: $atTime');
      log('Time Difference: $atDiff seconds');

      final atTimeMessage = _getPrayerAtTimeMessage(prayerKey, isArabic);
      await _scheduleNotification(
        id: idAtTime,
        title: atTimeMessage['title']!,
        body: atTimeMessage['body']!,
        scheduledDate: atTime,
        channelId: channelId, // Use the dynamic channel ID
        payload: 'prayer_at_$prayerKey',
        prayerName: '$prayerName (At time)',
        isAdhan: true, // This enables full screen intent & sound
        isArabic: isArabic,
        adhanReciterId: adhanReciterId,
      );

      // Schedule adhkar notification 10 minutes AFTER prayer time
      await _scheduleAdhkarNotification(
        prayerName: prayerName,
        prayerKey: prayerKey,
        prayerTime: atTime,
        isArabic: isArabic,
      );

      log('------------------------------');
    } catch (e) {
      log('❌ Error scheduling $prayerName notifications: $e');
    }
  }

  /// Schedule adhkar notification 10 minutes after prayer time
  Future<void> _scheduleAdhkarNotification({
    required String prayerName,
    required String prayerKey,
    required DateTime prayerTime,
    required bool isArabic,
  }) async {
    try {
      // Determine the notification ID based on prayer
      int adhkarId;
      switch (prayerKey.toLowerCase()) {
        case 'fajr':
          adhkarId = _fajrAdhkarNotificationId;
          break;
        case 'dhuhr':
          adhkarId = _dhuhrAdhkarNotificationId;
          break;
        case 'asr':
          adhkarId = _asrAdhkarNotificationId;
          break;
        case 'maghrib':
          adhkarId = _maghribAdhkarNotificationId;
          break;
        case 'isha':
          adhkarId = _ishaAdhkarNotificationId;
          break;
        default:
          log('Unknown prayer key: $prayerKey');
          return;
      }

      // Schedule notification 10 minutes AFTER prayer time
      final adhkarTime = prayerTime.add(const Duration(minutes: 10));

      final title = isArabic
          ? 'تذكير بأذكار ما بعد الصلاة'
          : 'Post-Prayer Adhkar Reminder';

      final body = isArabic
          ? 'لا تنسَ أذكار ما بعد صلاة $prayerName - اضغط للوصول إلى الأذكار'
          : 'Don\'t forget your post-$prayerName adhkar - Tap to view adhkar';

      await _scheduleNotification(
        id: adhkarId,
        title: title,
        body: body,
        scheduledDate: adhkarTime,
        channelId: _prePrayerChannelId,
        payload:
            'adhkar_25', // Adhkar ID 25: "What to say after completing the prayer"
        prayerName: '$prayerName (Adhkar)',
        isArabic: isArabic,
      );

      log('✅ Adhkar reminder scheduled for $prayerName at $adhkarTime');
    } catch (e) {
      log('❌ Error scheduling adhkar notification for $prayerName: $e');
    }
  }

  /// Cancel all prayer notifications (both before and at-time)
  /// Set [logAsCancelled] to true only when user explicitly disables notifications

  @override
  Future<void> cancelPrayerNotifications({bool logAsCancelled = false}) async {
    // Cancel all prayer notification IDs
    await AwesomeNotifications().cancel(_fajrNotificationId);
    await AwesomeNotifications().cancel(_dhuhrNotificationId);
    await AwesomeNotifications().cancel(_asrNotificationId);
    await AwesomeNotifications().cancel(_maghribNotificationId);
    await AwesomeNotifications().cancel(_ishaNotificationId);
    // Cancel at-time notifications
    await AwesomeNotifications().cancel(_fajrAtTimeNotificationId);
    await AwesomeNotifications().cancel(_dhuhrAtTimeNotificationId);
    await AwesomeNotifications().cancel(_asrAtTimeNotificationId);
    await AwesomeNotifications().cancel(_maghribAtTimeNotificationId);
    await AwesomeNotifications().cancel(_ishaAtTimeNotificationId);
    // Cancel adhkar notifications
    await AwesomeNotifications().cancel(_fajrAdhkarNotificationId);
    await AwesomeNotifications().cancel(_dhuhrAdhkarNotificationId);
    await AwesomeNotifications().cancel(_asrAdhkarNotificationId);
    await AwesomeNotifications().cancel(_maghribAdhkarNotificationId);
    await AwesomeNotifications().cancel(_ishaAdhkarNotificationId);
    // Cancel all multi-day scheduled prayer notifications
    for (final id in PrayerNotificationPlanner.allScheduledPrayerIds()) {
      await AwesomeNotifications().cancel(id);
    }
    if (logAsCancelled) {
      log('🔕 Prayer notifications cancelled (disabled by user)');
    }
  }

  /// Enable/disable prayer notifications

  @override
  Future<void> setPrayerNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prayerNotificationsEnabledKey, enabled);

    if (!enabled) {
      await cancelPrayerNotifications(logAsCancelled: true);
    }
  }

  /// Check if prayer notifications are enabled

  @override
  Future<bool> arePrayerNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prayerNotificationsEnabledKey) ?? true;
  }

  // ============================================
  // DAILY CHALLENGE REMINDERS
  // ============================================

  /// Schedule daily challenge reminder notifications at 9am, 6pm, and 9pm

  @override
  Future<void> scheduleDailyChallengeReminders({bool isArabic = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_challengeRemindersEnabledKey) ?? true;

    if (!enabled) {
      log('🔔  Challenge reminders disabled by user');
      return;
    }

    // Cancel existing challenge reminders
    await cancelChallengeReminders();

    // Get random challenges for variety
    final challenges = _getRandomChallenges(3);

    // Schedule at 9:00 AM - Morning motivation
    await _scheduleDailyChallengeReminder(
      id: _challenge9amId,
      hour: 9,
      minute: 0,
      challenge: challenges[0],
      isArabic: isArabic,
      timeOfDay: isArabic ? 'الصباح' : 'Morning',
    );

    // Schedule at 6:00 PM - Evening check-in
    await _scheduleDailyChallengeReminder(
      id: _challenge6pmId,
      hour: 18,
      minute: 0,
      challenge: challenges[1],
      isArabic: isArabic,
      timeOfDay: isArabic ? 'المساء' : 'Evening',
    );

    // Schedule at 9:00 PM - Night reminder
    await _scheduleDailyChallengeReminder(
      id: _challenge9pmId,
      hour: 21,
      minute: 0,
      challenge: challenges[2],
      isArabic: isArabic,
      timeOfDay: isArabic ? 'الليل' : 'Night',
    );

    log('✅ Daily challenge reminders scheduled (9am, 6pm, 9pm)');
  }

  /// Schedule a single daily challenge reminder
  Future<void> _scheduleDailyChallengeReminder({
    required int id,
    required int hour,
    required int minute,
    required Map<String, dynamic> challenge,
    required bool isArabic,
    required String timeOfDay,
  }) async {
    try {
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      // If time has passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final challengeTitle = isArabic
          ? (challenge['title_ar'] ?? challenge['title'])
          : challenge['title'];
      final iconName = challenge['icon'] ?? 'check';

      final title = isArabic
          ? 'تذكير تحدي $timeOfDay'
          : '$timeOfDay Challenge Reminder';

      final body = isArabic
          ? 'لا تنسَ: $challengeTitle - افتح التطبيق لإكمال تحدياتك اليومية!'
          : 'Don\'t forget: $challengeTitle - Open the app to complete your daily challenges!';

      // Get challenge icon as large icon bitmap
      String? largeIconPath;
      try {
        largeIconPath = await _createIconBitmapFile(iconName);
      } catch (e) {
        log('⚠️ Could not create icon bitmap: $e');
      }

      await _scheduleChallengeNotification(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        payload: 'challenge_${challenge['id']}',
        largeIconPath: largeIconPath,
      );

      log(
        '📅 Scheduled challenge reminder for $hour:${minute.toString().padLeft(2, '0')}',
      );
    } catch (e) {
      log('❌ Error scheduling challenge reminder: $e');
    }
  }

  /// Create a bitmap file from icon name for large notification icon
  Future<String?> _createIconBitmapFile(String iconName) async {
    try {
      // Get the challenge icon
      final challengeIcon = getChallengeIcon(iconName);

      // Create a custom painter to draw the icon with background
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const size = Size(192, 192); // Notification large icon size

      // Draw background circle
      final bgPaint = Paint()
        ..color = challengeIcon.color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2,
        bgPaint,
      );

      // Draw icon in white
      final textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text: String.fromCharCode(challengeIcon.icon.codePoint),
        style: TextStyle(
          fontSize: 96,
          fontFamily: challengeIcon.icon.fontFamily,
          package: challengeIcon.icon.fontPackage,
          color: Colors.white,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (size.width - textPainter.width) / 2,
          (size.height - textPainter.height) / 2,
        ),
      );

      // Convert to image
      final picture = recorder.endRecording();
      final img = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      final buffer = byteData!.buffer.asUint8List();

      // Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/challenge_icon_$iconName.png');
      await file.writeAsBytes(buffer);

      return file.path;
    } catch (e) {
      log('❌ Error creating icon bitmap: $e');
      return null;
    }
  }

  /// Schedule a challenge notification with custom icon
  Future<void> _scheduleChallengeNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String payload,
    String? largeIconPath,
  }) async {
    await _scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      channelId: _challengeChannelId,
      payload: payload,
      prayerName: 'Challenge Reminder',
    );
  }

  /// Get random challenges for notifications
  List<Map<String, dynamic>> _getRandomChallenges(int count) {
    final random = math.Random();
    final shuffled = List<Map<String, dynamic>>.from(kDailyChallengesTemplates)
      ..shuffle(random);
    return shuffled.take(count).toList();
  }

  /// Cancel all challenge reminder notifications
  /// Set [logAsCancelled] to true only when user explicitly disables notifications

  @override
  Future<void> cancelChallengeReminders({bool logAsCancelled = false}) async {
    await AwesomeNotifications().cancel(_challenge9amId);
    await AwesomeNotifications().cancel(_challenge6pmId);
    await AwesomeNotifications().cancel(_challenge9pmId);
    if (logAsCancelled) {
      log('🔕 Challenge reminders cancelled (disabled by user)');
    }
  }

  /// Enable/disable challenge reminders

  @override
  Future<void> setChallengeRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_challengeRemindersEnabledKey, enabled);

    if (!enabled) {
      await cancelChallengeReminders(logAsCancelled: true);
    }
  }

  /// Check if challenge reminders are enabled

  @override
  Future<bool> areChallengeRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_challengeRemindersEnabledKey) ?? true;
  }

  // ============================================
  // KHATMAH REMINDERS
  // ============================================

  /// Schedule daily khatmah reminder notifications at 12pm and 6pm

  @override
  Future<void> scheduleKhatmahReminders({bool isArabic = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_khatmahRemindersEnabledKey) ?? true;

    if (!enabled) {
      log('🔔 Khatmah reminders disabled by user');
      return;
    }

    // Cancel existing khatmah reminders
    await cancelKhatmahReminders();

    // Schedule at 12:00 PM - Midday reminder
    await _scheduleKhatmahReminder(
      id: _khatmah12pmId,
      hour: 12,
      minute: 0,
      isArabic: isArabic,
      timeOfDay: isArabic ? 'الظهيرة' : 'Midday',
    );

    // Schedule at 6:00 PM - Evening reminder
    await _scheduleKhatmahReminder(
      id: _khatmah6pmId,
      hour: 18,
      minute: 0,
      isArabic: isArabic,
      timeOfDay: isArabic ? 'المساء' : 'Evening',
    );

    log('✅ Khatmah reminders scheduled (12pm, 6pm)');
  }

  /// Get khatmah reminder message with today's pages
  Future<Map<String, String>> _getKhatmahReminderMessage(
    String timeOfDay,
    bool isArabic,
  ) async {
    // Try to load active khatmah plan
    try {
      final prefs = await SharedPreferences.getInstance();
      final khatmahJson = prefs.getString('khatmah_plan');

      if (khatmahJson != null) {
        final decoded = jsonDecode(khatmahJson) as Map<String, dynamic>;
        final startPage = decoded['startPage'] as int? ?? 1;
        final currentDay = decoded['currentDay'] as int? ?? 1;
        final pagesPerDay = decoded['pagesPerDay'] as int? ?? 10;
        final completedRaw = decoded['completed'];
        final completed = completedRaw is bool
            ? completedRaw
            : (completedRaw is int
                  ? completedRaw != 0
                  : (completedRaw is double ? completedRaw != 0.0 : false));

        if (completed) {
          // Plan is completed, skip khatmah-specific message
        } else {
          // Calculate today's page range
          final todayStart = (startPage + (currentDay - 1) * pagesPerDay).clamp(
            1,
            604,
          );
          final todayEnd = (todayStart + pagesPerDay - 1).clamp(1, 604);

          return {
            'title': isArabic ? 'وقت الختمة' : 'Khatmah Time',
            'body': isArabic
                ? 'وردك اليوم: صفحة $todayStart إلى $todayEnd ($pagesPerDay صفحات)'
                : 'Today\'s wird: pages $todayStart-$todayEnd ($pagesPerDay pages)',
            'payload': 'khatmah_$todayStart:$todayEnd',
          };
        }
      }
    } catch (e) {
      log('⚠️ Could not load khatmah plan: $e');
    }

    // Fallback to generic reading message
    final messages = [
      {
        'ar_title': 'وقت القراءة',
        'ar_body': 'خذ لحظة لقراءة القرآن الكريم، فإنه نور لقلبك وشفاء لروحك',
        'en_title': 'Reading Time',
        'en_body':
            'Take a moment to read the Holy Quran. It is light for your heart and healing for your soul',
      },
      {
        'ar_title': 'لا تنسَ وردك اليومي',
        'ar_body': 'اقرأ ولو آية واحدة، فخير الأعمال أدومها وإن قل',
        'en_title': 'Don\'t Forget Your Daily Portion',
        'en_body':
            'Read even one verse. The best deeds are those done consistently, even if small',
      },
      {
        'ar_title': 'القرآن ينتظرك',
        'ar_body': 'افتح المصحف واقرأ، فالقرآن يشفع لصاحبه يوم القيامة',
        'en_title': 'The Quran Awaits You',
        'en_body':
            'Open the Mushaf and read. The Quran will intercede for its companion on the Day of Judgment',
      },
    ];

    final random = math.Random();
    final message = messages[random.nextInt(messages.length)];

    return {
      'title': isArabic ? message['ar_title']! : message['en_title']!,
      'body': isArabic ? message['ar_body']! : message['en_body']!,
      'payload': 'khatmah_reminder',
    };
  }

  /// Schedule a single khatmah reminder
  Future<void> _scheduleKhatmahReminder({
    required int id,
    required int hour,
    required int minute,
    required bool isArabic,
    required String timeOfDay,
  }) async {
    try {
      final message = await _getKhatmahReminderMessage(timeOfDay, isArabic);

      await _scheduleDailyRepeatingNotification(
        id: id,
        title: message['title']!,
        body: message['body']!,
        hour: hour,
        minute: minute,
        channelId: _khatmahChannelId,
        payload: message['payload'] ?? 'khatmah_reminder_$timeOfDay',
      );

      log(
        '📅 Scheduled khatmah reminder for $hour:${minute.toString().padLeft(2, '0')}',
      );
    } catch (e) {
      log('❌ Error scheduling khatmah reminder: $e');
    }
  }

  /// Cancel all khatmah reminder notifications
  /// Set [logAsCancelled] to true only when user explicitly disables notifications

  @override
  Future<void> cancelKhatmahReminders({bool logAsCancelled = false}) async {
    await AwesomeNotifications().cancel(_khatmah12pmId);
    await AwesomeNotifications().cancel(_khatmah6pmId);
    if (logAsCancelled) {
      log('🔕 Khatmah reminders cancelled (disabled by user)');
    }
  }

  /// Enable/disable khatmah reminders

  @override
  Future<void> setKhatmahRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_khatmahRemindersEnabledKey, enabled);

    if (!enabled) {
      await cancelKhatmahReminders(logAsCancelled: true);
    }
  }

  /// Check if khatmah reminders are enabled

  @override
  Future<bool> areKhatmahRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_khatmahRemindersEnabledKey) ?? true;
  }

  // ============================================
  // HELPER METHODS
  // ============================================

  // ============================================
  // HELPER METHODS
  // ============================================

  /// Schedule a one-time notification
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String channelId,
    String? payload,
    String? prayerName,
    bool isAdhan = false,
    bool isArabic = false,
    String? adhanReciterId,
  }) async {
    // Get adhan sound path if this is an adhan notification
    String? soundSource;
    if (isAdhan && adhanReciterId != null) {
      soundSource = _getAdhanSoundPath(adhanReciterId);
      log('🔊 Using adhan sound: $soundSource');
    }

    final scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);
    final nowTZ = tz.TZDateTime.now(tz.local);

    log('🔔 Scheduling ${prayerName ?? 'Notification'}');
    log('   ID: $id');
    log('   Scheduled: $scheduledTZ');
    log('   Current: $nowTZ');
    log('   Sound: ${soundSource ?? 'default'}');

    if (scheduledTZ.isBefore(nowTZ)) {
      log('   ⚠️ WARNING: Scheduled time is in the PAST!');
    }

    // Create / update dynamic adhan channel with the correct sound.
    // NOTE: channelId already contains the reciterId suffix
    // (e.g. 'prayer_notifications_v2_mishari'), so we use it directly
    // rather than appending again.
    if (isAdhan && adhanReciterId != null) {
      await AwesomeNotifications().setChannel(
        NotificationChannel(
          channelKey: channelId, // use as-is, no double-suffix
          channelName: 'Prayer Times ($adhanReciterId)',
          channelDescription: 'Adhan notification for prayer times',
          importance: NotificationImportance.Max,
          defaultColor: const Color(0xFF059669),
          ledColor: Colors.white,
          playSound: true,
          soundSource: soundSource,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 300]),
          enableLights: true,
          locked: false,
          criticalAlerts: false,
          defaultRingtoneType: DefaultRingtoneType.Notification,
        ),
      );

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: channelId,
          title: title,
          body: body,
          payload: payload != null ? {'route': payload} : null,
          category: NotificationCategory.Reminder,
          notificationLayout: NotificationLayout.Default,
          customSound: soundSource,
          autoDismissible: true,
          locked: false,
          fullScreenIntent: false,
          wakeUpScreen: true,
          criticalAlert: false,
          backgroundColor: const Color(0xFF059669),
          color: const Color(0xFFFFFFFF),
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'stop_adhan',
            label: isArabic ? 'إيقاف الأذان' : 'Stop Adhan',
            autoDismissible: true,
            actionType: ActionType.DismissAction,
          ),
        ],
        schedule: NotificationCalendar.fromDate(
          date: scheduledDate,
          preciseAlarm: true,
          allowWhileIdle: true,
        ),
      );
    } else {
      // Regular notification (non-adhan)
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: channelId,
          title: title,
          body: body,
          payload: payload != null ? {'route': payload} : null,
          category: NotificationCategory.Reminder,
          notificationLayout: NotificationLayout.Default,
          wakeUpScreen: false,
        ),
        schedule: NotificationCalendar.fromDate(
          date: scheduledDate,
          preciseAlarm: true,
          allowWhileIdle: true,
        ),
      );
    }

    log('   ✅ Notification scheduled successfully');
  }

  /// Get the resource path for adhan sound
  String _getAdhanSoundPath(String adhanReciterId) {
    // awesome_notifications uses resource:// prefix for Android raw resources
    return 'resource://raw/$adhanReciterId';
  }

  Future<String> _getNormalizedAdhanReciterId(SharedPreferences prefs) async {
    final storedId = prefs.getString('selected_adhan_reciter');
    final normalizedId = _adhanService.normalizeReciterId(storedId);

    if (storedId != normalizedId) {
      await prefs.setString('selected_adhan_reciter', normalizedId);
      log('🔧 Normalized legacy adhan reciter ID: $storedId -> $normalizedId');
    }

    return normalizedId;
  }

  /// DEBUG: Schedule a single prayer notification for now + 2 minutes
  /// Requirement 4

  @override
  Future<void> scheduleDebugPrayerNotification() async {
    log('🧪 DEBUG: Scheduling near-time prayer notification (now + 2 min)...');

    final now = DateTime.now();
    final scheduledTime = now.add(const Duration(minutes: 2));

    await _scheduleNotification(
      id: 888,
      title: 'DEBUG Prayer Reminder',
      body: 'This is a scheduled prayer notification for testing (2 min test).',
      scheduledDate: scheduledTime,
      channelId: _prayerChannelId,
      payload: 'debug_prayer_test',
      prayerName: 'DEBUG TEST',
    );

    log('✅ DEBUG notification scheduled successfully.');
  }

  /// Schedule a daily repeating notification
  Future<void> _scheduleDailyRepeatingNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    String? payload,
  }) async {
    // Calculate next occurrence
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      channelId: channelId,
      payload: payload,
      prayerName: 'Daily Reminder',
    );
  }

  /// Show an immediate notification (for testing)

  @override
  Future<void> showTestNotification({
    String title = 'Test Notification',
    String body = 'This is a test notification from FurQan',
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 999,
        channelKey: _challengeChannelId,
        title: title,
        body: body,
        category: NotificationCategory.Message,
        notificationLayout: NotificationLayout.Default,
      ),
    );
    log('🔔 Immediate test notification sent');
  }

  /// Send immediate prayer notifications for testing
  /// This sends all 5 prayer notifications right now, spaced 10 seconds apart

  @override
  Future<void> sendTestPrayerNotificationsNow({bool isArabic = false}) async {
    log('🧪 Sending test prayer notifications NOW...');

    final prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
    final prayerNames = isArabic
        ? ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء']
        : ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

    for (int i = 0; i < prayers.length; i++) {
      final message = _getPrayerNotificationMessage(prayers[i], isArabic);

      // Schedule each notification 10 seconds apart starting now
      final scheduledTime = DateTime.now().add(
        Duration(seconds: 10 + (i * 15)),
      );

      await _scheduleNotification(
        id: 900 + i, // Use different IDs for test
        title: message['title']!,
        body: message['body']!,
        scheduledDate: scheduledTime,
        channelId: _prayerChannelId,
        payload: 'test_prayer_${prayers[i]}',
      );

      log(
        '📅 Test ${prayerNames[i]} notification scheduled for $scheduledTime',
      );
    }

    log('✅ All test prayer notifications scheduled (10 sec apart)');
  }

  /// Schedule prayer notifications every minute for testing
  /// Each prayer will fire 1 minute apart

  @override
  Future<void> scheduleTestPrayerNotificationsEveryMinute({
    bool isArabic = false,
  }) async {
    log('🧪 Scheduling prayer notifications every minute for testing...');

    // Cancel existing test notifications first
    for (int i = 0; i < 5; i++) {
      await AwesomeNotifications().cancel(800 + i);
    }

    final prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
    final prayerNames = isArabic
        ? ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء']
        : ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

    final now = DateTime.now();

    for (int i = 0; i < prayers.length; i++) {
      final message = _getPrayerNotificationMessage(prayers[i], isArabic);

      // Schedule each notification 1 minute apart
      final scheduledTime = now.add(Duration(minutes: i + 1));

      await _scheduleNotification(
        id: 800 + i, // Use different IDs for minute test
        title: 'TEST: ${message['title']!}',
        body: message['body']!,
        scheduledDate: scheduledTime,
        channelId: _prayerChannelId,
        payload: 'test_minute_${prayers[i]}',
      );

      log(
        '📅 Test ${prayerNames[i]} notification scheduled for $scheduledTime (in ${i + 1} min)',
      );
    }

    log(
      '✅ Test prayer notifications scheduled (1 min apart): ${now.add(const Duration(minutes: 1))} to ${now.add(const Duration(minutes: 5))}',
    );
  }

  /// Show immediate notification for each prayer (for debugging)

  @override
  Future<void> showAllPrayerNotificationsNow({bool isArabic = false}) async {
    log('🧪 Showing all prayer notifications NOW...');

    final prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

    for (int i = 0; i < prayers.length; i++) {
      final message = _getPrayerNotificationMessage(prayers[i], isArabic);

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: 700 + i,
          channelKey: _challengeChannelId,
          title: message['title']!,
          body: message['body']!,
          category: NotificationCategory.Reminder,
          notificationLayout: NotificationLayout.Default,
        ),
      );

      log('🔔 Sent immediate ${prayers[i]} notification');

      // Small delay between notifications
      await Future.delayed(const Duration(milliseconds: 500));
    }

    log('✅ All prayer notifications sent immediately');
  }

  /// Cancel all notifications

  @override
  Future<void> cancelAllNotifications() async {
    await AwesomeNotifications().cancelAll();
  }

  // ============================================
  // INSTANT TEST NOTIFICATIONS
  // ============================================

  /// Fire an immediate azkar test notification (no schedule).
  Future<void> testAzkarNotification({bool isArabic = false}) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 9001,
        channelKey: _azkarChannelId,
        title: isArabic ? 'اختبار تنبيه الأذكار' : 'Azkar Notification Test',
        body: isArabic
            ? 'هذا عرض توضيحي لتنبيهات الأذكار — صوت؟ اهتزاز؟'
            : 'This is how your Azkar reminder looks — sound & vibration test.',
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
      ),
    );
    log('🔔 Instant Azkar test notification sent');
  }

  /// Fire an immediate khatmah test notification (no schedule).
  Future<void> testKhatmahNotification({bool isArabic = false}) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 9002,
        channelKey: _khatmahChannelId,
        title: isArabic ? 'اختبار تنبيه الختمة' : 'Khatmah Notification Test',
        body: isArabic
            ? 'هذا عرض توضيحي لتذكيرات الختمة — صوت؟ اهتزاز؟'
            : 'This is how your Khatmah reminder looks — sound & vibration test.',
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
      ),
    );
    log('🔔 Instant Khatmah test notification sent');
  }

  /// Fire an immediate wird/reading test notification (no schedule).
  Future<void> testWirdNotification({bool isArabic = false}) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 9003,
        channelKey: _khatmahChannelId,
        title: isArabic ? 'اختبار تنبيه الورد' : 'Wird Reminder Test',
        body: isArabic
            ? 'هذا عرض توضيحي لتذكيرات الورد اليومي — صوت؟ اهتزاز؟'
            : 'This is how your daily wird reminder looks — sound & vibration test.',
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
      ),
    );
    log('🔔 Instant Wird test notification sent');
  }

  /// Fire an immediate challenge test notification (no schedule).
  Future<void> testChallengeNotification({bool isArabic = false}) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 9004,
        channelKey: _challengeChannelId,
        title: isArabic ? 'اختبار تنبيه التحدى' : 'Daily Challenge Test',
        body: isArabic
            ? 'هذا عرض توضيحي لتذكيرات التحديات — صوت؟ اهتزاز؟'
            : 'This is how your daily challenge reminder looks — sound & vibration test.',
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
      ),
    );
    log('🔔 Instant Challenge test notification sent');
  }

  /// Fire an immediate prayer reminder test notification (no adhan sound).
  Future<void> testPrayerReminderNotification({bool isArabic = false}) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 9005,
        channelKey: _prePrayerChannelId,
        title: isArabic
            ? 'اختبار تنبيه 5 دقائق'
            : 'Prayer Reminder Test (5 min)',
        body: isArabic
            ? 'هذا عرض توضيحي لتنبيه ما قبل الصلاة — صامت بدون اهتزاز'
            : 'This is the silent pre-prayer reminder — should have no vibration.',
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
      ),
    );
    log('🔔 Instant Prayer reminder test notification sent (silent)');
  }
}
