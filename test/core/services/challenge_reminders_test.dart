import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/features/settings/data/repos/preferences_repo_impl.dart';
import 'package:furqan/features/settings/domain/profile_settings_repo.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/core/services/challenge_reminders.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications/awesome_notifications_empty.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;

class _Profile extends Fake implements ProfileSettingsRepository {}

class _Notifications extends AwesomeNotificationsEmpty {
  bool allowed = true;
  bool returnsFalseAfterSaving = false;
  bool oneShot = false;

  @override
  Future<List<NotificationModel>> listScheduledNotifications() async => [
    for (final post in posts)
      NotificationModel(
        content: post.content,
        schedule: oneShot
            ? NotificationCalendar(
                hour: post.schedule!.hour,
                minute: 0,
                second: 0,
              )
            : post.schedule,
      ),
  ];

  @override
  Future<bool> isNotificationAllowed() async => allowed;

  final cancelled = <int>[];
  int? failAt;

  @override
  Future<void> cancel(int id) async {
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
    if (posts.length == failAt) {
      return false;
    }
    posts.add((content: content, schedule: schedule as NotificationCalendar?));
    return !returnsFalseAfterSaving;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Challenge reminders repeat each day', () async {
    tz_data.initializeTimeZones();
    SharedPreferences.setMockInitialValues({});
    final n = _Notifications();
    AwesomeNotificationsPlatform.instance = n;
    addTearDown(AwesomeNotificationsPlatform.resetInstance);
    await ChallengeReminders().scheduleDailyChallengeReminders();
    expect(n.posts.map((e) => e.content.id), [101, 102, 103]);
    expect(n.posts.map((e) => e.schedule!.repeats), [true, true, true]);
  });
  test(
    'refresh replaces by ID, reports refusal and still supports opt-out',
    () async {
      tz_data.initializeTimeZones();
      SharedPreferences.setMockInitialValues({});
      final n = _Notifications()..failAt = 1;
      AwesomeNotificationsPlatform.instance = n;
      addTearDown(AwesomeNotificationsPlatform.resetInstance);
      final reminders = ChallengeReminders();
      await expectLater(
        reminders.scheduleDailyChallengeReminders(),
        throwsStateError,
      );
      expect(n.cancelled, isEmpty);
      n.failAt = null;
      n.posts.clear();
      await reminders.scheduleDailyChallengeReminders(isArabic: true);
      expect(n.posts.map((p) => p.schedule!.hour), [9, 18, 21]);
      expect(
        n.posts.every((p) => p.content.payload?['route'] == 'challenges'),
        isTrue,
      );
      await reminders.setChallengeRemindersEnabled(false);
      expect(n.cancelled, [101, 102, 103]);
      await reminders.scheduleDailyChallengeReminders();
      expect(n.posts, hasLength(3));
    },
  );

  test(
    'settings require opt-in, roll back a partial schedule and persist a retry',
    () async {
      tz_data.initializeTimeZones();
      SharedPreferences.setMockInitialValues({
        'daily_challenges_notifications': true,
        'challenge_reminders_enabled': true,
        'locale': 'ar',
      });
      final n = _Notifications()..failAt = 1;
      AwesomeNotificationsPlatform.instance = n;
      addTearDown(AwesomeNotificationsPlatform.resetInstance);
      final settings = SettingsLocalRepositoryImpl(
        await SharedPreferences.getInstance(),
      );
      final c = SettingsCubit(_Profile(), settings, NotificationService());
      addTearDown(c.close);
      expect(
        (await settings.getPreferences()).dailyChallengesNotifications,
        isFalse,
      );
      await c.updatePreferences(dailyChallengesNotifications: true);
      expect(c.state.error, 'challenge_alert_update_failed');
      expect(c.state.preferences.dailyChallengesNotifications, isFalse);
      expect(n.cancelled, [101, 102, 103]);
      n.posts.clear();
      n.failAt = null;
      await c.updatePreferences(dailyChallengesNotifications: true);
      expect(n.posts, hasLength(3));
      expect(n.posts.first.content.title, contains('تذكير'));
      expect(
        (await settings.getPreferences()).dailyChallengesNotifications,
        isTrue,
      );
      expect(c.state.error, isNull);
      await c.updatePreferences(dailyChallengesNotifications: false);
      expect(
        (await settings.getPreferences()).dailyChallengesNotifications,
        isFalse,
      );
      expect(n.cancelled, [101, 102, 103, 101, 102, 103]);
    },
  );
  test('denied permission keeps challenge reminders off', () async {
    SharedPreferences.setMockInitialValues({});
    final n = _Notifications()..allowed = false;
    AwesomeNotificationsPlatform.instance = n;
    addTearDown(AwesomeNotificationsPlatform.resetInstance);
    final settings = SettingsLocalRepositoryImpl(
      await SharedPreferences.getInstance(),
    );
    final c = SettingsCubit(_Profile(), settings, NotificationService());
    addTearDown(c.close);
    await c.updatePreferences(dailyChallengesNotifications: true);
    expect(c.state.error, 'challenge_alert_update_failed');
    expect(n.posts, isEmpty);
    expect(
      (await settings.getPreferences()).dailyChallengesNotifications,
      isFalse,
    );
  });

  test('opt-out queued during refresh cancels every scheduled ID', () async {
    tz_data.initializeTimeZones();
    SharedPreferences.setMockInitialValues({'notifications_challenges': true});
    final n = _Notifications();
    AwesomeNotificationsPlatform.instance = n;
    addTearDown(AwesomeNotificationsPlatform.resetInstance);
    final reminders = ChallengeReminders();
    await Future.wait([
      reminders.scheduleDailyChallengeReminders(),
      reminders.setChallengeRemindersEnabled(false),
      reminders.scheduleDailyChallengeReminders(),
    ]);
    expect(n.posts, hasLength(3));
    expect(n.cancelled, [101, 102, 103]);
    expect(await reminders.areChallengeRemindersEnabled(), isFalse);
  });

  test(
    'Android false requires a matching recurring calendar, not just the ID',
    () async {
      tz_data.initializeTimeZones();
      SharedPreferences.setMockInitialValues({});
      final n = _Notifications()..returnsFalseAfterSaving = true;
      AwesomeNotificationsPlatform.instance = n;
      addTearDown(AwesomeNotificationsPlatform.resetInstance);
      final reminders = ChallengeReminders();
      await reminders.scheduleDailyChallengeReminders();
      expect(n.posts, hasLength(3));
      n.oneShot = true;
      await expectLater(
        reminders.scheduleDailyChallengeReminders(),
        throwsStateError,
      );
    },
  );
}
