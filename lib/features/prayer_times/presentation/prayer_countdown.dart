import 'package:furqan/core/utils/localization_utils.dart';

String formatPrayerCountdown(Duration remaining, {required bool isArabic}) {
  final hours = remaining.inHours;
  final minutes = remaining.inMinutes % 60;
  final seconds = remaining.inSeconds % 60;
  final text = [
    if (hours > 0) "$hours ${isArabic ? 'س' : 'h'}",
    if (hours > 0 || minutes > 0) "$minutes ${isArabic ? 'د' : 'm'}",
    "$seconds ${isArabic ? 'ث' : 's'}",
  ].join(' ');
  return isArabic ? toArabicDigits(text) : text;
}
