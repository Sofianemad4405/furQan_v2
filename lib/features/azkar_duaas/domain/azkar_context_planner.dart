import 'package:furqan/features/azkar_duaas/domain/azkar_morning_evening_splitter.dart';
import 'package:furqan/features/azkar_duaas/domain/entities/azkar_category_entity.dart';

/// Time-of-day azkar window driven by Fajr, Asr, and Isha prayer times.
enum AzkarTimeSlot { morning, evening, sleep }

/// Daily reminder schedule for morning, evening, and sleep azkar.
class AzkarReminderSchedule {
  final ({int hour, int minute}) morning;
  final ({int hour, int minute}) evening;
  final ({int hour, int minute}) sleep;

  const AzkarReminderSchedule({
    required this.morning,
    required this.evening,
    required this.sleep,
  });
}

/// Pure planner for contextual azkar pinning (after Fajr, Asr, Isha) and
/// daily morning/evening/sleep notification times.
class AzkarContextPlanner {
  static const ({int hour, int minute}) fallbackMorning = (hour: 6, minute: 0);
  static const ({int hour, int minute}) fallbackEvening = (hour: 16, minute: 30);
  static const ({int hour, int minute}) fallbackSleep = (hour: 22, minute: 0);

  /// Determines which azkar slot is currently active.
  ///
  /// - Fajr .. Dhuhr: [AzkarTimeSlot.morning]
  /// - Asr .. Isha: [AzkarTimeSlot.evening]
  /// - Isha .. Fajr (wrapping midnight): [AzkarTimeSlot.sleep]
  /// - Dhuhr .. Asr: [AzkarTimeSlot.evening] (next upcoming daily set)
  static AzkarTimeSlot activeSlot({
    required DateTime now,
    String? fajr,
    String? dhuhr,
    String? asr,
    String? isha,
  }) {
    final nowMins = now.hour * 60 + now.minute;
    final fajrMins = _parseMinutes(fajr) ?? (4 * 60 + 30);
    final dhuhrMins = _parseMinutes(dhuhr) ?? (12 * 60);
    final asrMins = _parseMinutes(asr) ?? (15 * 60 + 30);
    final ishaMins = _parseMinutes(isha) ?? (20 * 60 + 30);

    if (nowMins >= fajrMins && nowMins < dhuhrMins) {
      return AzkarTimeSlot.morning;
    }
    if (nowMins >= asrMins && nowMins < ishaMins) {
      return AzkarTimeSlot.evening;
    }
    if (nowMins >= ishaMins || nowMins < fajrMins) {
      return AzkarTimeSlot.sleep;
    }
    // Between Dhuhr and Asr: surface evening azkar next, morning still pinned second.
    return AzkarTimeSlot.evening;
  }

  /// Category ID corresponding to [slot].
  static int categoryIdForSlot(AzkarTimeSlot slot) {
    switch (slot) {
      case AzkarTimeSlot.morning:
        return MorningEveningAzkarSplitter.morningCategoryId;
      case AzkarTimeSlot.evening:
        return MorningEveningAzkarSplitter.eveningCategoryId;
      case AzkarTimeSlot.sleep:
        return MorningEveningAzkarSplitter.sleepCategoryId;
    }
  }

  /// Pins the active contextual azkar category first, followed by the other
  /// two daily essential categories (morning, evening, sleep), while keeping
  /// all remaining categories in their original order.
  static List<AzkarCategoryEntity> orderCategories(
    List<AzkarCategoryEntity> categories,
    AzkarTimeSlot activeSlot,
  ) {
    final pinnedOrder = switch (activeSlot) {
      AzkarTimeSlot.morning => [
        MorningEveningAzkarSplitter.morningCategoryId,
        MorningEveningAzkarSplitter.eveningCategoryId,
        MorningEveningAzkarSplitter.sleepCategoryId,
      ],
      AzkarTimeSlot.evening => [
        MorningEveningAzkarSplitter.eveningCategoryId,
        MorningEveningAzkarSplitter.morningCategoryId,
        MorningEveningAzkarSplitter.sleepCategoryId,
      ],
      AzkarTimeSlot.sleep => [
        MorningEveningAzkarSplitter.sleepCategoryId,
        MorningEveningAzkarSplitter.morningCategoryId,
        MorningEveningAzkarSplitter.eveningCategoryId,
      ],
    };

    final pinnedSet = pinnedOrder.toSet();
    final byId = <int, AzkarCategoryEntity>{
      for (final c in categories)
        if (pinnedSet.contains(c.id)) c.id: c,
    };

    final pinned = <AzkarCategoryEntity>[
      for (final id in pinnedOrder)
        if (byId.containsKey(id)) byId[id]!,
    ];

    final rest = categories.where((c) => !pinnedSet.contains(c.id));
    return [...pinned, ...rest];
  }

  /// Computes daily notification times for Morning (20 min after Fajr),
  /// Evening (20 min after Asr), and Sleep (45 min after Isha, at least 22:00).
  static AzkarReminderSchedule computeReminderTimes({
    String? fajr,
    String? asr,
    String? isha,
  }) {
    final fajrMins = _parseMinutes(fajr);
    final asrMins = _parseMinutes(asr);
    final ishaMins = _parseMinutes(isha);

    final morning = fajrMins != null
        ? _fromMinutes(fajrMins + 20)
        : fallbackMorning;
    final evening = asrMins != null
        ? _fromMinutes(asrMins + 20)
        : fallbackEvening;

    final ({int hour, int minute}) sleep;
    if (ishaMins != null) {
      final afterIsha = ishaMins + 45;
      const tenPm = 22 * 60;
      final chosen = afterIsha > tenPm ? afterIsha : tenPm;
      sleep = _fromMinutes(chosen.clamp(0, 23 * 60 + 55));
    } else {
      sleep = fallbackSleep;
    }

    return AzkarReminderSchedule(
      morning: morning,
      evening: evening,
      sleep: sleep,
    );
  }

  static int? _parseMinutes(String? hhmm) {
    if (hhmm == null || hhmm.isEmpty) return null;
    final clean = hhmm.split(' ').first.trim();
    final parts = clean.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return hour * 60 + minute;
  }

  static ({int hour, int minute}) _fromMinutes(int totalMinutes) {
    final wrapped = totalMinutes % (24 * 60);
    return (hour: wrapped ~/ 60, minute: wrapped % 60);
  }
}
