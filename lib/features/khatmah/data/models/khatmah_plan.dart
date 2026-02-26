import 'dart:convert';

/// Data model for Quran Khatmah (completion journey).
/// This is completely independent from the app reading progress system.
class KhatmahPlan {
  static const int totalQuranPages = 604;

  static const List<int> juzStartPages = [
    1,
    22,
    42,
    62,
    82,
    102,
    122,
    142,
    162,
    182,
    202,
    222,
    242,
    262,
    282,
    302,
    322,
    342,
    362,
    382,
    402,
    422,
    442,
    462,
    482,
    502,
    522,
    542,
    562,
    582,
  ];

  final int startPage;
  final int currentPage;
  final int pagesPerDay;
  final int totalDays;
  final int currentDay;
  final DateTime startDate;
  static int getJuzFromPage(int page) {
    if (page < 1) return 1;
    if (page >= 604) return 30; // 604 is last page
    // Find index where page >= startPage
    // juzStartPages is [1, 22, 42, ...]
    // Juz 1 starts 1. Juz 2 starts 22.
    // If page 21 -> Juz 1.
    // Binary search or linear scan (only 30 items)
    for (int i = 0; i < juzStartPages.length; i++) {
      if (page < juzStartPages[i]) {
        return i; // Previous one is the Juz (1-based index would be i)
      }
    }
    return 30;
  }

  final bool completed;
  final DateTime? lastReadDate;
  final int? reminderHour;
  final int? reminderMinute;
  final bool isJuzBased;

  /// For Juz-based plans: the 1-indexed Juz to start from (default 1).
  final int startJuz;

  const KhatmahPlan({
    this.startPage = 1,
    required this.currentPage,
    required this.pagesPerDay,
    required this.totalDays,
    required this.currentDay,
    required this.startDate,
    this.completed = false,
    this.lastReadDate,
    this.reminderHour,
    this.reminderMinute,
    this.isJuzBased = false,
    this.startJuz = 1,
  });

