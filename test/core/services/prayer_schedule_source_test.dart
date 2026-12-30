import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications/awesome_notifications_empty.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/adhan_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;

class _Notifications extends AwesomeNotificationsEmpty {
  final cancelled = <int>[];
  final operations = <String>[];
  int? failAt;
  bool returnsFalseAfterSaving = false;
  bool stale = false;
  int checks = 0;

  @override
  Future<List<NotificationModel>> listScheduledNotifications() async {
    checks++;
    return [
      for (final post in posts)
        NotificationModel(
          content: post.content,
          schedule: stale
              ? NotificationCalendar(hour: 0, repeats: true)
              : post.schedule,
        ),
    ];
  }

  bool throwOnFailure = false;

  @override
  Future<void> cancel(int id) async {
    operations.add('cancel');
    cancelled.add(id);
  }

  final posts =
      <({NotificationContent content, NotificationCalendar? schedule})>[];

  @override
  Future<bool> createNotification({
    required NotificationContent content,
    NotificationSchedule? schedule,
    List<NotificationActionButton>? actionButtons,
    Map<String, NotificationLocalization>? localizations,
  }) async {
    operations.add('post');
    if (posts.length == failAt) {
      if (throwOnFailure) throw StateError('OS refused the request');
      return false;
    }
    posts.add((content: content, schedule: schedule as NotificationCalendar?));
    return !returnsFalseAfterSaving;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(tz_data.initializeTimeZones);
  late _Notifications notifications;
  late SharedPreferences prefs;
  late PrayerScheduleSource source;

  setUp(() async {
    notifications = _Notifications();
    AwesomeNotificationsPlatform.instance = notifications;
    SharedPreferences.setMockInitialValues({
      'use_default_location': true,
      'default_latitude': 24.71,
      'default_longitude': 46.67,
    });
    prefs = await SharedPreferences.getInstance();
    source = PrayerScheduleSource(prefs);
  });
  tearDown(AwesomeNotificationsPlatform.resetInstance);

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
      await prefs.remove('user_longitude');
      expect(source.savedCoordinates, isNull);
      expect(source.coordinates, (21.4225, 39.8262));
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
        unorderedEquals([
          PrayerAlertKind.beforeFiveMin,
          PrayerAlertKind.atTimeAdhan,
          PrayerAlertKind.afterTenMinAdhkar,
        ]),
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

  test(
    'screen refresh and voice change schedule one custom Fajr per future day',
    () async {
      await prefs.setString('custom_time_prayer_fajr', '05:30');
      final service = NotificationService();
      await service.schedulePrayerNotifications(
        fajr: '05:10',
        dhuhr: '12:00',
        asr: '15:00',
        maghrib: '17:00',
        isha: '19:00',
      );
      void checkFajr(String voice) {
        final posts = notifications.posts.where(
          (p) => p.content.payload?['route'] == 'prayer_at_fajr',
        );
        expect(posts.length, inInclusiveRange(4, 5));
        expect(posts.map((p) => p.schedule!.day).toSet().length, posts.length);
        for (final post in posts) {
          expect(post.content.channelKey, endsWith(voice));
          expect((post.schedule!.hour, post.schedule!.minute), (5, 30));
        }
      }

      checkFajr('adhan_adhan_mecca');
      notifications.posts.clear();
      await AdhanService().setSelectedReciterId('adhan_abdul_basit');
      await service.scheduleMultiDayPrayerNotifications();
      checkFajr('adhan_abdul_basit');
    },
  );

  for (final throws in [false, true]) {
    test(
      'refresh reports ${throws ? "exception" : "rejection"} and never clears the old schedule first',
      () async {
        final service = NotificationService();
        notifications.failAt = 2;
        notifications.throwOnFailure = throws;
        await expectLater(
          service.scheduleMultiDayPrayerNotifications(),
          throwsStateError,
        );
        expect(notifications.cancelled, isEmpty);
        notifications.failAt = null;
        await service.scheduleMultiDayPrayerNotifications();
        expect(notifications.cancelled, isNotEmpty);
      },
    );
  }

  test(
    'verify an ambiguous Android result once for the entire prayer plan',
    () async {
      notifications.returnsFalseAfterSaving = true;
      final service = NotificationService();
      await service.scheduleMultiDayPrayerNotifications(days: 2);
      expect(notifications.posts.length, greaterThan(1));
      expect(notifications.checks, 1);
      expect(notifications.cancelled, isNotEmpty);
      notifications.cancelled.clear();
      notifications.stale = true;
      await expectLater(
        service.scheduleMultiDayPrayerNotifications(days: 2),
        throwsStateError,
      );
      expect(notifications.cancelled, isEmpty);
    },
  );

  test(
    'overlapping refreshes finish in order and cancel only obsolete IDs',
    () async {
      final service = NotificationService();
      await Future.wait([
        service.scheduleMultiDayPrayerNotifications(days: 2),
        service.scheduleMultiDayPrayerNotifications(days: 2),
      ]);
      final ids = notifications.posts.map((post) => post.content.id!).toList();
      expect(ids, isNotEmpty);
      expect(
        ids.toSet().intersection(notifications.cancelled.toSet()),
        isEmpty,
      );
      expect(
        notifications.cancelled,
        contains(PrayerNotificationPlanner.atTimeIdBase + 40),
      );
      final phases = <String>[];
      for (final operation in notifications.operations) {
        if (phases.lastOrNull != operation) phases.add(operation);
      }
      expect(phases, ['post', 'cancel', 'post', 'cancel']);
    },
  );

  test(
    'invalid plan preserves working alerts and disable still cancels all',
    () async {
      final service = NotificationService();
      await prefs.setString('custom_time_prayer_fajr', 'invalid');
      await expectLater(
        service.scheduleMultiDayPrayerNotifications(),
        throwsFormatException,
      );
      expect(notifications.operations, isEmpty);
      await service.setPrayerNotificationsEnabled(false);
      expect(
        notifications.cancelled,
        containsAll(PrayerNotificationPlanner.allScheduledPrayerIds()),
      );
      expect(notifications.posts, isEmpty);
    },
  );

  test(
    'opting out of regular alerts preserves Fajr on a failed refresh',
    () async {
      await prefs.setBool('fajr_alarm_enabled', true);
      notifications.failAt = 0;
      await expectLater(
        NotificationService().setPrayerNotificationsEnabled(false),
        throwsStateError,
      );
      expect(
        notifications.cancelled,
        contains(PrayerNotificationPlanner.atTimeIdBase),
      );
      expect(
        notifications.cancelled,
        isNot(contains(PrayerNotificationPlanner.fajrAlarmIdBase)),
      );
    },
  );

  test(
    'only a scheduled banner chains, without another immediate post',
    () async {
      final service = PrayerNotificationService();
      await service.refresh();
      expect(notifications.posts, hasLength(2));
      final current = notifications.posts.first.content;
      final next = notifications.posts.last.content;
      expect(
        PrayerNotificationService.isScheduledTransition(
          current.id,
          current.payload,
        ),
        isFalse,
      );
      expect(
        PrayerNotificationService.isScheduledTransition(next.id, next.payload),
        isTrue,
      );
      expect(
        PrayerNotificationService.isScheduledTransition(99, next.payload),
        isFalse,
      );
      notifications.posts.clear();
      await service.scheduleNextTransition();
      expect(notifications.posts.single.schedule, isNotNull);
    },
  );
}
