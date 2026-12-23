import 'package:flutter/widgets.dart';
import 'package:furqan/core/utils/localization_utils.dart';

String prayerTimeLabel(BuildContext context, String time24) {
  final parts = time24.split(':');
  final hour = int.parse(parts[0]);
  final minute = parts[1];
  final period = hour >= 12 ? 'PM' : 'AM';
  final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

  final locale = Localizations.localeOf(context);
  if (locale.languageCode == 'ar') {
    final localizedHour = toArabicDigits(hour12.toString());
    final localizedMinute = toArabicDigits(minute);
    final localizedPeriod = period == 'AM' ? 'ص' : 'م';
    return '$localizedHour:$localizedMinute $localizedPeriod';
  }
  return '$hour12:$minute $period';
}
