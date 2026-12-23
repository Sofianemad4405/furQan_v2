import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/features/home_widget/presentation/glassy_prayer_home_widget.dart';
import 'package:furqan/features/home_widget/services/prayer_widget_schedule.dart';

void main() {
  group('PrayerWidgetSchedule', () {
    test('builds sorted future timestamps across today and tomorrow', () {
      final now = DateTime(2026, 12, 16, 16, 0);
      final days = [
        DailyPrayerScheduleInput(
          date: DateTime(2026, 12, 16),
          fajr: '05:10',
          dhuhr: '12:00',
          asr: '15:15',
          maghrib: '17:30',
          isha: '18:55',
        ),
        DailyPrayerScheduleInput(
          date: DateTime(2026, 12, 17),
          fajr: '05:11',
          dhuhr: '12:01',
          asr: '15:16',
          maghrib: '17:31',
          isha: '18:56',
        ),
      ];

      final prayers = PrayerWidgetSchedule.upcomingPrayers(
        now: now,
        days: days,
      );
      final upcoming = prayers
          .map((p) => p.date.millisecondsSinceEpoch)
          .toList();

      // Today: Maghrib + Isha (2), Tomorrow: all 5 => 7 sorted timestamps.
      expect(upcoming.length, 7);
      expect(
        upcoming.first,
        DateTime(2026, 12, 16, 17, 30).millisecondsSinceEpoch,
      );
      expect(
        upcoming.last,
        DateTime(2026, 12, 17, 18, 56).millisecondsSinceEpoch,
      );

      // Simulate Maghrib passing at 17:30:01 -> rolls directly to Isha.
      final afterMaghrib = PrayerWidgetSchedule.nextTimestampFromList(
        upcoming,
        nowMs: DateTime(2026, 12, 16, 17, 30, 1).millisecondsSinceEpoch,
      );
      expect(
        afterMaghrib,
        DateTime(2026, 12, 16, 18, 55).millisecondsSinceEpoch,
      );

      // Simulate Isha passing -> rolls directly to tomorrow's Fajr.
      final afterIsha = PrayerWidgetSchedule.nextTimestampFromList(
        upcoming,
        nowMs: DateTime(2026, 12, 16, 18, 55, 1).millisecondsSinceEpoch,
      );
      expect(afterIsha, DateTime(2026, 12, 17, 5, 11).millisecondsSinceEpoch);
      final nextPrayer = PrayerWidgetSchedule.upcomingPrayers(
        now: DateTime(2026, 12, 16, 18, 55, 1),
        days: days,
      ).first;
      expect(nextPrayer, (
        name: 'Fajr',
        time: '05:11',
        date: DateTime(2026, 12, 17, 5, 11),
      ));
    });

    test('formats Hijri and Gregorian dual dates in Arabic and English', () {
      final date = DateTime(2026, 12, 16);

      final ar = PrayerWidgetSchedule.formatDualDate(date, isArabic: true);
      expect(ar.hijri, contains('هـ'));
      expect(ar.gregorian, contains('ديسمبر'));
      expect(ar.gregorian, contains('٢٠٢٦'));
      expect(ar.combined, '${ar.hijri} · ${ar.gregorian}');

      final en = PrayerWidgetSchedule.formatDualDate(date, isArabic: false);
      expect(en.hijri, contains('AH'));
      expect(en.gregorian, '16 Dec 2026');
      expect(en.combined, '${en.hijri} · ${en.gregorian}');
    });
  });

  testWidgets(
    'GlassyPrayerHomeWidget renders Hijri and Gregorian dates without overflow',
    (tester) async {
      final widget = GlassyPrayerHomeWidget.demo(isArabic: true);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: widget)),
        ),
      );

      expect(find.textContaining(widget.hijriDate), findsOneWidget);
      expect(find.textContaining(widget.gregorianDate), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
