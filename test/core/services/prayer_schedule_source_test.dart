import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late PrayerScheduleSource source;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'use_default_location': true,
      'default_latitude': 24.71,
      'default_longitude': 46.67,
    });
    prefs = await SharedPreferences.getInstance();
    source = PrayerScheduleSource(prefs);
  });

  test(
    'uses the active default or a complete cached pair, never mixed keys',
    () async {
      expect(source.coordinates, (24.71, 46.67));
      await prefs.setDouble('cached_latitude', 51.5);
      await prefs.setDouble('cached_longitude', -0.12);
      expect(source.coordinates, (24.71, 46.67));
      await prefs.setBool('use_default_location', false);
      expect(source.coordinates, (51.5, -0.12));
      await prefs.remove('cached_longitude');
      await prefs.setDouble('user_latitude', 40.7);
      await prefs.setDouble('user_longitude', -74.0);
      expect(source.coordinates, (40.7, -74.0));
    },
  );

  test(
    'refresh after Fajr schedules each remaining alert exactly once',
    () async {
      final now = DateTime(2026, 12, 17, 7);
      final days = source.daysFrom(
        now,
        count: 2,
        today: (
          fajr: '05:10',
          dhuhr: '12:45',
          asr: '15:00',
          maghrib: '17:00',
          isha: '19:00',
        ),
      );
      final alerts = PrayerNotificationPlanner.planPrayerAlerts(
        days: days,
        now: now,
      );
      expect(alerts.length, 27);
      expect(
        alerts.where((a) => a.prayerKey == 'fajr').map((a) => a.kind),
        unorderedEquals(PrayerAlertKind.values),
      );
      expect(alerts.first.scheduledAt, DateTime(2026, 12, 17, 12, 40));
    },
  );

  test('uses Friday overrides for both alerts and the banner', () async {
    await prefs.setString('custom_time_prayer_dhuhr', '12:25');
    await prefs.setString('custom_time_prayer_jumuah', '13:15');
    final days = source.daysFrom(DateTime(2026, 12, 17), count: 3);
    expect(days.map((day) => day.dhuhr), ['12:25', '13:15', '12:25']);
    final banner = PrayerNotificationPlanner.buildCurrentBanner(
      today: days[1],
      now: DateTime(2026, 12, 18, 12),
      isArabic: false,
    );
    expect(banner!.nextPrayerTime, '1:15 PM');
  });
}
