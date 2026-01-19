import 'dart:developer';

/// Streak calculation result
class StreakResult {
  final int currentStreak;
  final int bestStreak;
  final DateTime? lastActiveDate;
  final bool wasUpdated;

  const StreakResult({
    required this.currentStreak,
    required this.bestStreak,
    this.lastActiveDate,
    this.wasUpdated = false,
  });

  StreakResult copyWith({
    int? currentStreak,
    int? bestStreak,
    DateTime? lastActiveDate,
    bool? wasUpdated,
  }) {
    return StreakResult(
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      wasUpdated: wasUpdated ?? this.wasUpdated,
    );
  }
}

/// Centralized streak logic service.
///
/// This service is stateless and deterministic.
/// It computes streak updates based on dates only.
///
/// ### Core Rules:
/// 1. A day counts toward streak ONLY if meaningful activity occurred.
/// 2. Simply opening the app does NOT count.
/// 3. If user was active yesterday → increment streak.
/// 4. If user was active today (already) → no change.
/// 5. If user missed a day → reset streak to 1.
/// 6. bestStreak always stores the highest streak ever achieved.
class StreakService {
  const StreakService();

  /// Normalizes a DateTime to midnight (day-level comparison)
  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Calculate the difference in days between two dates
  int _daysDifference(DateTime from, DateTime to) {
    final normalizedFrom = _normalizeDate(from);
    final normalizedTo = _normalizeDate(to);
    return normalizedTo.difference(normalizedFrom).inDays;
  }

  /// Calculate streak update when user performs a meaningful activity.
  ///
  /// Parameters:
  /// - [currentStreak]: Current streak count
  /// - [bestStreak]: Best streak ever achieved
  /// - [lastActiveDate]: Last date user was active (had meaningful activity)
  /// - [activityDate]: Date of the new activity (usually today)
  ///
  /// Returns: [StreakResult] with updated values
  StreakResult calculateStreakOnActivity({
    required int currentStreak,
    required int bestStreak,
    DateTime? lastActiveDate,
    DateTime? activityDate,
  }) {
    final today = activityDate ?? DateTime.now();
    final normalizedToday = _normalizeDate(today);

    // First activity ever
    if (lastActiveDate == null) {
      log('🔥 [Streak] First activity ever - starting streak at 1');
      return StreakResult(
        currentStreak: 1,
        bestStreak: bestStreak > 1 ? bestStreak : 1,
        lastActiveDate: normalizedToday,
        wasUpdated: true,
      );
    }

    final normalizedLastActive = _normalizeDate(lastActiveDate);
    final daysDiff = _daysDifference(normalizedLastActive, normalizedToday);

    log('🔥 [Streak] Days since last activity: $daysDiff');

    if (daysDiff == 0) {
      // Same day - no streak change needed
      log('🔥 [Streak] Same day activity - no change');
      return StreakResult(
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        lastActiveDate: normalizedLastActive,
        wasUpdated: false,
      );
    } else if (daysDiff == 1) {
      // Consecutive day - increment streak
      final newStreak = currentStreak + 1;
      final newBest = newStreak > bestStreak ? newStreak : bestStreak;
      log('🔥 [Streak] Consecutive day! Streak: $currentStreak → $newStreak');
      return StreakResult(
        currentStreak: newStreak,
        bestStreak: newBest,
        lastActiveDate: normalizedToday,
        wasUpdated: true,
      );
    } else if (daysDiff > 1) {
      // Streak broken - reset to 1
      log(
        '🔥 [Streak] Streak broken (missed ${daysDiff - 1} days). Reset to 1',
      );
      return StreakResult(
        currentStreak: 1,
        bestStreak: bestStreak,
        lastActiveDate: normalizedToday,
        wasUpdated: true,
      );
    } else {
      // daysDiff < 0 means activity date is before last active (shouldn't happen)
      log('⚠️ [Streak] Activity date is before last active date - ignoring');
      return StreakResult(
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        lastActiveDate: normalizedLastActive,
        wasUpdated: false,
      );
    }
  }

  /// Check if streak is at risk (user hasn't been active today)
  bool isStreakAtRisk({
    required DateTime? lastActiveDate,
    DateTime? checkDate,
  }) {
    if (lastActiveDate == null) return false;

    final today = checkDate ?? DateTime.now();
    final daysDiff = _daysDifference(lastActiveDate, today);

    // At risk if last activity was yesterday (they need to act today)
    return daysDiff == 1;
  }

  /// Check if streak is already broken
  bool isStreakBroken({
    required DateTime? lastActiveDate,
    DateTime? checkDate,
  }) {
    if (lastActiveDate == null) return true;

    final today = checkDate ?? DateTime.now();
    final daysDiff = _daysDifference(lastActiveDate, today);

    // Broken if more than 1 day has passed
    return daysDiff > 1;
  }

  /// Check if user was active today
  bool wasActiveToday({
    required DateTime? lastActiveDate,
    DateTime? checkDate,
  }) {
    if (lastActiveDate == null) return false;

    final today = checkDate ?? DateTime.now();
    final daysDiff = _daysDifference(lastActiveDate, today);

    return daysDiff == 0;
  }
}
