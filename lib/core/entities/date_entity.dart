import 'package:furqan/core/models/external_models/date_model.dart';

class DateEntity {
  final String readable;
  final String timestamp;
  final String arWeekDay;
  final String enWeekDay;
  // Hijri date fields
  final String? hijriDate;
  final String? hijriDay;
  final String? hijriMonthAr;
  final String? hijriMonthEn;
  final String? hijriYear;

  DateEntity({
    required this.readable,
    required this.timestamp,
    required this.arWeekDay,
    required this.enWeekDay,
    this.hijriDate,
    this.hijriDay,
    this.hijriMonthAr,
    this.hijriMonthEn,
    this.hijriYear,
  });

  /// Get formatted Hijri date string
  String getFormattedHijriDate({bool isArabic = false}) {
    if (hijriDay == null || hijriYear == null) return '';
    final month = isArabic ? hijriMonthAr : hijriMonthEn;
    return '$hijriDay $month $hijriYear';
  }

  DateModel toModel() {
    return DateModel(
      readable: readable,
      timestamp: timestamp,
      arWeekDay: arWeekDay,
      enWeekDay: enWeekDay,
      hijriDate: hijriDate,
      hijriDay: hijriDay,
      hijriMonthAr: hijriMonthAr,
      hijriMonthEn: hijriMonthEn,
      hijriYear: hijriYear,
    );
  }
}
