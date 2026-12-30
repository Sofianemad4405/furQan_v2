/// Pure, testable planning logic for Adhan notifications and the persistent
/// prayer-times notification bar.
class DailyPrayerScheduleInput {
  final DateTime date;
  final String fajr;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String? city;
  final String? gregorianDate;
  final String? hijriDate;

  const DailyPrayerScheduleInput({
    required this.date,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    this.city,
    this.gregorianDate,
    this.hijriDate,
  });

  List<(String key, String time)> get prayers => [
    ('fajr', fajr),
    ('dhuhr', dhuhr),
    ('asr', asr),
    ('maghrib', maghrib),
    ('isha', isha),
  ];
}

enum PrayerAlertKind {
  beforeFiveMin,
  atTimeAdhan,
  afterTenMinAdhkar,
  fajrAlarm,
}

class PlannedPrayerAlert {
  final int id;
  final String prayerKey;
  final PrayerAlertKind kind;
  final DateTime scheduledAt;

  const PlannedPrayerAlert({
    required this.id,
    required this.prayerKey,
    required this.kind,
    required this.scheduledAt,
  });
}

class PlannedPersistentBanner {
  final DateTime triggerAt;
  final String title;
  final String body;
  final String nextPrayerKey;
  final String nextPrayerTime;

  const PlannedPersistentBanner({
    required this.triggerAt,
    required this.title,
    required this.body,
    required this.nextPrayerKey,
    required this.nextPrayerTime,
  });
}

class PrayerNotificationPlanner {
  static const int maxPlannedDays = 5;

  // Deterministic ID ranges for multi-day prayer notifications (5 days x 5 prayers).
  static const int beforeIdBase = 4100;
  static const int atTimeIdBase = 4200;
  static const int adhkarIdBase = 4300;
  static const int fajrAlarmIdBase = 4400;
  static const int persistentScheduleIdBase = 4500;

  /// All notification IDs owned by multi-day prayer scheduling so cancellation
  /// is exact and never leaks stale alarms.
  static List<int> allScheduledPrayerIds({int days = maxPlannedDays}) {
    final ids = <int>[];
    for (int d = 0; d < days; d++) {
      for (int p = 0; p < 5; p++) {
        final offset = d * 10 + p;
        ids.add(beforeIdBase + offset);
        ids.add(atTimeIdBase + offset);
        ids.add(adhkarIdBase + offset);
      }
      ids.add(fajrAlarmIdBase + d);
    }
    return ids;
  }

  /// All notification IDs owned by scheduled persistent-banner transitions.
  static List<int> allPersistentScheduleIds({int days = maxPlannedDays}) {
    final ids = <int>[];
    for (int d = 0; d < days; d++) {
      for (int p = 0; p < 5; p++) {
        ids.add(persistentScheduleIdBase + d * 10 + p);
      }
    }
    return ids;
  }

