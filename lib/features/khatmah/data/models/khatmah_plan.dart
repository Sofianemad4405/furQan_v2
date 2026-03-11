import 'dart:convert';

class KhatmahPlan {
  static const int totalQuranPages = 604;

  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 122, 142, 162, 182, 202, 222, 242, 262, 282, 302, 322, 342, 362, 382, 402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  final int startPage;
  final int currentPage;
  final int pagesPerDay;
  final int totalDays;
  final int currentDay;
  final DateTime startDate;

  static int getJuzFromPage(int page) {
    if (page < 1) return 1;
    if (page >= 604) return 30;
    for (int i = 0; i < juzStartPages.length; i++) {
      if (page < juzStartPages[i]) {
        return i;
      }
    }
    return 30;
  }

  final bool completed;
  final DateTime? lastReadDate;
  final int? reminderHour;
  final int? reminderMinute;
  
  final bool isJuzBased;
  final int juzPerDay;
  final List<int> completedJuzs;
  final List<int> activeJuzs;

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
    this.juzPerDay = 1,
    this.completedJuzs = const [],
    this.activeJuzs = const [],
  });

  factory KhatmahPlan.fromDays(
    int days, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
    int juzPerDay = 1,
  }) {
    final pagesPerDay = (totalQuranPages / days).ceil();
    return KhatmahPlan(
      startPage: 1,
      currentPage: 1,
      pagesPerDay: pagesPerDay,
      totalDays: days,
      currentDay: 1,
      startDate: DateTime.now(),
      completed: false,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
      juzPerDay: juzPerDay,
    );
  }

  factory KhatmahPlan.fromPagesPerDay(
    int pagesPerDay, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
    int juzPerDay = 1,
  }) {
    final days = (totalQuranPages / pagesPerDay).ceil();
    return KhatmahPlan(
      startPage: 1,
      currentPage: 1,
      pagesPerDay: pagesPerDay,
      totalDays: days,
      currentDay: 1,
      startDate: DateTime.now(),
      completed: false,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
      juzPerDay: juzPerDay,
    );
  }

  /// Today's start page (inclusive).
  int get todayStartPage {
    if (isJuzBased && activeJuzs.isNotEmpty) {
      final firstJuz = activeJuzs.first;
      return juzStartPages[(firstJuz - 1).clamp(0, 29)];
    }
    final start = startPage + (currentDay - 1) * pagesPerDay;
    return start.clamp(1, totalQuranPages);
  }

  /// Today's end page (inclusive).
  int get todayEndPage {
    if (isJuzBased && activeJuzs.isNotEmpty) {
      final lastJuz = activeJuzs.last;
      return getJuzEndPage(lastJuz);
    }
    final end = todayStartPage + pagesPerDay - 1;
    return end.clamp(1, totalQuranPages);
  }

  static int getJuzStartPage(int juz) {
    return juzStartPages[(juz - 1).clamp(0, 29)];
  }

  static int getJuzEndPage(int juz) {
    final idx = (juz - 1).clamp(0, 29);
    if (idx == 29) return 604;
    return juzStartPages[idx + 1] - 1;
  }

  int get pagesRead => (currentPage - startPage).clamp(0, totalQuranPages);

  int get pagesRemaining => (totalQuranPages - pagesRead).clamp(0, totalQuranPages);

  double get progress {
    if (isJuzBased) {
      return (completedJuzs.length / 30).clamp(0.0, 1.0);
    }
    return pagesRead / totalQuranPages;
  }

  int get daysRemaining {
    if (isJuzBased) {
       return ((30 - completedJuzs.length) / juzPerDay).ceil().clamp(0, 30);
    }
    return (totalDays - currentDay + 1).clamp(0, totalDays);
  }

  bool get isFinished {
    if (isJuzBased) return completedJuzs.length >= 30 || completed;
    return currentPage > totalQuranPages || completed;
  }

  KhatmahPlan completeToday() {
    if (isJuzBased) {
      return copyWith(
        currentDay: currentDay + 1,
      );
    }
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

  KhatmahPlan resetWithDays(int days) {
    return KhatmahPlan.fromDays(
      days,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
      juzPerDay: juzPerDay,
    );
  }

  KhatmahPlan resetWithPagesPerDay(int ppd) {
    return KhatmahPlan.fromPagesPerDay(
      ppd,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: false,
      juzPerDay: juzPerDay,
    );
  }

  KhatmahPlan editDays(int newTotalDays) {
    if (isJuzBased) return this; 
    final remaining = pagesRemaining;
    if (newTotalDays - currentDay + 1 <= 0) return this;
    final newPpd = (remaining / (newTotalDays - currentDay + 1)).ceil().clamp(1, totalQuranPages);
    return copyWith(pagesPerDay: newPpd, totalDays: newTotalDays);
  }

  KhatmahPlan editPagesPerDay(int newPpd) {
    if (isJuzBased) return this;
    final remaining = pagesRemaining;
    final newTotalDays = currentDay - 1 + (remaining / newPpd).ceil();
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
    int? juzPerDay,
    List<int>? completedJuzs,
    List<int>? activeJuzs,
    bool clearActiveJuzs = false,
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
      juzPerDay: juzPerDay ?? this.juzPerDay,
      completedJuzs: completedJuzs ?? this.completedJuzs,
      activeJuzs: clearActiveJuzs ? const [] : (activeJuzs ?? this.activeJuzs),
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
      'juzPerDay': juzPerDay,
      'completedJuzs': completedJuzs,
      'activeJuzs': activeJuzs,
    };
  }

  static bool _parseBool(dynamic value, {bool defaultValue = false}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is double) return value != 0.0;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return defaultValue;
  }

  factory KhatmahPlan.fromJson(Map<String, dynamic> json) {
    return KhatmahPlan(
      startPage: json['startPage'] as int? ?? 1,
      currentPage: json['currentPage'] as int,
      pagesPerDay: json['pagesPerDay'] as int,
      totalDays: json['totalDays'] as int,
      currentDay: json['currentDay'] as int,
      startDate: DateTime.parse(json['startDate'] as String),
      completed: _parseBool(json['completed']),
      lastReadDate: json['lastReadDate'] != null ? DateTime.parse(json['lastReadDate'] as String) : null,
      reminderHour: json['reminderHour'] as int?,
      reminderMinute: json['reminderMinute'] as int?,
      isJuzBased: _parseBool(json['isJuzBased']),
      juzPerDay: json['juzPerDay'] as int? ?? 1,
      completedJuzs: (json['completedJuzs'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
      activeJuzs: (json['activeJuzs'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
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
