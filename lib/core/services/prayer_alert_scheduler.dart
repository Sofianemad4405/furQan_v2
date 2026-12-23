import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adhan_service.dart';
import 'notification_delivery.dart';
import 'prayer_notification_planner.dart';
import 'prayer_schedule_source.dart';

/// Owns the prayer and wake-up alarm ID ranges, including legacy installs.
class PrayerAlertScheduler {
  static const prePrayerChannelId = 'pre_prayer_notifications';
  static const _prayerChannelVersion = 'v5';
  static const _prayerNotificationsEnabledKey = 'prayer_notifications_enabled';
  final _adhanService = AdhanService();

  // All callers share the same native IDs. A failed request must reach its
  // caller without preventing the next refresh from running.
  Future<void> _pending = Future.value();

  Future<void> _serialize(Future<void> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.catchError((Object error, StackTrace stack) {
      log('Prayer alert update failed', error: error, stackTrace: stack);
    });
    return result;
  }

  /// Trigger an instant Adhan notification (e.g. for testing or app open)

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
    await scheduleNotification(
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

  static const String _fajrAlarmEnabledKey = 'fajr_alarm_enabled';
  static const String _fajrAlarmOffsetMinutesKey = 'fajr_alarm_offset_minutes';

  Future<bool> isFajrAlarmEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_fajrAlarmEnabledKey) ?? false;
  }

  Future<int> getFajrAlarmOffsetMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_fajrAlarmOffsetMinutesKey) ?? 15;
  }

  Future<void> setFajrAlarmSettings({
    required bool enabled,
    required int offsetMinutes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fajrAlarmEnabledKey, enabled);
    await prefs.setInt(_fajrAlarmOffsetMinutesKey, offsetMinutes.clamp(0, 60));
    await _applySetting(enabled, fajr: true);
  }

  /// Schedules offline prayer notifications across the next [days] days using
  /// coordinates and time overrides. Call on startup and when the user
  /// changes the Adhan voice.
  Future<void> scheduleMultiDayPrayerNotifications({
    int days = PrayerNotificationPlanner.maxPlannedDays,
    bool? isArabic,
    PrayerTimesForDay? today,
  }) => _serialize(() => _refresh(days, isArabic, today));

  Future<void> _refresh(
    int days,
    bool? isArabic,
    PrayerTimesForDay? today,
  ) async {
    RangeError.checkValueInInterval(
      days,
      1,
      PrayerNotificationPlanner.maxPlannedDays,
    );
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_prayerNotificationsEnabledKey) ?? true;
    final fajrAlarmEnabled = prefs.getBool(_fajrAlarmEnabledKey) ?? false;
    final fajrAlarmOffset = prefs.getInt(_fajrAlarmOffsetMinutesKey) ?? 15;
    if (!enabled && !fajrAlarmEnabled) {
      await _cancelExcept(const {});
      return;
    }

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
      today: today,
      days: days,
      includeRegularPrayers: enabled,
      fajrAlarmEnabled: fajrAlarmEnabled,
      fajrAlarmOffsetMinutes: fajrAlarmOffset,
    );
    log('✅ Multi-day offline prayer notifications scheduled ($days days)');
  }

  Future<void> _scheduleUpcomingDaysOffline({
    required SharedPreferences prefs,
    required DateTime now,
    required bool isArabic,
    required String channelId,
    required String adhanReciterId,
    PrayerTimesForDay? today,
    int days = PrayerNotificationPlanner.maxPlannedDays,
    bool includeRegularPrayers = true,
    bool fajrAlarmEnabled = false,
    int fajrAlarmOffsetMinutes = 15,
  }) async {
    final dayInputs = PrayerScheduleSource(
      prefs,
    ).daysFrom(now, count: days, today: today);
    for (final day in dayInputs) {
      for (final (key, time) in day.prayers) {
        if ((includeRegularPrayers || key == 'fajr') &&
            PrayerNotificationPlanner.parsePrayerTime(day.date, time) == null) {
          throw FormatException('Invalid prayer time for $key');
        }
      }
    }
    final alerts = PrayerNotificationPlanner.planPrayerAlerts(
      days: dayInputs,
      now: now,
      includeRegularPrayers: includeRegularPrayers,
      fajrAlarmEnabled: fajrAlarmEnabled,
      fajrAlarmOffsetMinutes: fajrAlarmOffsetMinutes,
    );

    final verification = ScheduleVerification();
    for (final alert in alerts) {
      final prayerName = PrayerNotificationPlanner.localizedPrayerName(
        alert.prayerKey,
        isArabic,
      );
      switch (alert.kind) {
        case PrayerAlertKind.beforeFiveMin:
          final msg = _getPrayerBeforeMessage(alert.prayerKey, isArabic);
          await scheduleNotification(
            id: alert.id,
            verification: verification,
            title: msg['title']!,
            body: msg['body']!,
            scheduledDate: alert.scheduledAt,
            channelId: prePrayerChannelId,
            payload: 'prayer_before_${alert.prayerKey}',
            prayerName: '$prayerName (Before)',
            isAdhan: false,
            isArabic: isArabic,
          );
        case PrayerAlertKind.atTimeAdhan:
          final msg = _getPrayerAtTimeMessage(alert.prayerKey, isArabic);
          await scheduleNotification(
            id: alert.id,
            verification: verification,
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
          await scheduleNotification(
            id: alert.id,
            verification: verification,
            title: isArabic
                ? 'تذكير بأذكار ما بعد الصلاة'
                : 'Post-Prayer Adhkar Reminder',
            body: isArabic
                ? 'لا تنسَ أذكار ما بعد صلاة $prayerName - اضغط للوصول إلى الأذكار'
                : 'Don\'t forget your post-$prayerName adhkar - Tap to view adhkar',
            scheduledDate: alert.scheduledAt,
            channelId: prePrayerChannelId,
            payload: 'adhkar_25',
            prayerName: '$prayerName (Adhkar)',
            isArabic: isArabic,
          );
        case PrayerAlertKind.fajrAlarm:
          final offsetLabel = fajrAlarmOffsetMinutes == 0
              ? (isArabic ? 'حان وقت الفجر' : 'Time for Fajr')
              : (isArabic
                    ? 'باقي $fajrAlarmOffsetMinutes دقيقة على صلاة الفجر'
                    : '$fajrAlarmOffsetMinutes minutes until Fajr');
          await scheduleNotification(
            id: alert.id,
            verification: verification,
            title: isArabic ? 'منبّه صلاة الفجر' : 'Fajr Wake-Up Alarm',
            body: isArabic
                ? '$offsetLabel - الصلاة خير من النوم'
                : '$offsetLabel - Prayer is better than sleep',
            scheduledDate: alert.scheduledAt,
            channelId: channelId,
            payload: 'fajr_alarm',
            prayerName: 'Fajr (Alarm)',
            isAdhan: true,
            isArabic: isArabic,
            adhanReciterId: adhanReciterId,
          );
      }
    }

    await verification.verify();
    // Posting with the same ID replaces an existing schedule. Never clear
    // working alarms before the platform has accepted the whole plan.
    await _cancelExcept(alerts.map((alert) => alert.id).toSet());
  }

  Future<void> cancelPrayerNotifications() =>
      _serialize(() => _cancelExcept(const {}));

  static final _legacyIds = [
    for (final base in [0, 10, 20])
      for (var n = 1; n <= 5; n++) base + n,
  ];

  Future<void> _cancelExcept(Set<int> keep) async {
    final ids = [
      ..._legacyIds,
      ...PrayerNotificationPlanner.allScheduledPrayerIds(),
    ];
    for (final id in ids) {
      if (!keep.contains(id)) await AwesomeNotifications().cancel(id);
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

  /// Enable/disable prayer notifications

  Future<void> setPrayerNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getBool(_prayerNotificationsEnabledKey) ?? true;
    await prefs.setBool(_prayerNotificationsEnabledKey, enabled);
    if (previous == enabled) return;

    // Regular prayer alerts and the Fajr wake-up alarm are independent
    // settings that share one ID range, so re-plan from both instead of
    // cancelling everything (which would silently drop the Fajr alarm).
    await _applySetting(enabled, fajr: false);
    if (!enabled) {
      log('🔕 Prayer notifications disabled by user');
    }
  }

  Future<void> _applySetting(bool enabled, {required bool fajr}) =>
      _serialize(() async {
        try {
          await _refresh(PrayerNotificationPlanner.maxPlannedDays, null, null);
        } catch (_) {
          // Disabling one type must work even if the other cannot be posted.
          if (!enabled) {
            final keep = PrayerNotificationPlanner.allScheduledPrayerIds()
                .where(
                  (id) =>
                      (id >= PrayerNotificationPlanner.fajrAlarmIdBase) != fajr,
                )
                .toSet();
            if (fajr) keep.addAll(_legacyIds);
            await _cancelExcept(keep);
          }
          rethrow;
        }
      });

  /// Check if prayer notifications are enabled

  Future<bool> arePrayerNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prayerNotificationsEnabledKey) ?? true;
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
}