  /// Create a new plan from number of days.
  factory KhatmahPlan.fromDays(
    int days, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
    int startJuz = 1,
  }) {
    final startPageForPlan = isJuzBased
        ? juzStartPages[(startJuz - 1).clamp(0, 29)]
        : 1;
    final pagesPerDay = (totalQuranPages / days).ceil();
    return KhatmahPlan(
      startPage: startPageForPlan,
      currentPage: startPageForPlan,
      pagesPerDay: pagesPerDay,
      totalDays: days,
      currentDay: 1,
      startDate: DateTime.now(),
      completed: false,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
      startJuz: startJuz,
    );
  }

  /// Create a new plan from pages per day.
  factory KhatmahPlan.fromPagesPerDay(
    int pagesPerDay, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
    int startJuz = 1,
  }) {
    final startPageForPlan = isJuzBased
        ? juzStartPages[(startJuz - 1).clamp(0, 29)]
        : 1;
    final days = (totalQuranPages / pagesPerDay).ceil();
    return KhatmahPlan(
      startPage: startPageForPlan,
      currentPage: startPageForPlan,
      pagesPerDay: pagesPerDay,
      totalDays: days,
      currentDay: 1,
      startDate: DateTime.now(),
      completed: false,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
      startJuz: startJuz,
    );
  }

  /// Today's start page (inclusive).
  int get todayStartPage {
    if (isJuzBased) {
      // Offset all juz indices by (startJuz - 1) so the reading window begins
      // at the selected starting juz instead of always at juz 1.
      final juzOffset = (startJuz - 1).clamp(0, 29);
      final startJuzIndex =
          (juzOffset + ((currentDay - 1) * 30 / totalDays).floor()).clamp(
            0,
            29,
          );
      return juzStartPages[startJuzIndex];
    }
    final start = startPage + (currentDay - 1) * pagesPerDay;
    return start.clamp(1, totalQuranPages);
  }

  /// Today's end page (inclusive).
  int get todayEndPage {
    if (isJuzBased) {
      final juzOffset = (startJuz - 1).clamp(0, 29);
      final endJuzIndex =
          (juzOffset + (currentDay * 30 / totalDays).floor() - 1).clamp(0, 29);
      if (endJuzIndex == 29) return 604;
      return juzStartPages[endJuzIndex + 1] - 1;
    }
    final end = todayStartPage + pagesPerDay - 1;
    return end.clamp(1, totalQuranPages);
  }

  /// Total pages read so far.
  int get pagesRead => (currentPage - startPage).clamp(0, totalQuranPages);

  /// Pages remaining.
  int get pagesRemaining =>
      (totalQuranPages - pagesRead).clamp(0, totalQuranPages);

  /// Progress as a fraction (0.0 - 1.0).
  double get progress => pagesRead / totalQuranPages;

  /// Days remaining.
  int get daysRemaining => (totalDays - currentDay + 1).clamp(0, totalDays);

  /// Whether the plan is finished (all pages read).
  bool get isFinished => currentPage > totalQuranPages || completed;

  /// Advance to the next day after completing today's reading.
  KhatmahPlan completeToday() {
    final newPage = todayEndPage + 1;
    final newDay = currentDay + 1;

    if (newPage > totalQuranPages) {
      return copyWith(
        currentPage: totalQuranPages + 1,
        currentDay: newDay,
        completed: true,
      );
    }

    return copyWith(currentPage: newPage, currentDay: newDay);
  }

  /// Reset the plan with new parameters.
  KhatmahPlan resetWithDays(int days) {
    return KhatmahPlan.fromDays(
      days,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
    );
  }

  KhatmahPlan resetWithPagesPerDay(int ppd) {
    // If resetting with explicit pages per day, we likely want to disable Juz mode
    // unless the user specifically wants Juz mode with derived days?
    // Usually "Pages per Day" implies strictly page counts.
    return KhatmahPlan.fromPagesPerDay(
      ppd,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: false,
    );
  }

  /// Edit: recalculate remaining from current position with new days.
  KhatmahPlan editDays(int newTotalDays) {
    // For Juz based, we just update days. Logic handles the rest.
    if (isJuzBased) {
      return copyWith(totalDays: newTotalDays);
    }
    final remaining = pagesRemaining;
    final newPpd = (remaining / (newTotalDays - currentDay + 1)).ceil().clamp(
      1,
      totalQuranPages,
    );
    return copyWith(pagesPerDay: newPpd, totalDays: newTotalDays);
  }

  /// Edit: recalculate remaining from current position with new pages per day.
  KhatmahPlan editPagesPerDay(int newPpd) {
    final remaining = pagesRemaining;
    final newTotalDays = currentDay - 1 + (remaining / newPpd).ceil();
    // Switching to explicit pages per day turns off Juz mode?
    // Let's assume yes, as "Pages Per Day" is the specific setting.
    return copyWith(
      pagesPerDay: newPpd,
      totalDays: newTotalDays,
      isJuzBased: false,
    );
  }

  KhatmahPlan copyWith({
    int? startPage,
    int? currentPage,
    int? pagesPerDay,
    int? totalDays,
    int? currentDay,
    DateTime? startDate,
    bool? completed,
    DateTime? lastReadDate,
    int? reminderHour,
    int? reminderMinute,
    bool? isJuzBased,
    int? startJuz,
  }) {
    return KhatmahPlan(
      startPage: startPage ?? this.startPage,
      currentPage: currentPage ?? this.currentPage,
      pagesPerDay: pagesPerDay ?? this.pagesPerDay,
      totalDays: totalDays ?? this.totalDays,
      currentDay: currentDay ?? this.currentDay,
      startDate: startDate ?? this.startDate,
      completed: completed ?? this.completed,
      lastReadDate: lastReadDate ?? this.lastReadDate,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      isJuzBased: isJuzBased ?? this.isJuzBased,
      startJuz: startJuz ?? this.startJuz,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startPage': startPage,
      'currentPage': currentPage,
      'pagesPerDay': pagesPerDay,
      'totalDays': totalDays,
      'currentDay': currentDay,
      'startDate': startDate.toIso8601String(),
      'completed': completed,
      'lastReadDate': lastReadDate?.toIso8601String(),
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'isJuzBased': isJuzBased,
      'startJuz': startJuz,
    };
  }

  factory KhatmahPlan.fromJson(Map<String, dynamic> json) {
    return KhatmahPlan(
      startPage: json['startPage'] as int? ?? 1,
      currentPage: json['currentPage'] as int,
      pagesPerDay: json['pagesPerDay'] as int,
      totalDays: json['totalDays'] as int,
      currentDay: json['currentDay'] as int,
      startDate: DateTime.parse(json['startDate'] as String),
      completed: json['completed'] as bool? ?? false,
      lastReadDate: json['lastReadDate'] != null
          ? DateTime.parse(json['lastReadDate'] as String)
          : null,
      reminderHour: json['reminderHour'] as int?,
      reminderMinute: json['reminderMinute'] as int?,
      isJuzBased: json['isJuzBased'] as bool? ?? false,
      startJuz: json['startJuz'] as int? ?? 1,
    );
  }

  String encode() => jsonEncode(toJson());

  static KhatmahPlan? decode(String? source) {
    if (source == null || source.isEmpty) return null;
    try {
      return KhatmahPlan.fromJson(jsonDecode(source) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  String toString() =>
      'KhatmahPlan(day $currentDay/$totalDays, page $currentPage, $pagesPerDay/day, ${(progress * 100).toStringAsFixed(1)}%)';
}
