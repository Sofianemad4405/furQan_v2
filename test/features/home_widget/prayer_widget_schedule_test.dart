import 'dart:convert';
import 'dart:ui' show PluginUtilities;

import 'package:furqan/features/home_widget/services/home_widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/features/home_widget/presentation/glassy_prayer_home_widget.dart';
import 'package:furqan/features/home_widget/services/prayer_widget_schedule.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('native widget dispatcher can resolve the refill entry point', () {
    final handle = PluginUtilities.getCallbackHandle(
      HomeWidgetService.backgroundCallback,
    );
    expect(handle, isNotNull);
    expect(
      PluginUtilities.getCallbackFromHandle(handle!),
      HomeWidgetService.backgroundCallback,
    );
  });

  test(
    'failed publication neither pins nor claims an existing widget updated',
    () async {
      SharedPreferences.setMockInitialValues({
        'custom_time_prayer_isha': '24:01',
      });
      const idsChannel = MethodChannel('com.sofiiiaaan.furqan/widget');
      const widgetChannel = MethodChannel('home_widget');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var ids = <int>[];
      final calls = <String>[];
      messenger.setMockMethodCallHandler(idsChannel, (call) async => ids);
      messenger.setMockMethodCallHandler(widgetChannel, (call) async {
        calls.add(call.method);
        return true;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(idsChannel, null);
        messenger.setMockMethodCallHandler(widgetChannel, null);
      });
      await expectLater(
        HomeWidgetService.requestPinWidget(),
        throwsFormatException,
      );
      ids = [42];
      await expectLater(
        HomeWidgetService.requestPinWidget(),
        throwsFormatException,
      );
      expect(calls, ['isRequestPinWidgetSupported']);
    },
  );

  group('PrayerWidgetSchedule', () {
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

    test('pinned city survives a GPS address refresh until unpinned', () async {
      SharedPreferences.setMockInitialValues({
        'use_default_location': true,
        'default_latitude': 30.04,
        'default_longitude': 31.24,
        'default_city': 'Cairo',
        'default_country': 'مصر',
        'user_address': <String>['Riyadh', 'Saudi Arabia'],
      });
      final prefs = await SharedPreferences.getInstance();
      expect(HomeWidgetService.widgetCity(prefs, true), 'القاهرة');
      expect(HomeWidgetService.widgetCity(prefs, false), 'Cairo');
      await prefs.setBool('use_default_location', false);
      expect(
        HomeWidgetService.widgetCity(prefs, false),
        'Riyadh, Saudi Arabia',
      );
    });

    test('an unresolved GPS fix does not display a fallback city', () async {
      SharedPreferences.setMockInitialValues({
        'use_default_location': false,
        'cached_latitude': 30.04,
        'cached_longitude': 31.24,
      });
      final prefs = await SharedPreferences.getInstance();
      expect(HomeWidgetService.widgetCity(prefs, false), isEmpty);
    });

    test('pinned coordinates never use a different GPS city', () async {
      SharedPreferences.setMockInitialValues({
        'use_default_location': true,
        'default_latitude': 30.04,
        'default_longitude': 31.24,
        'default_city': ' ',
        'default_country': 'Egypt',
        'user_address': <String>['Riyadh', 'Saudi Arabia'],
      });
      final prefs = await SharedPreferences.getInstance();
      expect(HomeWidgetService.widgetCity(prefs, false), 'Egypt');
      await prefs.remove('default_country');
      expect(HomeWidgetService.widgetCity(prefs, false), isEmpty);
      // Legacy preferences use default coordinates only without a cached pair.
      await prefs.remove('use_default_location');
      await prefs.setString('default_city', 'Cairo');
      expect(HomeWidgetService.widgetCity(prefs, false), 'Cairo');
      await prefs.setDouble('cached_latitude', 24.71);
      await prefs.setDouble('cached_longitude', 46.67);
      expect(
        HomeWidgetService.widgetCity(prefs, false),
        'Riyadh, Saudi Arabia',
      );
    });

    test('builds sorted future timestamps across today and tomorrow', () {
      final now = DateTime(2026, 12, 16, 16, 0);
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
    test('publishes localized names and exact times for two days', () {
      for (final arabic in [false, true]) {
        final schedule = HomeWidgetService.buildSchedule(days, 'Cairo', arabic);
        final json = jsonDecode(jsonEncode(schedule)) as List;
        expect(json, hasLength(2));
        expect(json.first['arabic'], arabic);
        expect(json.first['city'], 'Cairo');
        expect(json.last['start'], days.last.date.millisecondsSinceEpoch);
        final prayers = json.first['prayers'] as List;
        expect(prayers, hasLength(5));
        expect(prayers[3]['name'], arabic ? 'المغرب' : 'Maghrib');
        expect(prayers[4], {
          'name': arabic ? 'العشاء' : 'Isha',
          'time': arabic ? '٦:٥٥' : '6:55',
          'timestamp': DateTime(2026, 12, 16, 18, 55).millisecondsSinceEpoch,
        });
        expect(
          json.last['prayers'][0]['timestamp'],
          DateTime(2026, 12, 17, 5, 11).millisecondsSinceEpoch,
        );
      }
    });

    test(
      'native labels match parsed timestamps for padded and zoned input',
      () {
        final date = DateTime(2026, 12, 16);
        final day = DailyPrayerScheduleInput(
          date: date,
          fajr: '  00:05 (EET) ',
          dhuhr: '12:00(EET)',
          asr: '15:7',
          maghrib: '17:30',
          isha: '18:55',
        );
        final prayers = HomeWidgetService.buildSchedule(
          [day],
          'Cairo',
          false,
        ).single.prayers;
        expect(prayers.map((p) => p.time), [
          '12:05',
          '12:00',
          '3:07',
          '5:30',
          '6:55',
        ]);
        expect(
          prayers.first.timestamp,
          DateTime(2026, 12, 16, 0, 5).millisecondsSinceEpoch,
        );
        final next = PrayerWidgetSchedule.upcomingPrayers(
          now: date,
          days: [day],
        ).first;
        expect(next.date.millisecondsSinceEpoch, prayers.first.timestamp);
      },
    );

    test(
      'rejects an invalid second day before publishing a partial schedule',
      () {
        final invalid = DailyPrayerScheduleInput(
          date: days.last.date,
          fajr: '05:10',
          dhuhr: '12:00',
          asr: '15:00',
          maghrib: '17:30',
          isha: '24:01',
        );
        expect(
          () => HomeWidgetService.buildSchedule(
            [days.first, invalid],
            'Cairo',
            false,
          ),
          throwsFormatException,
        );
      },
    );

    test('Hijri dates advance across New Year and leap day', () {
      for (final start in [DateTime(2026, 12, 30), DateTime(2028, 2, 28)]) {
        final dates = [
          for (var offset = 0; offset < 4; offset++)
            PrayerWidgetSchedule.formatDualDate(
              DateTime(start.year, start.month, start.day + offset),
              isArabic: false,
            ).hijri,
        ];
        expect(dates.toSet(), hasLength(4));
      }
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
