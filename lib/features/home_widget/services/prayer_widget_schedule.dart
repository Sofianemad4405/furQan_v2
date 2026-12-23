import 'package:furqan/core/services/prayer_notification_planner.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';

typedef ScheduledWidgetPrayer = ({String name, String time, DateTime date});

/// Pure helpers for the home-screen prayer widget schedule and dual
/// Hijri + Gregorian date formatting.
class PrayerWidgetSchedule {
  static const List<String> _gregorianMonthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _gregorianMonthsEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Builds the shared schedule for the widget label and native countdown.
  static List<ScheduledWidgetPrayer> upcomingPrayers({
    required DateTime now,
    required List<DailyPrayerScheduleInput> days,
  }) {
    final prayers = <ScheduledWidgetPrayer>[];

    for (final day in days) {
      final times = {
        'Fajr': day.fajr,
        'Dhuhr': day.dhuhr,
        'Asr': day.asr,
        'Maghrib': day.maghrib,
        'Isha': day.isha,
      };
      for (final entry in times.entries) {
        final date = _parseTimeOnDate(day.date, entry.value);
        if (date != null && date.isAfter(now)) {
          prayers.add((name: entry.key, time: entry.value, date: date));
        }
      }
    }

    prayers.sort((a, b) => a.date.compareTo(b.date));
    return prayers;
  }

  /// Resolves the next valid prayer timestamp from a persisted list,
  /// returning null if none remain more than [minLeadMs] in the future.
  static int? nextTimestampFromList(
    List<int> timestampsMs, {
    required int nowMs,
    int minLeadMs = 2000,
  }) {
    for (final ts in timestampsMs) {
      if (ts - nowMs > minLeadMs) return ts;
    }
    return null;
  }

  /// Formats both Hijri and Gregorian dates for [date].
  static ({String hijri, String gregorian, String combined}) formatDualDate(
    DateTime date, {
    required bool isArabic,
  }) {
    final hijriMap = UnifiedPrayerTimesRepository.gregorianToHijri(date);
    final hDay = hijriMap['day'] ?? 1;
    final hMonth = hijriMap['month'] ?? 1;
    final hYear = hijriMap['year'] ?? 1448;

    final hijriMonthName = isArabic
        ? UnifiedPrayerTimesRepository.getHijriMonthArabic(hMonth)
        : UnifiedPrayerTimesRepository.getHijriMonthEnglish(hMonth);

    final gregMonthName = isArabic
        ? _gregorianMonthsAr[date.month - 1]
        : _gregorianMonthsEn[date.month - 1];

    final hijriRaw = isArabic
        ? '$hDay $hijriMonthName $hYear هـ'
        : '$hDay $hijriMonthName $hYear AH';
    final gregRaw = '${date.day} $gregMonthName ${date.year}';

    final hijri = isArabic ? toArabicDigits(hijriRaw) : hijriRaw;
    final gregorian = isArabic ? toArabicDigits(gregRaw) : gregRaw;

    return (
      hijri: hijri,
      gregorian: gregorian,
      combined: '$hijri · $gregorian',
    );
  }

  static String toArabicDigits(String input) {
    const map = {
      '0': '٠',
      '1': '١',
      '2': '٢',
      '3': '٣',
      '4': '٤',
      '5': '٥',
      '6': '٦',
      '7': '٧',
      '8': '٨',
      '9': '٩',
    };
    return input.split('').map((c) => map[c] ?? c).join();
  }

  static DateTime? _parseTimeOnDate(DateTime date, String raw) {
    final clean = raw.split(' ').first.split('(').first.trim();
    final parts = clean.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}
