import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'challenge_reminders.dart';

import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:furqan/features/azkar_duaas/domain/azkar_context_planner.dart';
import 'package:furqan/features/azkar_duaas/domain/azkar_morning_evening_splitter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_delivery.dart';
import 'prayer_alert_scheduler.dart';
import 'package:furqan/core/services/download_notification_service.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';
import 'package:furqan/core/services/surah_download_service.dart';
import 'dart:math' as math;

class NotificationService {
  final _prayers = PrayerAlertScheduler();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const String _khatmahChannelId = 'khatmah_reminders';
  static const String _azkarChannelId = 'azkar_reminders';

  // Khatmah reminder IDs
  static const int _khatmah12pmId = 201;
  static const int _khatmah6pmId = 202;
  static const int _khatmahNotificationId =
      301; // For daily khatmah plan notification

  // Daily Azkar reminder IDs (Morning, Evening, Sleep)
  static const int _morningAzkarReminderId = 401;
  static const int _eveningAzkarReminderId = 402;
  static const int _sleepAzkarReminderId = 403;

  // SharedPreferences keys
  static const String _khatmahRemindersEnabledKey = 'khatmah_reminders_enabled';
  static const String _azkarRemindersEnabledKey = 'azkar_reminders_enabled';

  // static const bool mockAdhanMode = true; // Disabled for production flow

  bool _isInitialized = false;

