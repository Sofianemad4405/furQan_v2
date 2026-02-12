import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'dart:typed_data'; // Added for Int32List

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'dart:math' as math;
import 'package:furqan/core/services/adhan_service.dart';
import 'package:path_provider/path_provider.dart';

/// Notification Service for FurQan app
/// Handles:
/// 1. Prayer time notifications (scheduled based on actual prayer times)
/// 2. Daily challenge reminders at 9am, 3pm, 9pm, and 3am
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final AdhanService _adhanService = AdhanService();

  // Notification channel IDs
  static const String _prayerChannelId = 'prayer_notifications';
  static const String _prePrayerChannelId = 'pre_prayer_notifications';
  static const String _challengeChannelId = 'challenge_reminders';
  static const String _khatmahChannelId = 'khatmah_reminders';
  static const String _azkarChannelId = 'azkar_reminders';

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

  /// Initialize the notification service
  /// Always re-initializes on hot restart to re-schedule mock adhan
  Future<void> initialize({bool force = false}) async {
    if (_isInitialized && !force) return;

    tz_data.initializeTimeZones();
    await _setLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }

    _isInitialized = true;
    log('✅ NotificationService initialized');

    // Run Mock Adhan Scheduler if enabled
    // Mock scheduling removed from init - call triggerInstantAdhan() manually if needed
  }

  /// Create Android notification channels
  Future<void> _createNotificationChannels() async {
    const prePrayerChannel = AndroidNotificationChannel(
      _prePrayerChannelId,
      'Pre-Prayer Alerts',
      description: 'Alerts before prayer times',
      importance: Importance.low,
      playSound: true,
    );

    const challengeChannel = AndroidNotificationChannel(
      _challengeChannelId,
      'Daily Challenges',
      description: 'Reminders for daily challenges',
      importance: Importance.defaultImportance,
    );

    const readingChannel = AndroidNotificationChannel(
      _khatmahChannelId,
      'Quran Reading',
      description: 'Reminders to read Quran',
      importance: Importance.defaultImportance,
    );

    const khatmahChannel = AndroidNotificationChannel(
      _khatmahChannelId,
      'Khatmah Reminders',
      description: 'Daily reminders for your Khatmah plan',
      importance: Importance.high,
      playSound: true,
    );

    const azkarChannel = AndroidNotificationChannel(
      _azkarChannelId,
      'Azkar Reminders',
      description: 'Scheduled reminders for Azkar',
      importance: Importance.high,
      playSound: true,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(prePrayerChannel);
    await androidPlugin?.createNotificationChannel(challengeChannel);
    await androidPlugin?.createNotificationChannel(readingChannel);
    await androidPlugin?.createNotificationChannel(khatmahChannel);
    await androidPlugin?.createNotificationChannel(azkarChannel);
  }

  // ============================================
  // MOCK ADHAN SCHEDULER
  // ============================================

  /// Trigger an instant Adhan notification (e.g. for testing or app open)
  Future<void> triggerInstantAdhan() async {
    log('🧪 Triggering Instant Adhan...');

    // Ensure we have a valid reciter
    final prefs = await SharedPreferences.getInstance();
    final adhanReciterId =
        prefs.getString('selected_adhan_reciter') ?? 'makkah';
    final channelId =
        'prayer_notifications_mock_$adhanReciterId'; // Dynamic channel per reciter

    // Determine sound based on selected reciter (same logic as actual prayers)
    AndroidNotificationSound sound;
    if (adhanReciterId == 'makkah') {
      sound = const RawResourceAndroidNotificationSound('athan_makkah');
    } else {
      final path = await _adhanService.getAdhanFilePath(adhanReciterId);
      if (path != null) {
        // Convert file path to URI format for Android notifications
        final uri = 'file://$path';
        sound = UriAndroidNotificationSound(uri);
        log('🔊 Mock adhan using file URI: $uri');
      } else {
        // Fallback to Makkah if selected adhan not downloaded
        log(
          '⚠️ Mock adhan file not found for $adhanReciterId, falling back to Makkah',
        );
        sound = const RawResourceAndroidNotificationSound('athan_makkah');
      }
    }

    // Setup channel manually if needed to ensure sound plays
    if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      // ALWAYS delete existing mock channels to force sound/importance update
      try {
        final pendingChannels = await androidPlugin?.getNotificationChannels();
        if (pendingChannels != null) {
          for (final ch in pendingChannels) {
            if (ch.id.startsWith('prayer_notifications_mock_')) {
              await androidPlugin?.deleteNotificationChannel(ch.id);
              log('🗑️ Force deleted mock channel: ${ch.id}');
            }
          }
        }
      } catch (e) {
        log('⚠️ Could not delete old mock channels: $e');
      }

      final channel = AndroidNotificationChannel(
        channelId,
        'Mock Prayer Adhan ($adhanReciterId)',
        description: 'Mock Adhan notification for testing - $adhanReciterId',
        importance: Importance.max,
        playSound: true, // Force sound
        sound: sound,
        enableVibration: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );

      await androidPlugin?.createNotificationChannel(channel);
      log(
        '🔊 Created fresh mock notification channel with sound: $adhanReciterId',
      );
    }

    final now = DateTime.now();
    log('🕒 Current Mock Time Basis: $now');

    const delay = 5; // Increased to 5s for reliability
    final name = 'Test Adhan';
    final key = 'fajr';

    // Exact time for triggering
    final triggerTime = now.add(const Duration(seconds: delay));

    log('🗓 Scheduling $name at $triggerTime (${delay}s from now)');

    await _schedulePrayerNotification(
      idBefore: 1000 + delay, // Unique mock IDs
      idAtTime: 2000 + delay,
      prayerName: name,
      prayerKey: key,
      timeString: '00:00', // Ignored due to exactTime
      now: now,
      isArabic: prefs.getString('locale') == 'ar',
      channelId: channelId,
      adhanReciterId: adhanReciterId,
      exactTime: triggerTime, // ⚡ PASS EXACT TIME
    );

    log('✅ 🧪 Mock Adhan Scheduled ($delay s)');
  }

  /// Schedule daily Khatmah reminder at specific time (per-plan custom reminder)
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

      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        _khatmahNotificationId,
        message['title']!,
        message['body']!,
        scheduledDate,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _khatmahChannelId,
            isArabic ? 'تذكيرات الختمة' : 'Khatmah Reminders',
            channelDescription: isArabic
                ? 'تذكيرات يومية لخطة الختمة'
                : 'Daily reminders for your Khatmah plan',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message['payload'] ?? 'khatmah_reminder',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      log(
        'Scheduled Khatmah reminder for $hour:$minute (locale: ${isArabic ? "ar" : "en"})',
      );
    } catch (e) {
      log('Error scheduling Khatmah reminder: $e');
    }
  }

  /// Cancel Khatmah reminder
  Future<void> cancelKhatmahReminder() async {
    try {
      await _notifications.cancel(_khatmahNotificationId);
      log('Cancelled Khatmah reminder');
    } catch (e) {
      log('Error cancelling Khatmah reminder: $e');
    }
  }

  /// Schedule Azkar reminder
  Future<void> scheduleAzkarReminder({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _azkarChannelId,
            'Azkar Reminders',
            channelDescription: 'Scheduled reminders for Azkar',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      log('Scheduled Azkar reminder ($id) for $hour:$minute');
    } catch (e) {
      log('Error scheduling Azkar reminder: $e');
    }
  }

  /// Cancel Azkar reminder
  Future<void> cancelAzkarReminder(int id) async {
    try {
      await _notifications.cancel(id);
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
        if (offsetHours == 3)
          foundTimezone = 'Asia/Tehran';
        else if (offsetHours == 4)
          foundTimezone = 'Asia/Kabul';
        else if (offsetHours == 5)
          foundTimezone = 'Asia/Kolkata';
        else if (offsetHours == 6)
          foundTimezone = 'Asia/Yangon';
        else if (offsetHours == 9)
          foundTimezone = 'Australia/Darwin';
      } else if (offsetMinutes == 45) {
        if (offsetHours == 5)
          foundTimezone = 'Asia/Kathmandu';
        else if (offsetHours == 8)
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

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    log('Notification tapped: ${response.payload}');

    // Handle stop adhan action
    if (response.actionId == 'stop_adhan') {
      if (response.id != null) {
        _notifications.cancel(response.id!);
        log('🛑 Adhan stopped via notification action');
      }
      return;
    }

    // Handle adhkar notification tap
    // Payload format: 'adhkar_25' where 25 is the adhkar category ID
    if (response.payload?.startsWith('adhkar_') == true) {
      final categoryId = int.tryParse(response.payload!.split('_').last);
      log('📿 Adhkar notification tapped - Category ID: $categoryId');
      // Navigation handled by app's global navigator
      _navigationPayload = 'adhkar_$categoryId';
      return;
    }

    // Handle challenge notification tap → Navigate to home and scroll to challenges
    // Payload format: 'challenge_12' where 12 is the challenge ID
    if (response.payload?.startsWith('challenge_') == true) {
      log('🎯 Challenge notification tapped');
      _navigationPayload = 'challenges';
      return;
    }

    // Handle khatmah notification tap → Navigate to khatmah page viewer
    // Payload format: 'khatmah_1:20' where 1 is start page, 20 is end page
    if (response.payload?.startsWith('khatmah_') == true) {
      log('📖 Khatmah notification tapped');
      _navigationPayload = response.payload!;
      return;
    }

    // Handle prayer notification tap → Open Adhan screen
    // Payload format: 'prayer_at_Fajr' where Fajr is the prayer name
    if (response.payload?.startsWith('prayer_at_') == true) {
      log('🕌 Prayer notification tapped - Opening Adhan screen');
      _navigationPayload = response.payload!;
      return;
    }
  }

  // Navigation payload that app can check and handle
  String? _navigationPayload;

  /// Get pending navigation payload and clear it
  String? consumeNavigationPayload() {
    final payload = _navigationPayload;
    _navigationPayload = null;
    return payload;
  }

  /// Request notification permissions (mainly for iOS)
  Future<bool> requestPermissions() async {
    if (Platform.isIOS) {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    } else if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      // Request notification permission (Android 13+)
      final notificationResult = await androidPlugin
          ?.requestNotificationsPermission();

      // Request exact alarm permission (Android 12+)
      // This is needed for scheduled notifications to fire at exact times
      final exactAlarmResult = await androidPlugin
          ?.requestExactAlarmsPermission();

      log(
        '📱 Notification permission: $notificationResult, Exact alarm: $exactAlarmResult',
      );

      return (notificationResult ?? true) && (exactAlarmResult ?? true);
    }
    return true;
  }

  /// Check if the app has notification permission (Android 13+)
  Future<bool> hasNotificationPermission() async {
    if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      // On Android 13+, we can check the permission status
      final result = await androidPlugin?.areNotificationsEnabled();
      return result ?? true; // Assume true for devices < Android 13
    }
    return true; // iOS handles this differently
  }

  // ============================================
  // PRAYER TIME NOTIFICATIONS
  // ============================================

  /// Schedule prayer time notifications for the day
  /// Call this method whenever you get new prayer times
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
    final adhanReciterId =
        prefs.getString('selected_adhan_reciter') ?? 'makkah';

    final channelId = 'prayer_notifications_$adhanReciterId';

    // Determine sound object
    AndroidNotificationSound sound;
    if (adhanReciterId == 'makkah') {
      sound = const RawResourceAndroidNotificationSound('athan_makkah');
    } else {
      final path = await _adhanService.getAdhanFilePath(adhanReciterId);
      if (path != null) {
        // Convert file path to URI format for Android notifications
        final uri = 'file://$path';
        sound = UriAndroidNotificationSound(uri);
        log('🔊 Prayer notification using file URI: $uri');
      } else {
        // Fallback if selected but not downloaded (shouldn't happen if UI blocks it, but for safety)
        log(
          '⚠️ Prayer adhan file not found for $adhanReciterId, falling back to Makkah',
        );
        sound = const RawResourceAndroidNotificationSound('athan_makkah');
      }
    }

    // Create channel for this sound
    // IMPORTANT: Delete old prayer channels first to ensure sound changes take effect
    // Android caches channel properties and won't update sound on existing channels
    if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      // Delete old channels to force sound update
      try {
        final pendingChannels = await androidPlugin?.getNotificationChannels();
        if (pendingChannels != null) {
          for (final ch in pendingChannels) {
            if (ch.id.startsWith('prayer_notifications_') &&
                ch.id != channelId) {
              await androidPlugin?.deleteNotificationChannel(ch.id);
              log('🗑️ Deleted old prayer channel: ${ch.id}');
            }
          }
        }
      } catch (e) {
        log('⚠️ Could not delete old prayer channels: $e');
      }

      final channel = AndroidNotificationChannel(
        channelId,
        'Prayer Times ($adhanReciterId)',
        description: 'Adhan notification for prayer times',
        importance: Importance.max,
        playSound: true,
        sound: sound,
        enableVibration: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );
      await androidPlugin?.createNotificationChannel(channel);
    }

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

    log('✅ Prayer notifications scheduled');
  }

  /// Get the localized notification message for 5 MINUTES BEFORE prayer time
  Map<String, String> _getPrayerBeforeMessage(String prayerKey, bool isArabic) {
    final messages = {
      'fajr': {
        'ar_title': 'صلاة الفجر قريبة 🌅',
        'ar_body':
            'باقي ٥ دقائق على الأذان، جهّز نفسك للصلاة وابدأ يومك بنور 🤍',
        'en_title': 'Fajr is Near 🌅',
        'en_body':
            '5 minutes until Fajr. Prepare yourself and start your day with light.',
      },
      'dhuhr': {
        'ar_title': 'صلاة الظهر قريبة ☀️',
        'ar_body': 'باقي ٥ دقائق على الأذان، خذ استراحة وارجع لربك 🙏',
        'en_title': 'Dhuhr is Near ☀️',
        'en_body':
            '5 minutes until Dhuhr. Take a break and return to your Lord.',
      },
      'asr': {
        'ar_title': 'صلاة العصر قريبة 🌤️',
        'ar_body': 'باقي ٥ دقائق على الأذان، لا تخلي العصر يفوتك 💫',
        'en_title': 'Asr is Near 🌤️',
        'en_body': "5 minutes until Asr. Don't let it pass you by.",
      },
      'maghrib': {
        'ar_title': 'صلاة المغرب قريبة 🌅',
        'ar_body': 'باقي ٥ دقائق على الأذان، الشمس تغرب والرحمة تنزل 🌙',
        'en_title': 'Maghrib is Near 🌅',
        'en_body': '5 minutes until Maghrib. The sun sets and mercy descends.',
      },
      'isha': {
        'ar_title': 'صلاة العشاء قريبة 🌙',
        'ar_body':
            'باقي ٥ دقائق على الأذان، اختم يومك بالصلاة وتوكل على الله 🤲',
        'en_title': 'Isha is Near 🌙',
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
        'ar_title': 'حان وقت صلاة الفجر 🕌',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح 🤲',
        'en_title': 'Fajr Prayer Time 🕌',
        'en_body':
            'Allahu Akbar! It\'s time for Fajr prayer. Come to prayer, come to success.',
      },
      'dhuhr': {
        'ar_title': 'حان وقت صلاة الظهر ☀️',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح 🤲',
        'en_title': 'Dhuhr Prayer Time ☀️',
        'en_body':
            'Allahu Akbar! It\'s time for Dhuhr prayer. Come to prayer, come to success.',
      },
      'asr': {
        'ar_title': 'حان وقت صلاة العصر 🌤️',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح 🤲',
        'en_title': 'Asr Prayer Time 🌤️',
        'en_body':
            'Allahu Akbar! It\'s time for Asr prayer. Come to prayer, come to success.',
      },
      'maghrib': {
        'ar_title': 'حان وقت صلاة المغرب 🌅',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح 🤲',
        'en_title': 'Maghrib Prayer Time 🌅',
        'en_body':
            'Allahu Akbar! It\'s time for Maghrib prayer. Come to prayer, come to success.',
      },
      'isha': {
        'ar_title': 'حان وقت صلاة العشاء 🌙',
        'ar_body': 'الله أكبر! حيّ على الصلاة، حيّ على الفلاح 🤲',
        'en_title': 'Isha Prayer Time 🌙',
        'en_body':
            'Allahu Akbar! It\'s time for Isha prayer. Come to prayer, come to success.',
      },
    };

    final prayerMessages =
        messages[prayerKey.toLowerCase()] ??
        {
          'ar_title': 'حان وقت الصلاة',
          'ar_body': 'الله أكبر! حيّ على الصلاة 🤲',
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
          ? '🤲 تذكير بأذكار ما بعد الصلاة'
          : '🤲 Post-Prayer Adhkar Reminder';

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
  Future<void> cancelPrayerNotifications({bool logAsCancelled = false}) async {
    // Cancel 5 min before notifications
    await _notifications.cancel(_fajrNotificationId);
    await _notifications.cancel(_dhuhrNotificationId);
    await _notifications.cancel(_asrNotificationId);
    await _notifications.cancel(_maghribNotificationId);
    await _notifications.cancel(_ishaNotificationId);
    // Cancel at-time notifications
    await _notifications.cancel(_fajrAtTimeNotificationId);
    await _notifications.cancel(_dhuhrAtTimeNotificationId);
    await _notifications.cancel(_asrAtTimeNotificationId);
    await _notifications.cancel(_maghribAtTimeNotificationId);
    await _notifications.cancel(_ishaAtTimeNotificationId);
    // Cancel adhkar notifications
    await _notifications.cancel(_fajrAdhkarNotificationId);
    await _notifications.cancel(_dhuhrAdhkarNotificationId);
    await _notifications.cancel(_asrAdhkarNotificationId);
    await _notifications.cancel(_maghribAdhkarNotificationId);
    await _notifications.cancel(_ishaAdhkarNotificationId);
    if (logAsCancelled) {
      log('🔕 Prayer notifications cancelled (disabled by user)');
    }
  }

  /// Enable/disable prayer notifications
  Future<void> setPrayerNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prayerNotificationsEnabledKey, enabled);

    if (!enabled) {
      await cancelPrayerNotifications(logAsCancelled: true);
    }
  }

  /// Check if prayer notifications are enabled
  Future<bool> arePrayerNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prayerNotificationsEnabledKey) ?? true;
  }

  // ============================================
  // DAILY CHALLENGE REMINDERS
  // ============================================

  /// Schedule daily challenge reminder notifications at 9am, 6pm, and 9pm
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
          ? '🎯 تذكير تحدي $timeOfDay'
          : '🎯 $timeOfDay Challenge Reminder';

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
      final size = const Size(192, 192); // Notification large icon size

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
    final androidDetails = AndroidNotificationDetails(
      _challengeChannelId,
      'Daily Challenges',
      channelDescription: 'Reminders for daily Islamic challenges',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      largeIcon: largeIconPath != null
          ? FilePathAndroidBitmap(largeIconPath)
          : null,
      styleInformation: largeIconPath != null
          ? BigPictureStyleInformation(
              FilePathAndroidBitmap(largeIconPath),
              contentTitle: title,
              summaryText: body,
              hideExpandedLargeIcon: false,
            )
          : null,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledTZ,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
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
  Future<void> cancelChallengeReminders({bool logAsCancelled = false}) async {
    await _notifications.cancel(_challenge9amId);
    await _notifications.cancel(_challenge6pmId);
    await _notifications.cancel(_challenge9pmId);
    if (logAsCancelled) {
      log('🔕 Challenge reminders cancelled (disabled by user)');
    }
  }

  /// Enable/disable challenge reminders
  Future<void> setChallengeRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_challengeRemindersEnabledKey, enabled);

    if (!enabled) {
      await cancelChallengeReminders(logAsCancelled: true);
    }
  }

  /// Check if challenge reminders are enabled
  Future<bool> areChallengeRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_challengeRemindersEnabledKey) ?? true;
  }

  // ============================================
  // KHATMAH REMINDERS
  // ============================================

  /// Schedule daily khatmah reminder notifications at 12pm and 6pm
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
        final completed = decoded['completed'] as bool? ?? false;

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
            'title': isArabic ? '📖 وقت الختمة' : '📖 Khatmah Time',
            'body': isArabic
                ? 'وردك اليوم: صفحة $todayStart إلى $todayEnd ($pagesPerDay صفحات) 💫'
                : 'Today\'s wird: pages $todayStart-$todayEnd ($pagesPerDay pages) 💫',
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
        'ar_title': '📖 وقت القراءة',
        'ar_body':
            'خذ لحظة لقراءة القرآن الكريم، فإنه نور لقلبك وشفاء لروحك 🌟',
        'en_title': '📖 Reading Time',
        'en_body':
            'Take a moment to read the Holy Quran. It is light for your heart and healing for your soul 🌟',
      },
      {
        'ar_title': '📚 لا تنسَ وردك اليومي',
        'ar_body': 'اقرأ ولو آية واحدة، فخير الأعمال أدومها وإن قل 💫',
        'en_title': '📚 Don\'t Forget Your Daily Portion',
        'en_body':
            'Read even one verse. The best deeds are those done consistently, even if small 💫',
      },
      {
        'ar_title': '🕌 القرآن ينتظرك',
        'ar_body': 'افتح المصحف واقرأ، فالقرآن يشفع لصاحبه يوم القيامة 🤲',
        'en_title': '🕌 The Quran Awaits You',
        'en_body':
            'Open the Mushaf and read. The Quran will intercede for its companion on the Day of Judgment 🤲',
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
  Future<void> cancelKhatmahReminders({bool logAsCancelled = false}) async {
    await _notifications.cancel(_khatmah12pmId);
    await _notifications.cancel(_khatmah6pmId);
    if (logAsCancelled) {
      log('🔕 Khatmah reminders cancelled (disabled by user)');
    }
  }

  /// Enable/disable khatmah reminders
  Future<void> setKhatmahRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_khatmahRemindersEnabledKey, enabled);

    if (!enabled) {
      await cancelKhatmahReminders(logAsCancelled: true);
    }
  }

  /// Check if khatmah reminders are enabled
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
    // Create full-screen intent for adhan notifications
    AndroidNotificationDetails androidDetails;

    if (isAdhan) {
      // Determine sound for Android notification (important for pre-Oreo and robustness)
      AndroidNotificationSound? sound;
      if (adhanReciterId != null) {
        if (adhanReciterId == 'makkah') {
          sound = const RawResourceAndroidNotificationSound('athan_makkah');
        } else {
          final path = await _adhanService.getAdhanFilePath(adhanReciterId);
          if (path != null) {
            // Convert file path to URI format for Android notifications
            // Note: internal files might need FileProvider or be in external storage to play as notification sound
            final uri = 'file://$path';
            sound = UriAndroidNotificationSound(uri);
            log('🔊 Using adhan file URI: $uri');
          } else {
            log(
              '⚠️ Adhan file not found for $adhanReciterId, falling back to Makkah',
            );
            sound = const RawResourceAndroidNotificationSound('athan_makkah');
          }
        }
      }

      // Full-screen adhan notification - opens app automatically at prayer time
      androidDetails = AndroidNotificationDetails(
        channelId,
        channelId.startsWith('prayer_notifications')
            ? 'Prayer Times'
            : (channelId == _prePrayerChannelId
                  ? 'Pre-Prayer Reminders'
                  : 'Daily Challenges'),
        channelDescription: channelId == _prePrayerChannelId
            ? 'Silent reminders 5 minutes before prayer'
            : (channelId.startsWith('prayer_notifications')
                  ? 'Adhan notification for prayer times'
                  : 'Reminders for daily Islamic challenges'),
        importance: Importance.max,
        priority: Priority.max,
        icon: '@mipmap/ic_launcher',
        // largeIcon removed as requested
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        visibility: NotificationVisibility.public,
        ongoing: true,
        autoCancel: false,
        fullScreenIntent: true,
        playSound: true,
        sound: sound,
        timeoutAfter: 5 * 60 * 1000, // Auto-dismiss after 5 minutes
        additionalFlags: Int32List.fromList(<int>[4]), // FLAG_INSISTENT
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'stop_adhan',
            isArabic ? 'إيقاف' : 'Stop',
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
      );
    } else {
      // Regular notification (no full-screen)
      androidDetails = AndroidNotificationDetails(
        channelId,
        channelId == _prayerChannelId || channelId == _prePrayerChannelId
            ? (channelId == _prePrayerChannelId
                  ? 'Pre-Prayer Reminders'
                  : 'Prayer Times')
            : 'Daily Challenges',
        channelDescription: channelId == _prePrayerChannelId
            ? 'Silent reminders 5 minutes before prayer'
            : (channelId.startsWith('prayer_notifications')
                  ? 'Notifications for prayer times'
                  : 'Reminders for daily Islamic challenges'),
        importance: channelId == _prePrayerChannelId
            ? Importance.low
            : Importance.max,
        priority: channelId == _prePrayerChannelId
            ? Priority.low
            : Priority.high,
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        visibility: NotificationVisibility.public,
        ongoing: false,
        autoCancel: true,
      );
    }

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: channelId != _prePrayerChannelId,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);
    final nowTZ = tz.TZDateTime.now(tz.local);

    log('🔔 API Call: zonedSchedule for ${prayerName ?? 'Notification'}');
    log('   ID: $id');
    log('   Input DateTime: $scheduledDate');
    log('   Scheduled TZDateTime: $scheduledTZ');
    log('   Current TZDateTime (tz.local): $nowTZ');
    log('   TZ Location: ${tz.local.name}');

    if (scheduledTZ.isBefore(nowTZ)) {
      log(
        '   ⚠️ WARNING: Scheduled time is in the PAST! Adjusting to tomorrow.',
      );
      // This shouldn't happen usually because of checks in the caller, but good to have
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledTZ,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
    log('   ✅ API call completed successfully');
  }

  /// DEBUG: Schedule a single prayer notification for now + 2 minutes
  /// Requirement 4
  Future<void> scheduleDebugPrayerNotification() async {
    log('🧪 DEBUG: Scheduling near-time prayer notification (now + 2 min)...');

    final now = DateTime.now();
    final scheduledTime = now.add(const Duration(minutes: 2));

    await _scheduleNotification(
      id: 888,
      title: '🧪 DEBUG Prayer Reminder',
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
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId == _prayerChannelId ? 'Prayer Times' : 'Daily Challenges',
      channelDescription: channelId == _prayerChannelId
          ? 'Notifications for prayer times'
          : 'Reminders for daily Islamic challenges',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Calculate next occurrence
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
      payload: payload,
    );
  }

  /// Show an immediate notification (for testing)
  Future<void> showTestNotification({
    String title = 'Test Notification',
    String body = 'This is a test notification from FurQan',
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Test notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.show(999, title, body, notificationDetails);
    log('🔔 Immediate test notification sent');
  }

  /// Send immediate prayer notifications for testing
  /// This sends all 5 prayer notifications right now, spaced 10 seconds apart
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
  Future<void> scheduleTestPrayerNotificationsEveryMinute({
    bool isArabic = false,
  }) async {
    log('🧪 Scheduling prayer notifications every minute for testing...');

    // Cancel existing test notifications first
    for (int i = 0; i < 5; i++) {
      await _notifications.cancel(800 + i);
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
        title: '🧪 TEST: ${message['title']!}',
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
  Future<void> showAllPrayerNotificationsNow({bool isArabic = false}) async {
    log('🧪 Showing all prayer notifications NOW...');

    final prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

    for (int i = 0; i < prayers.length; i++) {
      final message = _getPrayerNotificationMessage(prayers[i], isArabic);

      const androidDetails = AndroidNotificationDetails(
        _prayerChannelId,
        'Prayer Times',
        channelDescription: 'Notifications for prayer times',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        700 + i,
        message['title']!,
        message['body']!,
        notificationDetails,
      );

      log('🔔 Sent immediate ${prayers[i]} notification');

      // Small delay between notifications
      await Future.delayed(const Duration(milliseconds: 500));
    }

    log('✅ All prayer notifications sent immediately');
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    log('🔕 All notifications cancelled');
  }
}
