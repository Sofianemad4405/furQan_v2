import 'dart:developer';
import 'dart:typed_data';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

/// Schedule a notification once at [scheduledDate], or every day at its
/// time of day when [repeatsDaily] is true.
Future<void> scheduleNotification({
  required int id,
  required String title,
  required String body,
  required DateTime scheduledDate,
  required String channelId,
  String? payload,
  String? prayerName,
  bool isAdhan = false,
  bool isArabic = false,
  String? adhanReciterId,
  bool repeatsDaily = false,
}) async {
  // A calendar with only hour/minute and `repeats: true` fires every day at
  // that time; `fromDate` fires once.
  final NotificationSchedule schedule = repeatsDaily
      ? NotificationCalendar(
          hour: scheduledDate.hour,
          minute: scheduledDate.minute,
          second: 0,
          millisecond: 0,
          repeats: true,
          preciseAlarm: true,
          allowWhileIdle: true,
        )
      : NotificationCalendar.fromDate(
          date: scheduledDate,
          preciseAlarm: true,
          allowWhileIdle: true,
        );

  // Get adhan sound path if this is an adhan notification
  String? soundSource;
  if (isAdhan && adhanReciterId != null) {
    soundSource = _getAdhanSoundPath(adhanReciterId);
    log('🔊 Using adhan sound: $soundSource');
  }

  final scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);
  final nowTZ = tz.TZDateTime.now(tz.local);

  log('🔔 Scheduling ${prayerName ?? 'Notification'}');
  log('   ID: $id');
  log('   Scheduled: $scheduledTZ');
  log('   Current: $nowTZ');
  log('   Sound: ${soundSource ?? 'default'}');

  if (scheduledTZ.isBefore(nowTZ)) {
    log('   ⚠️ WARNING: Scheduled time is in the PAST!');
  }

  final bool accepted;
  // Create / update dynamic adhan channel with the correct sound.
  // NOTE: channelId already contains the reciterId suffix
  // (e.g. 'prayer_notifications_v2_mishari'), so we use it directly
  // rather than appending again.
  if (isAdhan && adhanReciterId != null) {
    await AwesomeNotifications().setChannel(
      NotificationChannel(
        channelKey: channelId, // use as-is, no double-suffix
        channelName: 'Prayer Times ($adhanReciterId)',
        channelDescription: 'Adhan notification for prayer times',
        importance: NotificationImportance.Max,
        defaultColor: const Color(0xFF059669),
        ledColor: Colors.white,
        playSound: true,
        soundSource: soundSource,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 300]),
        enableLights: true,
        locked: false,
        criticalAlerts: false,
        defaultRingtoneType: DefaultRingtoneType.Notification,
      ),
    );

    accepted = await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: channelId,
        title: title,
        body: body,
        payload: payload != null ? {'route': payload} : null,
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
        customSound: soundSource,
        autoDismissible: true,
        locked: false,
        fullScreenIntent: false,
        wakeUpScreen: true,
        criticalAlert: false,
        backgroundColor: const Color(0xFF059669),
        color: const Color(0xFFFFFFFF),
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'stop_adhan',
          label: isArabic ? 'إيقاف الأذان' : 'Stop Adhan',
          autoDismissible: true,
          actionType: ActionType.DismissAction,
        ),
      ],
      schedule: schedule,
    );
  } else {
    // Regular notification (non-adhan)
    accepted = await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: channelId,
        title: title,
        body: body,
        payload: payload != null ? {'route': payload} : null,
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
        wakeUpScreen: false,
      ),
      schedule: schedule,
    );
  }

  if (!accepted) {
    throw StateError('Notification $id was rejected by the platform');
  }
}

/// Get the resource path for adhan sound
String _getAdhanSoundPath(String adhanReciterId) {
  // awesome_notifications uses resource:// prefix for Android raw resources
  return 'resource://raw/$adhanReciterId';
}

/// Schedule a daily repeating notification
Future<void> scheduleDailyRepeatingNotification({
  required int id,
  required String title,
  required String body,
  required int hour,
  required int minute,
  required String channelId,
  String? payload,
}) async {
  // Calculate next occurrence
  final now = DateTime.now();
  var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

  if (scheduledDate.isBefore(now)) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
  }

  await scheduleNotification(
    id: id,
    title: title,
    body: body,
    scheduledDate: scheduledDate,
    channelId: channelId,
    payload: payload,
    prayerName: 'Daily Reminder',
    repeatsDaily: true,
  );
}
