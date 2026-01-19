import 'package:easy_localization/easy_localization.dart';

/// Categories for streak levels with honest, context-aware messaging.
///
/// ### Philosophy:
/// - **0 days**: Gentle encouragement, not congratulatory
/// - **1 day**: Acknowledge the start, no over-celebration
/// - **2-3 days**: Light positive reinforcement
/// - **4-6 days**: Recognition of building momentum
/// - **7-13 days**: Genuine achievement (one week+)
/// - **14-20 days**: Strong discipline emerging
/// - **21-29 days**: Habit formation territory
/// - **30+ days**: Deep commitment and spiritual growth
/// - **90+ days**: Exceptional dedication
/// - **365+ days**: Remarkable devotion
enum StreakTier {
  noStreak(0), // 0 days
  firstStep(1), // 1 day
  beginning(2), // 2-3 days
  building(4), // 4-6 days
  oneWeek(7), // 7-13 days
  twoWeeks(14), // 14-20 days
  habit(21), // 21-29 days
  oneMonth(30), // 30-59 days
  twoMonths(60), // 60-89 days
  threeMonths(90), // 90-179 days
  sixMonths(180), // 180-364 days
  oneYear(365), // 365+ days
  legendary(730); // 730+ days (2 years)

  final int minDays;
  const StreakTier(this.minDays);

  static StreakTier fromDays(int days) {
    if (days >= 730) return StreakTier.legendary;
    if (days >= 365) return StreakTier.oneYear;
    if (days >= 180) return StreakTier.sixMonths;
    if (days >= 90) return StreakTier.threeMonths;
    if (days >= 60) return StreakTier.twoMonths;
    if (days >= 30) return StreakTier.oneMonth;
    if (days >= 21) return StreakTier.habit;
    if (days >= 14) return StreakTier.twoWeeks;
    if (days >= 7) return StreakTier.oneWeek;
    if (days >= 4) return StreakTier.building;
    if (days >= 2) return StreakTier.beginning;
    if (days >= 1) return StreakTier.firstStep;
    return StreakTier.noStreak;
  }
}

/// Streak messaging with honest, context-aware messages.
///
/// These messages avoid false praise and scale appropriately with effort.
class StreakMessaging {
  const StreakMessaging._();

  /// Get the primary streak message based on current streak value.
  ///
  /// This is the main message displayed on the streak card.
  static String getMessage(int streakDays, {bool wasActiveToday = false}) {
    final tier = StreakTier.fromDays(streakDays);

    switch (tier) {
      case StreakTier.noStreak:
        return 'streak_msg_no_streak'.tr();

      case StreakTier.firstStep:
        return wasActiveToday
            ? 'streak_msg_first_step_active'.tr()
            : 'streak_msg_first_step'.tr();

      case StreakTier.beginning:
        return wasActiveToday
            ? 'streak_msg_beginning_active'.tr()
            : 'streak_msg_beginning'.tr();

      case StreakTier.building:
        return 'streak_msg_building'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.oneWeek:
        return 'streak_msg_one_week'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.twoWeeks:
        return 'streak_msg_two_weeks'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.habit:
        return 'streak_msg_habit'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.oneMonth:
        return 'streak_msg_one_month'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.twoMonths:
        return 'streak_msg_two_months'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.threeMonths:
        return 'streak_msg_three_months'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.sixMonths:
        return 'streak_msg_six_months'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.oneYear:
        return 'streak_msg_one_year'.tr(namedArgs: {'days': '$streakDays'});

      case StreakTier.legendary:
        return 'streak_msg_legendary'.tr(namedArgs: {'days': '$streakDays'});
    }
  }

  /// Get a subtitle/encouragement message for the streak.
  ///
  /// This provides additional context or motivation below the main message.
  static String getSubtitle(
    int streakDays, {
    bool wasActiveToday = false,
    bool isStreakAtRisk = false,
  }) {
    if (streakDays == 0) {
      return 'streak_sub_no_streak'.tr();
    }

    if (isStreakAtRisk && !wasActiveToday) {
      return 'streak_sub_at_risk'.tr();
    }

    if (wasActiveToday) {
      return 'streak_sub_active_today'.tr();
    }

    final tier = StreakTier.fromDays(streakDays);

    switch (tier) {
      case StreakTier.noStreak:
        return 'streak_sub_no_streak'.tr();

      case StreakTier.firstStep:
        return 'streak_sub_first_step'.tr();

      case StreakTier.beginning:
      case StreakTier.building:
        return 'streak_sub_building'.tr();

      case StreakTier.oneWeek:
      case StreakTier.twoWeeks:
        return 'streak_sub_consistent'.tr();

      case StreakTier.habit:
      case StreakTier.oneMonth:
        return 'streak_sub_habit'.tr();

      case StreakTier.twoMonths:
      case StreakTier.threeMonths:
      case StreakTier.sixMonths:
        return 'streak_sub_dedicated'.tr();

      case StreakTier.oneYear:
      case StreakTier.legendary:
        return 'streak_sub_legendary'.tr();
    }
  }