  /// Initialize the notification service
  /// Always re-initializes on hot restart to re-schedule mock adhan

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
          channelKey: PrayerAlertScheduler.prePrayerChannelId,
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
          channelKey: ChallengeReminders.channelId,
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
    if (PrayerNotificationService.isScheduledTransition(
      notification.id,
      notification.payload,
    )) {
      try {
        await PrayerNotificationService().scheduleNextTransition();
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

  Future<void> triggerInstantAdhan() => _prayers.triggerInstantAdhan();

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

      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await scheduleNotification(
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

  Future<void> cancelKhatmahReminder() async {
    try {
      await AwesomeNotifications().cancel(_khatmahNotificationId);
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
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await scheduleNotification(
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

  Future<void> cancelAzkarReminder(int id) async {
    try {
      await AwesomeNotifications().cancel(id);
      log('Cancelled Azkar reminder ($id)');
    } catch (e) {
      log('Error cancelling Azkar reminder: $e');
    }
  }

  /// Resolves the daily Morning, Evening, and Sleep Azkar reminder times
  /// from the user's saved prayer schedule.
  Future<AzkarReminderSchedule> getDailyAzkarReminderSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final today = PrayerScheduleSource(prefs).day(DateTime.now());
      return AzkarContextPlanner.computeReminderTimes(
        fajr: today.fajr,
        asr: today.asr,
        isha: today.isha,
      );
    } catch (_) {
      return AzkarContextPlanner.computeReminderTimes();
    }
  }

  Future<void> scheduleDailyAzkarReminders({bool isArabic = false}) async {
    final enabled = await areAzkarRemindersEnabled();
    if (!enabled) {
      await cancelDailyAzkarReminders();
      return;
    }

    await cancelDailyAzkarReminders();
    final schedule = await getDailyAzkarReminderSchedule();

    await scheduleDailyRepeatingNotification(
      id: _morningAzkarReminderId,
      title: isArabic ? 'أذكار الصباح' : 'Morning Azkar',
      body: isArabic
          ? 'حان وقت أذكار الصباح. ابدأ يومك بذكر الله.'
          : 'Time for Morning Azkar. Begin your day with remembrance of Allah.',
      hour: schedule.morning.hour,
      minute: schedule.morning.minute,
      channelId: _azkarChannelId,
      payload: 'azkar_${MorningEveningAzkarSplitter.morningCategoryId}',
    );

    await scheduleDailyRepeatingNotification(
      id: _eveningAzkarReminderId,
      title: isArabic ? 'أذكار المساء' : 'Evening Azkar',
      body: isArabic
          ? 'حان وقت أذكار المساء. حصّن نفسك بذكر الله.'
          : 'Time for Evening Azkar. Protect your evening with remembrance of Allah.',
      hour: schedule.evening.hour,
      minute: schedule.evening.minute,
      channelId: _azkarChannelId,
      payload: 'azkar_${MorningEveningAzkarSplitter.eveningCategoryId}',
    );

    await scheduleDailyRepeatingNotification(
      id: _sleepAzkarReminderId,
      title: isArabic ? 'أذكار النوم' : 'Sleep Azkar',
      body: isArabic
          ? 'لا تنسَ أذكار النوم قبل أن تنام.'
          : 'Do not forget your Sleep Azkar before resting.',
      hour: schedule.sleep.hour,
      minute: schedule.sleep.minute,
      channelId: _azkarChannelId,
      payload: 'azkar_${MorningEveningAzkarSplitter.sleepCategoryId}',
    );

    log(
      'Scheduled daily Azkar reminders: morning ${schedule.morning.hour}:${schedule.morning.minute}, '
      'evening ${schedule.evening.hour}:${schedule.evening.minute}, '
      'sleep ${schedule.sleep.hour}:${schedule.sleep.minute}',
    );
  }

  Future<void> cancelDailyAzkarReminders({bool logAsCancelled = false}) async {
    await AwesomeNotifications().cancel(_morningAzkarReminderId);
    await AwesomeNotifications().cancel(_eveningAzkarReminderId);
    await AwesomeNotifications().cancel(_sleepAzkarReminderId);
    if (logAsCancelled) {
      log('Daily Azkar reminders cancelled (disabled by user)');
    }
  }

  Future<void> setAzkarRemindersEnabled(
    bool enabled, {
    bool isArabic = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_azkarRemindersEnabledKey, enabled);

    if (enabled) {
      await scheduleDailyAzkarReminders(isArabic: isArabic);
    } else {
      await cancelDailyAzkarReminders(logAsCancelled: true);
    }
  }

  Future<bool> areAzkarRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_azkarRemindersEnabledKey) ?? true;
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

  String? consumeNavigationPayload() {
    // Not needed with awesome_notifications as payload is handled in action listener
    // Retrieve from SharedPreferences if stored
    return null;
  }

  /// Request notification permissions (mainly for iOS)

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

  Future<bool> hasNotificationPermission() async {
    return await AwesomeNotifications().isNotificationAllowed();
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
    await scheduleMultiDayPrayerNotifications(
      isArabic: isArabic,
      today: (fajr: fajr, dhuhr: dhuhr, asr: asr, maghrib: maghrib, isha: isha),
    );
  }

  /// Schedules multi-day prayer notifications completely offline using saved

  Future<bool> isFajrAlarmEnabled() => _prayers.isFajrAlarmEnabled();
  Future<int> getFajrAlarmOffsetMinutes() =>
      _prayers.getFajrAlarmOffsetMinutes();
  Future<void> setFajrAlarmSettings({
    required bool enabled,
    required int offsetMinutes,
  }) => _prayers.setFajrAlarmSettings(
    enabled: enabled,
    offsetMinutes: offsetMinutes,
  );

  Future<void> scheduleMultiDayPrayerNotifications({
    int days = PrayerNotificationPlanner.maxPlannedDays,
    bool? isArabic,
    PrayerTimesForDay? today,
  }) => _prayers.scheduleMultiDayPrayerNotifications(
    days: days,
    isArabic: isArabic,
    today: today,
  );

  Future<void> cancelPrayerNotifications() =>
      _prayers.cancelPrayerNotifications();
  Future<void> setPrayerNotificationsEnabled(bool enabled) =>
      _prayers.setPrayerNotificationsEnabled(enabled);
  Future<bool> arePrayerNotificationsEnabled() =>
      _prayers.arePrayerNotificationsEnabled();

  final _challenges = ChallengeReminders();
  Future<void> scheduleDailyChallengeReminders({bool isArabic = false}) =>
      _challenges.scheduleDailyChallengeReminders(isArabic: isArabic);
  Future<void> cancelChallengeReminders({bool logAsCancelled = false}) =>
      _challenges.cancelChallengeReminders(logAsCancelled: logAsCancelled);
  Future<void> setChallengeRemindersEnabled(bool enabled) =>
      _challenges.setChallengeRemindersEnabled(enabled);
  Future<bool> areChallengeRemindersEnabled() =>
      _challenges.areChallengeRemindersEnabled();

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

      await scheduleDailyRepeatingNotification(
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
    await AwesomeNotifications().cancel(_khatmah12pmId);
    await AwesomeNotifications().cancel(_khatmah6pmId);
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

  /// Cancel all notifications

  Future<void> cancelAllNotifications() async {
    await AwesomeNotifications().cancelAll();
  }
}
