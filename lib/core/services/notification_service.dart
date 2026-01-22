import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'dart:math' as math;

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

  // Notification channel IDs
  static const String _prayerChannelId = 'prayer_notifications';
  static const String _challengeChannelId = 'challenge_reminders';

  // Notification IDs
  static const int _fajrNotificationId = 1;
  static const int _dhuhrNotificationId = 2;
  static const int _asrNotificationId = 3;
  static const int _maghribNotificationId = 4;
  static const int _ishaNotificationId = 5;

  static const int _challenge9amId = 101;
  static const int _challenge6pmId = 102;
  static const int _challenge9pmId = 103;

  // SharedPreferences keys
  static const String _prayerNotificationsEnabledKey =
      'prayer_notifications_enabled';
  static const String _challengeRemindersEnabledKey =
      'challenge_reminders_enabled';

  bool _isInitialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize timezone data
    tz_data.initializeTimeZones();
    
    // Set local timezone based on device offset
    // This is a fallback since we don't have flutter_native_timezone
    _setLocalTimezone();

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // iOS initialization settings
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

    // Create notification channels for Android
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }

    _isInitialized = true;
    log('✅ NotificationService initialized');
  }

  /// Create Android notification channels
  Future<void> _createNotificationChannels() async {
    const prayerChannel = AndroidNotificationChannel(
      _prayerChannelId,
      'Prayer Times',
      description: 'Notifications for prayer times',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    const challengeChannel = AndroidNotificationChannel(
      _challengeChannelId,
      'Daily Challenges',
      description: 'Reminders for daily Islamic challenges',
      importance: Importance.defaultImportance,
      playSound: true,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(prayerChannel);
    await androidPlugin?.createNotificationChannel(challengeChannel);
  }

  /// Set local timezone based on device's current offset
  void _setLocalTimezone() {
    try {
      final now = DateTime.now();
      final offset = now.timeZoneOffset;
      
      // Find a timezone that matches the device's offset
      // Priority: common timezones first
      final possibleTimezones = [
        'Africa/Cairo',      // UTC+2/+3
        'Asia/Riyadh',       // UTC+3
        'Asia/Dubai',        // UTC+4
        'Asia/Karachi',      // UTC+5
        'Asia/Kolkata',      // UTC+5:30
        'Asia/Jakarta',      // UTC+7
        'Asia/Kuala_Lumpur', // UTC+8
        'Europe/London',     // UTC+0/+1
        'America/New_York',  // UTC-5/-4
        'America/Los_Angeles', // UTC-8/-7
      ];
      
      for (final tzName in possibleTimezones) {
        try {
          final location = tz.getLocation(tzName);
          final tzNow = tz.TZDateTime.now(location);
          if (tzNow.timeZoneOffset == offset) {
            tz.setLocalLocation(location);
            log('🌍 Timezone set to: $tzName (offset: $offset)');
            return;
          }
        } catch (_) {
          // Timezone not found, continue
        }
      }
      
      // Fallback: use device offset to create a fixed offset timezone
      // Default to UTC if no match found
      log('⚠️ No matching timezone found for offset: $offset. Using device local time.');
    } catch (e) {
      log('❌ Error setting timezone: $e');
    }
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    log('Notification tapped: ${response.payload}');
    // Handle navigation based on payload if needed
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
      
      log('📱 Notification permission: $notificationResult, Exact alarm: $exactAlarmResult');
      
      return (notificationResult ?? true) && (exactAlarmResult ?? true);
    }
    return true;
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
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_prayerNotificationsEnabledKey) ?? true;

    if (!enabled) {
      log('🔔 Prayer notifications disabled by user');
      return;
    }

    // Cancel existing prayer notifications
    await cancelPrayerNotifications();

    final now = DateTime.now();

    // Schedule each prayer notification
    await _schedulePrayerNotification(
      id: _fajrNotificationId,
      prayerName: isArabic ? 'الفجر' : 'Fajr',
      timeString: fajr,
      now: now,
      isArabic: isArabic,
    );

    await _schedulePrayerNotification(
      id: _dhuhrNotificationId,
      prayerName: isArabic ? 'الظهر' : 'Dhuhr',
      timeString: dhuhr,
      now: now,
      isArabic: isArabic,
    );

    await _schedulePrayerNotification(
      id: _asrNotificationId,
      prayerName: isArabic ? 'العصر' : 'Asr',
      timeString: asr,
      now: now,
      isArabic: isArabic,
    );

    await _schedulePrayerNotification(
      id: _maghribNotificationId,
      prayerName: isArabic ? 'المغرب' : 'Maghrib',
      timeString: maghrib,
      now: now,
      isArabic: isArabic,
    );

    await _schedulePrayerNotification(
      id: _ishaNotificationId,
      prayerName: isArabic ? 'العشاء' : 'Isha',
      timeString: isha,
      now: now,
      isArabic: isArabic,
    );

    log('✅ Prayer notifications scheduled');
  }

  /// Get the localized notification message for a specific prayer
  Map<String, String> _getPrayerNotificationMessage(
    String prayerKey,
    bool isArabic,
  ) {
    final messages = {
      'fajr': {
        'ar_title': 'صلاة الفجر 🌅',
        'ar_body': 'الفجر نور لبدايتك، قوم صلّي وابدأ يومك مع ربنا 🤍',
        'en_title': 'Fajr Prayer 🌅',
        'en_body': 'Fajr is the light of your beginning. Rise and pray.',
      },
      'dhuhr': {
        'ar_title': 'صلاة الظهر ☀️',
        'ar_body': 'خذ استراحة من الدنيا وارجع لربك، حان وقت صلاة الظهر 🙏',
        'en_title': 'Dhuhr Prayer ☀️',
        'en_body': 'Take a break from the world and return to your Lord.',
      },
      'asr': {
        'ar_title': 'صلاة العصر 🌤️',
        'ar_body': 'لا تخلي العصر يفوتك، صلاتك نور في يومك 💫',
        'en_title': 'Asr Prayer 🌤️',
        'en_body': "Don't miss Asr, your prayer is light in your day.",
      },
      'maghrib': {
        'ar_title': 'صلاة المغرب 🌅',
        'ar_body': 'الشمس غربت والرحمة نزلت، حان وقت المغرب 🌙',
        'en_title': 'Maghrib Prayer 🌅',
        'en_body': 'The sun has set and mercy has descended. Time for Maghrib.',
      },
      'isha': {
        'ar_title': 'صلاة العشاء 🌙',
        'ar_body': 'اختم يومك بصلاة العشاء وتوكل على الله 🤲',
        'en_title': 'Isha Prayer 🌙',
        'en_body': 'End your day with Isha prayer and trust in Allah.',
      },
    };

    final prayerMessages = messages[prayerKey.toLowerCase()] ??
        {
          'ar_title': 'حان وقت الصلاة',
          'ar_body': 'حان الآن وقت الصلاة',
          'en_title': 'Prayer Time',
          'en_body': "It's time for prayer",
        };

    return {
      'title': isArabic
          ? prayerMessages['ar_title']!
          : prayerMessages['en_title']!,
      'body':
          isArabic ? prayerMessages['ar_body']! : prayerMessages['en_body']!,
    };
  }

  /// Schedule a single prayer notification
  Future<void> _schedulePrayerNotification({
    required int id,
    required String prayerName,
    required String timeString,
    required DateTime now,
    required bool isArabic,
  }) async {
    try {
      // Parse time string (e.g., "05:30" or "05:30 (EET)")
      final cleanTime = timeString.split(' ')[0]; // Remove timezone info
      final parts = cleanTime.split(':');
      if (parts.length < 2) return;

      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null) return;

      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      // If time has passed, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      // Get localized notification message
      final message = _getPrayerNotificationMessage(prayerName, isArabic);

      await _scheduleNotification(
        id: id,
        title: message['title']!,
        body: message['body']!,
        scheduledDate: scheduledDate,
        channelId: _prayerChannelId,
        payload: 'prayer_$prayerName',
      );

      log('📅 Scheduled $prayerName notification for $scheduledDate');
    } catch (e) {
      log('❌ Error scheduling $prayerName notification: $e');
    }
  }

  /// Cancel all prayer notifications
  Future<void> cancelPrayerNotifications() async {
    await _notifications.cancel(_fajrNotificationId);
    await _notifications.cancel(_dhuhrNotificationId);
    await _notifications.cancel(_asrNotificationId);
    await _notifications.cancel(_maghribNotificationId);
    await _notifications.cancel(_ishaNotificationId);
    log('🔕 Prayer notifications cancelled');
  }

  /// Enable/disable prayer notifications
  Future<void> setPrayerNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prayerNotificationsEnabledKey, enabled);

    if (!enabled) {
      await cancelPrayerNotifications();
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
      final icon = challenge['icon'] ?? '📿';

      final title = isArabic
          ? '$icon تذكير تحدي $timeOfDay'
          : '$icon $timeOfDay Challenge Reminder';

      final body = isArabic
          ? 'لا تنسَ: $challengeTitle - افتح التطبيق لإكمال تحدياتك اليومية!'
          : 'Don\'t forget: $challengeTitle - Open the app to complete your daily challenges!';

      await _scheduleDailyRepeatingNotification(
        id: id,
        title: title,
        body: body,
        hour: hour,
        minute: minute,
        channelId: _challengeChannelId,
        payload: 'challenge_${challenge['id']}',
      );

      log(
        '📅 Scheduled challenge reminder for $hour:${minute.toString().padLeft(2, '0')}',
      );
    } catch (e) {
      log('❌ Error scheduling challenge reminder: $e');
    }
  }

  /// Get random challenges for notifications
  List<Map<String, dynamic>> _getRandomChallenges(int count) {
    final random = math.Random();
    final shuffled = List<Map<String, dynamic>>.from(kDailyChallengesTemplates)
      ..shuffle(random);
    return shuffled.take(count).toList();
  }

  /// Cancel all challenge reminder notifications
  Future<void> cancelChallengeReminders() async {
    await _notifications.cancel(_challenge9amId);
    await _notifications.cancel(_challenge6pmId);
    await _notifications.cancel(_challenge9pmId);
    log('🔕 Challenge reminders cancelled');
  }

  /// Enable/disable challenge reminders
  Future<void> setChallengeRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_challengeRemindersEnabledKey, enabled);

    if (!enabled) {
      await cancelChallengeReminders();
    }
  }

  /// Check if challenge reminders are enabled
  Future<bool> areChallengeRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_challengeRemindersEnabledKey) ?? true;
  }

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

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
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
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    log('🔕 All notifications cancelled');
  }
}