  /// Get an icon/emoji representation for the streak tier.
  static String getEmoji(int streakDays) {
    final tier = StreakTier.fromDays(streakDays);

    switch (tier) {
      case StreakTier.noStreak:
        return '🌱';
      case StreakTier.firstStep:
        return '🌿';
      case StreakTier.beginning:
        return '☀️';
      case StreakTier.building:
        return '🔥';
      case StreakTier.oneWeek:
        return '⭐';
      case StreakTier.twoWeeks:
        return '🌟';
      case StreakTier.habit:
        return '💫';
      case StreakTier.oneMonth:
        return '🏆';
      case StreakTier.twoMonths:
        return '💎';
      case StreakTier.threeMonths:
        return '👑';
      case StreakTier.sixMonths:
        return '🌙';
      case StreakTier.oneYear:
        return '☪️';
      case StreakTier.legendary:
        return '✨';
    }
  }

  /// Get motivational tips for maintaining streaks.
  static List<String> getTips() {
    return [
      'streak_tip_1'.tr(), // Read at least one ayah daily
      'streak_tip_2'.tr(), // Set a consistent time
      'streak_tip_3'.tr(), // Start small, build up
      'streak_tip_4'.tr(), // Listen while commuting
      'streak_tip_5'.tr(), // Quality over quantity
    ];
  }

  /// Get activities that count toward streak.
  static List<String> getCountingActivities() {
    return [
      'streak_activity_read'.tr(), // Reading Quran ayahs
      'streak_activity_listen'.tr(), // Listening to recitations
      'streak_activity_complete'.tr(), // Completing a surah
      'streak_activity_zikr'.tr(), // Zikr & supplications
      'streak_activity_dua'.tr(), // Making dua
    ];
  }
}

/// Fallback messages in case translations are missing.
///
/// These are used during development or if translations fail.
class StreakMessagingFallback {
  static const Map<String, String> messages = {
    // Main messages
    'streak_msg_no_streak': 'Start your spiritual journey today',
    'streak_msg_first_step': 'You took the first step yesterday',
    'streak_msg_first_step_active': "You've started your journey",
    'streak_msg_beginning': 'Building a beautiful habit',
    'streak_msg_beginning_active': 'You showed up again today',
    'streak_msg_building': '{days} days of consistent effort',
    'streak_msg_one_week': '{days} days — a full week of dedication',
    'streak_msg_two_weeks': '{days} days of growing discipline',
    'streak_msg_habit': '{days} days — a habit is forming',
    'streak_msg_one_month': '{days} days of devoted practice',
    'streak_msg_two_months': '{days} days of spiritual growth',
    'streak_msg_three_months': '{days} days — remarkable consistency',
    'streak_msg_six_months': '{days} days of unwavering commitment',
    'streak_msg_one_year': '{days} days — a year of devotion',
    'streak_msg_legendary': '{days} days — truly inspiring dedication',

    // Subtitles
    'streak_sub_no_streak': 'Every journey begins with a single step',
    'streak_sub_first_step': 'Come back tomorrow to continue',
    'streak_sub_building': 'Consistency is key to growth',
    'streak_sub_consistent': 'Your dedication is showing',
    'streak_sub_habit': 'This has become part of who you are',
    'streak_sub_dedicated': 'Your commitment is truly admirable',
    'streak_sub_legendary': 'An inspiration to others',
    'streak_sub_at_risk': "Don't forget to engage today!",
    'streak_sub_active_today': 'Streak secured for today ✓',

    // Tips
    'streak_tip_1': 'Read at least one ayah daily',
    'streak_tip_2': 'Set a consistent time for Quran',
    'streak_tip_3': 'Start small and build gradually',
    'streak_tip_4': 'Listen to recitations while commuting',
    'streak_tip_5': 'Focus on understanding, not just reading',

    // Activities
    'streak_activity_read': 'Reading Quran ayahs',
    'streak_activity_listen': 'Listening to recitations',
    'streak_activity_complete': 'Completing a surah',
    'streak_activity_zikr': 'Zikr & dhikr',
    'streak_activity_dua': 'Making dua',
  };
}
