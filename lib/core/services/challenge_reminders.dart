import 'dart:developer';
import 'dart:math' as math;
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_delivery.dart';

class ChallengeReminders {
  static const String channelId = 'challenge_reminders';
  static const int _challenge9amId = 101;
  static const int _challenge6pmId = 102;
  static const int _challenge9pmId = 103;
  static const String _challengeRemindersEnabledKey =
      'challenge_reminders_enabled';
  // ============================================
  // DAILY CHALLENGE REMINDERS
  // ============================================

  /// Schedule daily challenge reminder notifications at 9am, 6pm, and 9pm

  Future<void> scheduleDailyChallengeReminders({bool isArabic = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_challengeRemindersEnabledKey) ?? true;

    if (!enabled) {
      log('🔔  Challenge reminders disabled by user');
      return;
    }

    // Cancel existing challenge reminders
    await cancelChallengeReminders();

    // Get random challenges for variety
    final challenges = _getRandomChallenges(3);

    // Schedule at 9:00 AM - Morning motivation
    await _scheduleDailyChallengeReminder(
      id: _challenge9amId,
      hour: 9,
      minute: 0,
      challenge: challenges[0],
      isArabic: isArabic,
      timeOfDay: isArabic ? 'الصباح' : 'Morning',
    );

    // Schedule at 6:00 PM - Evening check-in
    await _scheduleDailyChallengeReminder(
      id: _challenge6pmId,
      hour: 18,
      minute: 0,
      challenge: challenges[1],
      isArabic: isArabic,
      timeOfDay: isArabic ? 'المساء' : 'Evening',
    );

    // Schedule at 9:00 PM - Night reminder
    await _scheduleDailyChallengeReminder(
      id: _challenge9pmId,
      hour: 21,
      minute: 0,
      challenge: challenges[2],
      isArabic: isArabic,
      timeOfDay: isArabic ? 'الليل' : 'Night',
    );

    log('✅ Daily challenge reminders scheduled (9am, 6pm, 9pm)');
  }

  /// Schedule a single daily challenge reminder
  Future<void> _scheduleDailyChallengeReminder({
    required int id,
    required int hour,
    required int minute,
    required Map<String, dynamic> challenge,
    required bool isArabic,
    required String timeOfDay,
  }) async {
    try {
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      // If time has passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final challengeTitle = isArabic
          ? (challenge['title_ar'] ?? challenge['title'])
          : challenge['title'];
      final title = isArabic
          ? 'تذكير تحدي $timeOfDay'
          : '$timeOfDay Challenge Reminder';

      final body = isArabic
          ? 'لا تنسَ: $challengeTitle - افتح التطبيق لإكمال تحدياتك اليومية!'
          : 'Don\'t forget: $challengeTitle - Open the app to complete your daily challenges!';

      await scheduleNotification(
        channelId: channelId,
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        payload: 'challenge_${challenge['id']}',
      );

      log(
        '📅 Scheduled challenge reminder for $hour:${minute.toString().padLeft(2, '0')}',
      );
    } catch (e) {
      log('❌ Error scheduling challenge reminder: $e');
    }
  }

  /// Get random challenges for notifications
  List<Map<String, dynamic>> _getRandomChallenges(int count) {
    final random = math.Random();
    final shuffled = List<Map<String, dynamic>>.from(kDailyChallengesTemplates)
      ..shuffle(random);
    return shuffled.take(count).toList();
  }

  /// Cancel all challenge reminder notifications
  /// Set [logAsCancelled] to true only when user explicitly disables notifications

  Future<void> cancelChallengeReminders({bool logAsCancelled = false}) async {
    await AwesomeNotifications().cancel(_challenge9amId);
    await AwesomeNotifications().cancel(_challenge6pmId);
    await AwesomeNotifications().cancel(_challenge9pmId);
    if (logAsCancelled) {
      log('🔕 Challenge reminders cancelled (disabled by user)');
    }
  }

  /// Enable/disable challenge reminders

  Future<void> setChallengeRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_challengeRemindersEnabledKey, enabled);

    if (!enabled) {
      await cancelChallengeReminders(logAsCancelled: true);
    }
  }

  /// Check if challenge reminders are enabled

  Future<bool> areChallengeRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_challengeRemindersEnabledKey) ?? true;
  }
}