  /// Parses `"HH:mm"` or `"HH:mm (EET)"` into a [DateTime] on [date].
  static DateTime? parsePrayerTime(DateTime date, String timeString) {
    final clean = timeString.trim().split(' ').first.split('(').first;
    final parts = clean.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  /// Plans all future before-prayer, at-time Adhan, post-prayer adhkar, and
  /// optional Fajr wake-up alarm alerts across [days].
  static List<PlannedPrayerAlert> planPrayerAlerts({
    required List<DailyPrayerScheduleInput> days,
    required DateTime now,
    bool includeRegularPrayers = true,
    bool fajrAlarmEnabled = false,
    int fajrAlarmOffsetMinutes = 0,
  }) {
    final alerts = <PlannedPrayerAlert>[];
    final count = days.length < maxPlannedDays ? days.length : maxPlannedDays;
    final clampedOffset = fajrAlarmOffsetMinutes.clamp(0, 60);

    for (int d = 0; d < count; d++) {
      final day = days[d];
      final prayers = day.prayers;
      for (int p = 0; p < prayers.length; p++) {
        final (key, timeStr) = prayers[p];
        final atTime = parsePrayerTime(day.date, timeStr);
        if (atTime == null) continue;

        if (key == 'fajr' && fajrAlarmEnabled) {
          final alarmTime = atTime.subtract(Duration(minutes: clampedOffset));
          if (alarmTime.isAfter(now)) {
            alerts.add(
              PlannedPrayerAlert(
                id: fajrAlarmIdBase + d,
                prayerKey: 'fajr',
                kind: PrayerAlertKind.fajrAlarm,
                scheduledAt: alarmTime,
              ),
            );
          }
        }

        if (!includeRegularPrayers) continue;

        final offset = d * 10 + p;
        final beforeTime = atTime.subtract(const Duration(minutes: 5));
        final adhkarTime = atTime.add(const Duration(minutes: 10));

        if (beforeTime.isAfter(now)) {
          alerts.add(
            PlannedPrayerAlert(
              id: beforeIdBase + offset,
              prayerKey: key,
              kind: PrayerAlertKind.beforeFiveMin,
              scheduledAt: beforeTime,
            ),
          );
        }
        if (atTime.isAfter(now)) {
          alerts.add(
            PlannedPrayerAlert(
              id: atTimeIdBase + offset,
              prayerKey: key,
              kind: PrayerAlertKind.atTimeAdhan,
              scheduledAt: atTime,
            ),
          );
        }
        if (adhkarTime.isAfter(now)) {
          alerts.add(
            PlannedPrayerAlert(
              id: adhkarIdBase + offset,
              prayerKey: key,
              kind: PrayerAlertKind.afterTenMinAdhkar,
              scheduledAt: adhkarTime,
            ),
          );
        }
      }
    }

    return alerts;
  }

  /// Builds the current persistent notification content (title + all 5 prayer
  /// times in the body) for [now].
  static PlannedPersistentBanner? buildCurrentBanner({
    required DailyPrayerScheduleInput today,
    DailyPrayerScheduleInput? tomorrow,
    required DateTime now,
    required bool isArabic,
  }) {
    String? nextKey;
    String? nextTime;
    var activeDay = today;

    for (final (key, timeStr) in today.prayers) {
      final parsed = parsePrayerTime(today.date, timeStr);
      if (parsed != null && parsed.isAfter(now)) {
        nextKey = key;
        nextTime = _formatDisplayTime(timeStr, isArabic);
        break;
      }
    }

    if (nextKey == null) {
      // After Isha: next prayer is tomorrow's Fajr.
      activeDay = tomorrow ?? today;
      nextKey = 'fajr';
      nextTime = _formatDisplayTime(activeDay.fajr, isArabic);
    }

    return PlannedPersistentBanner(
      triggerAt: now,
      title: _formatBannerTitle(nextKey, nextTime!, isArabic),
      body: formatPrayerTimesSummary(activeDay, isArabic: isArabic),
      nextPrayerKey: nextKey,
      nextPrayerTime: nextTime,
    );
  }

  /// Plans silent updates for the persistent notification at every prayer
  /// transition over [days] so the notification bar stays accurate even when
  /// the app process is killed.
  static List<PlannedPersistentBanner> planPersistentTransitions({
    required List<DailyPrayerScheduleInput> days,
    required DateTime now,
    required bool isArabic,
  }) {
    final transitions = <PlannedPersistentBanner>[];
    final count = days.length < maxPlannedDays ? days.length : maxPlannedDays;

    for (int d = 0; d < count; d++) {
      final day = days[d];
      final nextDay = d + 1 < count ? days[d + 1] : null;
      final prayers = day.prayers;

      for (int p = 0; p < prayers.length; p++) {
        final (_, timeStr) = prayers[p];
        final transitionAt = parsePrayerTime(day.date, timeStr);
        if (transitionAt == null || !transitionAt.isAfter(now)) continue;

        // One second after this prayer starts, the next prayer becomes active.
        final probe = transitionAt.add(const Duration(seconds: 1));
        final banner = buildCurrentBanner(
          today: day,
          tomorrow: nextDay,
          now: probe,
          isArabic: isArabic,
        );
        if (banner != null) {
          transitions.add(
            PlannedPersistentBanner(
              triggerAt: transitionAt,
              title: banner.title,
              body: banner.body,
              nextPrayerKey: banner.nextPrayerKey,
              nextPrayerTime: banner.nextPrayerTime,
            ),
          );
        }
      }
    }

    return transitions;
  }

  /// Formats all 5 daily prayer times on one compact line, with optional city
  /// and dates on the second line for expanded notification view.
  static String formatPrayerTimesSummary(
    DailyPrayerScheduleInput day, {
    required bool isArabic,
  }) {
    final segments = day.prayers
        .map((entry) {
          final (key, timeStr) = entry;
          final name = localizedPrayerName(key, isArabic);
          final formatted = _formatDisplayTime(timeStr, isArabic);
          return '$name $formatted';
        })
        .join(' • ');

    final metaParts = <String>[
      if (day.city != null && day.city!.isNotEmpty) day.city!,
      if (day.hijriDate != null && day.hijriDate!.isNotEmpty) day.hijriDate!,
      if (day.gregorianDate != null && day.gregorianDate!.isNotEmpty)
        day.gregorianDate!,
    ];

    if (metaParts.isEmpty) return segments;
    return '$segments\n${metaParts.join(' • ')}';
  }

  static String localizedPrayerName(String key, bool isArabic) {
    const en = {
      'fajr': 'Fajr',
      'dhuhr': 'Dhuhr',
      'asr': 'Asr',
      'maghrib': 'Maghrib',
      'isha': 'Isha',
    };
    const ar = {
      'fajr': 'الفجر',
      'dhuhr': 'الظهر',
      'asr': 'العصر',
      'maghrib': 'المغرب',
      'isha': 'العشاء',
    };
    final normalized = key.replaceFirst('prayer_', '').toLowerCase();
    return (isArabic ? ar : en)[normalized] ?? key;
  }

  static String _formatBannerTitle(
    String prayerKey,
    String displayTime,
    bool isArabic,
  ) {
    final name = localizedPrayerName(prayerKey, isArabic);
    return isArabic
        ? 'الصلاة القادمة: $name ($displayTime)'
        : 'Next Prayer: $name ($displayTime)';
  }

  static String _formatDisplayTime(String rawTime, bool isArabic) {
    final clean = rawTime.trim().split(' ').first;
    final parts = clean.split(':');
    if (parts.length < 2) return clean;
    final hour24 = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour24 == null || minute == null) return clean;

    final isPm = hour24 >= 12;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final minStr = minute.toString().padLeft(2, '0');
    final suffix = isArabic ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '$hour12:$minStr $suffix';
  }
}
