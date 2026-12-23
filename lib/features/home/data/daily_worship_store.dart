import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

enum WorshipSlot { general, fajr, dhuhr, asr, maghrib, isha }

extension WorshipSlotLabels on WorshipSlot {
  String label(bool isArabic) {
    switch (this) {
      case WorshipSlot.general:
        return isArabic ? 'عام يومي' : 'Daily';
      case WorshipSlot.fajr:
        return isArabic ? 'الفجر' : 'Fajr';
      case WorshipSlot.dhuhr:
        return isArabic ? 'الظهر' : 'Dhuhr';
      case WorshipSlot.asr:
        return isArabic ? 'العصر' : 'Asr';
      case WorshipSlot.maghrib:
        return isArabic ? 'المغرب' : 'Maghrib';
      case WorshipSlot.isha:
        return isArabic ? 'العشاء' : 'Isha';
    }
  }
}

class DailyWorshipTask {
  final String id;
  final String titleAr;
  final String titleEn;
  final WorshipSlot slot;
  final bool pinned;
  final String? completedDate;

  const DailyWorshipTask({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.slot,
    this.pinned = false,
    this.completedDate,
  });

  String title(bool isArabic) => isArabic ? titleAr : titleEn;

  bool isCompletedOn(DateTime date) => completedDate == DailyWorshipStore.dateKey(date);

  DailyWorshipTask copyWith({
    String? titleAr,
    String? titleEn,
    WorshipSlot? slot,
    bool? pinned,
    String? completedDate,
    bool clearCompletedDate = false,
  }) {
    return DailyWorshipTask(
      id: id,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      slot: slot ?? this.slot,
      pinned: pinned ?? this.pinned,
      completedDate: clearCompletedDate
          ? null
          : (completedDate ?? this.completedDate),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titleAr': titleAr,
    'titleEn': titleEn,
    'slot': slot.name,
    'pinned': pinned,
    'completedDate': completedDate,
  };

  factory DailyWorshipTask.fromJson(Map<String, dynamic> json) {
    final slotName = json['slot'] as String? ?? 'general';
    final slot = WorshipSlot.values.firstWhere(
      (s) => s.name == slotName,
      orElse: () => WorshipSlot.general,
    );
    return DailyWorshipTask(
      id: json['id'] as String,
      titleAr: json['titleAr'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      slot: slot,
      pinned: json['pinned'] as bool? ?? false,
      completedDate: json['completedDate'] as String?,
    );
  }
}

/// Persisted store for pinned daily worship and per-prayer tasks (separate from
/// rotating daily challenges).
class DailyWorshipStore {
  static const String _storageKey = 'daily_worship_tasks_v1';

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static List<DailyWorshipTask> get defaultTasks => const [
    DailyWorshipTask(
      id: 'w_quran_wird',
      titleAr: 'الورد اليومي من القرآن',
      titleEn: 'Daily Quran Wird',
      slot: WorshipSlot.general,
      pinned: true,
    ),
    DailyWorshipTask(
      id: 'w_witr',
      titleAr: 'صلاة الوتر',
      titleEn: 'Witr Prayer',
      slot: WorshipSlot.isha,
      pinned: true,
    ),
    DailyWorshipTask(
      id: 'w_fajr_sunnah',
      titleAr: 'ركعتا سنة الفجر',
      titleEn: '2 Rak\'ahs Sunnah before Fajr',
      slot: WorshipSlot.fajr,
      pinned: true,
    ),
    DailyWorshipTask(
      id: 'w_fajr_azkar',
      titleAr: 'أذكار ما بعد صلاة الفجر',
      titleEn: 'Post-Fajr Adhkar',
      slot: WorshipSlot.fajr,
    ),
    DailyWorshipTask(
      id: 'w_dhuhr_sunnah',
      titleAr: 'السنن الرواتب للظهر (٤ قبل و٢ بعد)',
      titleEn: 'Dhuhr Sunnah (4 before, 2 after)',
      slot: WorshipSlot.dhuhr,
    ),
    DailyWorshipTask(
      id: 'w_asr_ontime',
      titleAr: 'أداء العصر في أول وقتها',
      titleEn: 'Pray Asr on time',
      slot: WorshipSlot.asr,
    ),
    DailyWorshipTask(
      id: 'w_maghrib_sunnah',
      titleAr: 'ركعتا سنة المغرب',
      titleEn: '2 Rak\'ahs Sunnah after Maghrib',
      slot: WorshipSlot.maghrib,
    ),
    DailyWorshipTask(
      id: 'w_isha_sunnah',
      titleAr: 'ركعتا سنة العشاء',
      titleEn: '2 Rak\'ahs Sunnah after Isha',
      slot: WorshipSlot.isha,
    ),
  ];

  static Future<List<DailyWorshipTask>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return List<DailyWorshipTask>.from(defaultTasks);
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => DailyWorshipTask.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List<DailyWorshipTask>.from(defaultTasks);
    }
  }

  static Future<void> save(List<DailyWorshipTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  static List<DailyWorshipTask> toggleCompletion(
    List<DailyWorshipTask> tasks,
    String id,
    DateTime now,
  ) {
    final today = dateKey(now);
    return tasks.map((t) {
      if (t.id != id) return t;
      final alreadyDone = t.completedDate == today;
      return t.copyWith(
        completedDate: alreadyDone ? null : today,
        clearCompletedDate: alreadyDone,
      );
    }).toList();
  }

  static List<DailyWorshipTask> togglePin(
    List<DailyWorshipTask> tasks,
    String id,
  ) {
    return tasks
        .map((t) => t.id == id ? t.copyWith(pinned: !t.pinned) : t)
        .toList();
  }

  static List<DailyWorshipTask> addCustom(
    List<DailyWorshipTask> tasks, {
    required String title,
    required WorshipSlot slot,
    required bool pinned,
    DateTime? now,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return tasks;
    final id = 'custom_${(now ?? DateTime.now()).microsecondsSinceEpoch}';
    return [
      ...tasks,
      DailyWorshipTask(
        id: id,
        titleAr: trimmed,
        titleEn: trimmed,
        slot: slot,
        pinned: pinned,
      ),
    ];
  }

  static List<DailyWorshipTask> remove(
    List<DailyWorshipTask> tasks,
    String id,
  ) {
    return tasks.where((t) => t.id != id).toList();
  }
}
