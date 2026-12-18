import 'dart:async';
import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent Prayer Notification Service.
///
/// Displays one ongoing notification in the notification bar with:
/// - Next prayer name and exact time (never freezes when app is killed)
/// - All 5 daily prayer times (Fajr, Dhuhr, Asr, Maghrib, Isha)
/// - User's city and Hijri/Gregorian dates when expanded
///
/// Also schedules an exact silent update for the next prayer transition so the
/// notification bar updates automatically even after the app is closed.
class PrayerNotificationService {
  static final PrayerNotificationService _instance =
      PrayerNotificationService._internal();
  factory PrayerNotificationService() => _instance;
  PrayerNotificationService._internal();

  static const String _persistentChannelId = 'prayer_times_persistent';
  static const int persistentNotificationId = 500;
  static const String _enabledKey = 'persistent_prayer_notification_enabled';

  static const _transitionPayload = {'prayer_banner': 'transition'};

  static bool isScheduledTransition(int? id, Map<String, String?>? payload) =>
      id == persistentNotificationId &&
      payload?['prayer_banner'] == _transitionPayload['prayer_banner'];

  Timer? _refreshTimer;
  bool _isInitialized = false;
  bool _isRunning = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await AwesomeNotifications().setChannel(
      NotificationChannel(
        channelKey: _persistentChannelId,
        channelName: 'Prayer Times',
        channelDescription:
            'Persistent notification showing next prayer and daily prayer times',
        importance: NotificationImportance.Low,
        playSound: false,
        enableVibration: false,
        enableLights: false,
        onlyAlertOnce: true,
      ),
    );

    _isInitialized = true;
    log('✅ PrayerNotificationService initialized');
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);

    if (enabled) {
      await start();
    } else {
      await stop();
    }
  }

  Future<void> toggle() async {
    final enabled = await isEnabled();
    await setEnabled(!enabled);
  }

  Future<void> start() async {
    if (_isRunning) {
      await refresh();
      return;
    }

    final enabled = await isEnabled();
    if (!enabled) {
      log('🔔 Persistent prayer notification is disabled');
      return;
    }

    if (!_isInitialized) {
      await initialize();
    }

    await _showAndScheduleNext();

    // Lightweight foreground safety refresh every 15 minutes.
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 15), (_) async {
      await _showAndScheduleNext();
    });

    _isRunning = true;
    log('✅ Persistent prayer notification started');
  }

  Future<void> stop() async {
    _refreshTimer?.cancel();
    _refreshTimer = null;

    await AwesomeNotifications().cancel(persistentNotificationId);

    _isRunning = false;
    log('🔕 Persistent prayer notification stopped');
  }

  Future<void> refresh() async {
    final enabled = await isEnabled();
    if (!enabled) return;
    if (!_isInitialized) {
      await initialize();
    }
    await _showAndScheduleNext();
  }

  /// Renders the current persistent prayer notification and schedules the next
  /// transition update using Android's AlarmManager so the banner updates even
  /// when the app is killed.
  Future<void> _showAndScheduleNext() => _update(showCurrent: true);

  /// A scheduled banner is already visible. Only queue its successor.
  Future<void> scheduleNextTransition() async {
    if (!await isEnabled()) return;
    if (!_isInitialized) await initialize();
    await _update(showCurrent: false);
  }

  Future<void> _update({required bool showCurrent}) async {
    try {
      final sharedPrefs = await SharedPreferences.getInstance();
      final source = PrayerScheduleSource(sharedPrefs);
      final isArabic = sharedPrefs.getString('locale') == 'ar';
      String? city;
      final addressParts = sharedPrefs.getStringList('user_address');
      if (addressParts != null && addressParts.isNotEmpty) {
        city = addressParts.length > 1 && addressParts[1].isNotEmpty
            ? addressParts[1]
            : addressParts.where((s) => s.isNotEmpty).firstOrNull;
      }

      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      final tomorrowDate = DateTime(now.year, now.month, now.day + 1);

      final todayInput = _buildDayInput(
        source: source,
        date: todayDate,
        city: city,
        isArabic: isArabic,
      );
      final tomorrowInput = _buildDayInput(
        source: source,
        date: tomorrowDate,
        city: city,
        isArabic: isArabic,
      );

      if (showCurrent) {
        final current = PrayerNotificationPlanner.buildCurrentBanner(
          today: todayInput,
          tomorrow: tomorrowInput,
          now: now,
          isArabic: isArabic,
        );
        if (current == null) return;

        await AwesomeNotifications().createNotification(
          content: _buildBannerContent(current),
        );
      }

      // Schedule the next transition to replace ID 500 in-place even if the
      // app process is killed before the next prayer arrives.
      final transitions = PrayerNotificationPlanner.planPersistentTransitions(
        days: [todayInput, tomorrowInput],
        now: now,
        isArabic: isArabic,
      );
      if (transitions.isNotEmpty) {
        final next = transitions.first;
        await AwesomeNotifications().createNotification(
          content: _buildBannerContent(next, scheduled: true),
          schedule: NotificationCalendar.fromDate(
            date: next.triggerAt,
            preciseAlarm: true,
            allowWhileIdle: true,
          ),
        );
      }
    } catch (e) {
      log('❌ Error updating persistent prayer notification: $e');
    }
  }

  NotificationContent _buildBannerContent(
    PlannedPersistentBanner banner, {
    bool scheduled = false,
  }) {
    return NotificationContent(
      id: persistentNotificationId,
      payload: scheduled ? _transitionPayload : null,
      channelKey: _persistentChannelId,
      title: banner.title,
      body: banner.body,
      category: NotificationCategory.Status,
      notificationLayout: NotificationLayout.BigText,
      locked: true,
      autoDismissible: false,
      wakeUpScreen: false,
      displayOnBackground: true,
      displayOnForeground: true,
      icon: 'resource://drawable/ic_notification',
    );
  }

  DailyPrayerScheduleInput _buildDayInput({
    required PrayerScheduleSource source,
    required DateTime date,
    required String? city,
    required bool isArabic,
  }) {
    final hijri = UnifiedPrayerTimesRepository.gregorianToHijri(date);
    final hijriMonth = hijri['month'] ?? 1;
    final hijriStr = isArabic
        ? '${hijri['day']} ${UnifiedPrayerTimesRepository.getHijriMonthArabic(hijriMonth)} ${hijri['year']}'
        : '${hijri['day']} ${UnifiedPrayerTimesRepository.getHijriMonthEnglish(hijriMonth)} ${hijri['year']}';
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final gregorianStr = '${date.day} ${monthsEn[date.month - 1]} ${date.year}';

    return source.day(
      date,
      city: city,
      hijriDate: hijriStr,
      gregorianDate: gregorianStr,
    );
  }

  bool get isRunning => _isRunning;
}
