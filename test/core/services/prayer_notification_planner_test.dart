import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';

void main() {
  DailyPrayerScheduleInput sampleDay(DateTime date, {String? city}) {
    return DailyPrayerScheduleInput(
      date: date,
      fajr: '05:10',
      dhuhr: '12:00',
      asr: '15:15',
      maghrib: '17:45',
      isha: '19:10',
      city: city ?? 'Cairo',
      gregorianDate: '14 Dec 2026',
      hijriDate: '4 Rajab 1448',
    );
  }

  group('PrayerNotificationPlanner', () {
    test('plans multi-day future alerts with unique deterministic IDs', () {
      final day0 = DateTime(2026, 12, 14);
      final now = DateTime(2026, 12, 14, 13, 0); // After Dhuhr, before Asr
      final days = List.generate(
        5,
        (i) => sampleDay(day0.add(Duration(days: i))),
      );

      final alerts = PrayerNotificationPlanner.planPrayerAlerts(
        days: days,
        now: now,
      );

      // Day 0 has 3 remaining prayers (asr, maghrib, isha) x 3 alerts = 9
      // Days 1..4 have 5 prayers x 3 alerts = 60
      expect(alerts.length, 69);

      // All IDs must be unique and within the managed ID set.
      final ids = alerts.map((a) => a.id).toSet();
      expect(ids.length, alerts.length);
      final managed = PrayerNotificationPlanner.allScheduledPrayerIds().toSet();
      expect(managed.containsAll(ids), isTrue);

      // Every planned alert must be strictly in the future.
      for (final alert in alerts) {
        expect(alert.scheduledAt.isAfter(now), isTrue);
      }
    });

    test('builds persistent banner with next prayer time and all 5 daily times', () {
      final day0 = DateTime(2026, 12, 14);
      final now = DateTime(2026, 12, 14, 13, 0);

      final bannerAr = PrayerNotificationPlanner.buildCurrentBanner(
        today: sampleDay(day0),
        tomorrow: sampleDay(day0.add(const Duration(days: 1))),
        now: now,
        isArabic: true,
      );

      expect(bannerAr, isNotNull);
      expect(bannerAr!.nextPrayerKey, 'asr');
      expect(bannerAr.title, 'الصلاة القادمة: العصر (3:15 م)');
      expect(bannerAr.body, contains('الفجر 5:10 ص'));
      expect(bannerAr.body, contains('الظهر 12:00 م'));
      expect(bannerAr.body, contains('العصر 3:15 م'));
      expect(bannerAr.body, contains('المغرب 5:45 م'));
      expect(bannerAr.body, contains('العشاء 7:10 م'));
      expect(bannerAr.body, contains('Cairo'));
    });

    test('rolls over to tomorrow Fajr after Isha', () {
      final day0 = DateTime(2026, 12, 14);
      final day1 = DateTime(2026, 12, 15);
      final now = DateTime(2026, 12, 14, 21, 0);

      final bannerEn = PrayerNotificationPlanner.buildCurrentBanner(
        today: sampleDay(day0),
        tomorrow: DailyPrayerScheduleInput(
          date: day1,
          fajr: '05:11',
          dhuhr: '12:01',
          asr: '15:16',
          maghrib: '17:46',
          isha: '19:11',
        ),
        now: now,
        isArabic: false,
      );

      expect(bannerEn, isNotNull);
      expect(bannerEn!.nextPrayerKey, 'fajr');
      expect(bannerEn.title, 'Next Prayer: Fajr (5:11 AM)');
      expect(bannerEn.body, contains('Fajr 5:11 AM'));
    });

    test('plans persistent banner transitions at every future prayer time', () {
      final day0 = DateTime(2026, 12, 14);
      final now = DateTime(2026, 12, 14, 13, 0);
      final days = List.generate(
        3,
        (i) => sampleDay(day0.add(Duration(days: i))),
      );

      final transitions = PrayerNotificationPlanner.planPersistentTransitions(
        days: days,
        now: now,
        isArabic: false,
      );

      // Day 0: Asr (switches to Maghrib), Maghrib (switches to Isha), Isha (switches to tomorrow Fajr) = 3
      // Day 1 & Day 2: 5 each = 10 -> total 13
      expect(transitions.length, 13);
      expect(transitions.first.triggerAt, DateTime(2026, 12, 14, 15, 15));
      expect(transitions.first.nextPrayerKey, 'maghrib');
      expect(transitions[1].triggerAt, DateTime(2026, 12, 14, 17, 45));
      expect(transitions[1].nextPrayerKey, 'isha');
      expect(transitions[2].triggerAt, DateTime(2026, 12, 14, 19, 10));
      expect(transitions[2].nextPrayerKey, 'fajr');
    });

    test('plans Fajr wake-up alarm on same scheduler with offset', () {
      final day0 = DateTime(2026, 12, 14);
      final now = DateTime(2026, 12, 14, 10, 0);
      final days = List.generate(
        3,
        (i) => sampleDay(day0.add(Duration(days: i))),
      );

      final alerts = PrayerNotificationPlanner.planPrayerAlerts(
        days: days,
        now: now,
        includeRegularPrayers: false,
        fajrAlarmEnabled: true,
        fajrAlarmOffsetMinutes: 15,
      );

      // Day 0 Fajr (05:10) already passed; Day 1 & Day 2 scheduled at 04:55.
      expect(alerts.length, 2);
      expect(alerts.every((a) => a.kind == PrayerAlertKind.fajrAlarm), isTrue);
      expect(alerts[0].scheduledAt, DateTime(2026, 12, 15, 4, 55));
      expect(alerts[1].scheduledAt, DateTime(2026, 12, 16, 4, 55));
      expect(
        PrayerNotificationPlanner.allScheduledPrayerIds(),
        containsAll(alerts.map((a) => a.id)),
      );
    });
  });
}
