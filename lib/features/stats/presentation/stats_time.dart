import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/utils/localization_utils.dart';

String formatArabicReadingTime(String time, BuildContext context) {
  // time is usually "2h 30m" or "45m" or "1.5h"
  if (time.contains('h')) {
    final parts = time.split(' ');
    String result = "";
    for (final part in parts) {
      if (part.contains('h')) {
        final val = double.tryParse(part.replaceAll('h', '')) ?? 0.0;
        final displayedVal = val == val.toInt() ? val.toInt() : val;
        result +=
            "${localizeNumber(displayedVal, context)} ${'prayer_h'.tr()} ";
      } else if (part.contains('m')) {
        final val = double.tryParse(part.replaceAll('m', '')) ?? 0.0;
        final displayedVal = val == val.toInt() ? val.toInt() : val;
        result += "${localizeNumber(displayedVal, context)} ${'common_m'.tr()}";
      }
    }
    return result.trim();
  } else {
    final val = double.tryParse(time.replaceAll('m', '')) ?? 0.0;
    final displayedVal = val == val.toInt() ? val.toInt() : val;
    return "${localizeNumber(displayedVal, context)} ${'common_m'.tr()}";
  }
}

String formatReadingTime(double minutes, BuildContext context) {
  if (minutes < 1 && minutes > 0) {
    // Show in seconds if less than 1 minute but greater than 0
    final seconds = (minutes * 60).round();
    return '${localizeNumber(seconds, context)} ${'common_s'.tr()}';
  } else if (minutes < 60) {
    // Show in minutes if less than 60 minutes
    // Round to 1 decimal place for sub-minute precision
    final displayMinutes = minutes < 10
        ? double.parse(minutes.toStringAsFixed(1))
        : minutes.round();
    return '${localizeNumber(displayMinutes, context)} ${'common_min'.tr()}';
  } else {
    // Show in hours and minutes if 60 or more minutes
    final hours = minutes ~/ 60;
    final remainingMinutes = (minutes % 60).round();

    if (remainingMinutes == 0) {
      return '${localizeNumber(hours, context)} ${'prayer_h'.tr()}';
    } else {
      return '${localizeNumber(hours, context)} ${'prayer_h'.tr()} ${localizeNumber(remainingMinutes, context)} ${'common_m'.tr()}';
    }
  }
}

String formatListeningTime(int minutes, BuildContext context) {
  if (minutes < 60) {
    // Show in minutes if less than 60 minutes
    return '${localizeNumber(minutes, context)} ${'common_min'.tr()}';
  } else {
    // Show in hours and minutes if 60 or more minutes
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (remainingMinutes == 0) {
      return '${localizeNumber(hours, context)} ${'prayer_h'.tr()}';
    } else {
      return '${localizeNumber(hours, context)} ${'prayer_h'.tr()} ${localizeNumber(remainingMinutes, context)} ${'common_m'.tr()}';
    }
  }
}
