import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_delivery.dart';
import 'prefs.dart';

class ChallengeReminders {
  static const channelId = 'challenge_reminders';
  static const _slots = [
    (id: 101, hour: 9, en: 'Morning', ar: 'الصباح'),
    (id: 102, hour: 18, en: 'Evening', ar: 'المساء'),
    (id: 103, hour: 21, en: 'Night', ar: 'الليل'),
  ];

  // A startup refresh and a user opt-out must not interleave native writes.
  Future<void> _pending = Future.value();

  Future<void> _serialize(Future<void> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.catchError((Object error, StackTrace stack) {
      log('Challenge reminder update failed', error: error, stackTrace: stack);
    });
    return result;
  }

  Future<void> scheduleDailyChallengeReminders({bool isArabic = false}) =>
      _serialize(() async {
        final store = await SharedPreferences.getInstance();
        if (Prefs(store).challengeReminderChoice == false) return;
        await _schedule(isArabic);
      });

  Future<void> _schedule(bool isArabic) async {
    // Stable IDs replace existing schedules. Today's assigned challenges can
    // change while the app is closed, so link to the live list.
    final verification = ScheduleVerification();
    for (final slot in _slots) {
      await scheduleDailyRepeatingNotification(
        id: slot.id,
        verification: verification,
        channelId: channelId,
        hour: slot.hour,
        minute: 0,
        title: isArabic
            ? 'تذكير تحدي ${slot.ar}'
            : '${slot.en} Challenge Reminder',
        body: isArabic
            ? 'افتح التطبيق لمتابعة تحديات اليوم.'
            : "Open the app to check today's challenges.",
        payload: 'challenges',
      );
    }
    await verification.verify();
  }

  Future<void> _cancel() => Future.wait([
    for (final slot in _slots) AwesomeNotifications().cancel(slot.id),
  ]);

  Future<void> cancelChallengeReminders({bool logAsCancelled = false}) =>
      _serialize(() async {
        await _cancel();
        if (logAsCancelled) log('Challenge reminders disabled');
      });

  Future<void> setChallengeRemindersEnabled(bool enabled) =>
      _serialize(() async {
        final prefs = Prefs(await SharedPreferences.getInstance());
        if (!enabled) {
          await _cancel();
          await prefs.saveNotificationsChallenges(false);
          return;
        }

        final alreadyEnabled = prefs.notificationsChallenges;
        try {
          await _schedule(prefs.locale == 'ar');
          await prefs.saveNotificationsChallenges(true);
        } catch (_) {
          // Remove a partial first opt-in. Preserve existing alerts on refresh.
          if (!alreadyEnabled) await _cancel();
          rethrow;
        }
      });

  Future<bool> areChallengeRemindersEnabled() async =>
      Prefs(await SharedPreferences.getInstance()).notificationsChallenges;
}
