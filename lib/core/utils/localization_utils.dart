import 'package:flutter/material.dart';

/// Converts English digits to Arabic digits
String toArabicDigits(String input) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  String result = input;
  for (int i = 0; i < english.length; i++) {
    result = result.replaceAll(english[i], arabic[i]);
  }
  return result;
}

/// Localizes a number based on the current locale
String localizeNumber(
  dynamic number,
  BuildContext context, {
  int? decimalPlaces,
}) {
  final locale = Localizations.localeOf(context);
  String stringValue;

  if (decimalPlaces != null && number is num) {
    stringValue = number.toStringAsFixed(decimalPlaces);
  } else {
    stringValue = number.toString();
  }

  if (locale.languageCode == 'ar') {
    return toArabicDigits(stringValue);
  }
  return stringValue;
}

/// Localizes a number based on locale string
String localizeNumberByLocale(dynamic number, String localeCode) {
  final stringValue = number.toString();

  if (localeCode == 'ar') {
    return toArabicDigits(stringValue);
  }
  return stringValue;
}

/// Extension for easier number localization
extension NumberLocalization on num {
  String localized(BuildContext context) => localizeNumber(this, context);
  String localizedByLocale(String localeCode) =>
      localizeNumberByLocale(this, localeCode);
}

/// Extension for String number localization
extension StringLocalization on String {
  String localizedDigits(BuildContext context) {
    final locale = Localizations.localeOf(context);
    if (locale.languageCode == 'ar') {
      return toArabicDigits(this);
    }
    return this;
  }
}

String transliterateToArabic(String name) {
  return name
      .replaceAll(RegExp(r'ph', caseSensitive: false), 'ف')
      .replaceAll(RegExp(r'th', caseSensitive: false), 'ث')
      .replaceAll(RegExp(r'sh', caseSensitive: false), 'ش')
      .replaceAll(RegExp(r'kh', caseSensitive: false), 'خ')
      .replaceAll(RegExp(r'gh', caseSensitive: false), 'غ')
      .replaceAll(RegExp(r'ch', caseSensitive: false), 'تش')
      .replaceAll(RegExp(r'a'), 'ا')
      .replaceAll(RegExp(r'b'), 'ب')
      .replaceAll(RegExp(r'd'), 'د')
      .replaceAll(RegExp(r'f'), 'ف')
      .replaceAll(RegExp(r'g'), 'ج')
      .replaceAll(RegExp(r'h'), 'ه')
      .replaceAll(RegExp(r'i'), 'ي')
      .replaceAll(RegExp(r'j'), 'ج')
      .replaceAll(RegExp(r'k'), 'ك')
      .replaceAll(RegExp(r'l'), 'ل')
      .replaceAll(RegExp(r'm'), 'م')
      .replaceAll(RegExp(r'n'), 'ن')
      .replaceAll(RegExp(r'o'), 'و')
      .replaceAll(RegExp(r'r'), 'ر')
      .replaceAll(RegExp(r's'), 'س')
      .replaceAll(RegExp(r't'), 'ت')
      .replaceAll(RegExp(r'u'), 'و')
      .replaceAll(RegExp(r'y'), 'ي')
      .replaceAll(RegExp(r'z'), 'ز');
}

/// Arabic ordinal text for numbers 1–60 (for Juz and Hizb labels).
const List<String> _arabicOrdinals = [
  '', // 0 placeholder
  'الأول',
  'الثاني',
  'الثالث',
  'الرابع',
  'الخامس',
  'السادس',
  'السابع',
  'الثامن',
  'التاسع',
  'العاشر',
  'الحادي عشر',
  'الثاني عشر',
  'الثالث عشر',
  'الرابع عشر',
  'الخامس عشر',
  'السادس عشر',
  'السابع عشر',
  'الثامن عشر',
  'التاسع عشر',
  'العشرون',
  'الحادي والعشرون',
  'الثاني والعشرون',
  'الثالث والعشرون',
  'الرابع والعشرون',
  'الخامس والعشرون',
  'السادس والعشرون',
  'السابع والعشرون',
  'الثامن والعشرون',
  'التاسع والعشرون',
  'الثلاثون',
  'الحادي والثلاثون',
  'الثاني والثلاثون',
  'الثالث والثلاثون',
  'الرابع والثلاثون',
  'الخامس والثلاثون',
  'السادس والثلاثون',
  'السابع والثلاثون',
  'الثامن والثلاثون',
  'التاسع والثلاثون',
  'الأربعون',
  'الحادي والأربعون',
  'الثاني والأربعون',
  'الثالث والأربعون',
  'الرابع والأربعون',
  'الخامس والأربعون',
  'السادس والأربعون',
  'السابع والأربعون',
  'الثامن والأربعون',
  'التاسع والأربعون',
  'الخمسون',
  'الحادي والخمسون',
  'الثاني والخمسون',
  'الثالث والخمسون',
  'الرابع والخمسون',
  'الخامس والخمسون',
  'السادس والخمسون',
  'السابع والخمسون',
  'الثامن والخمسون',
  'التاسع والخمسون',
  'الستون',
];

const List<String> _englishOrdinals = [
  '', // 0
  'First', 'Second', 'Third', 'Fourth', 'Fifth',
  'Sixth', 'Seventh', 'Eighth', 'Ninth', 'Tenth',
  'Eleventh', 'Twelfth', 'Thirteenth', 'Fourteenth', 'Fifteenth',
  'Sixteenth', 'Seventeenth', 'Eighteenth', 'Nineteenth', 'Twentieth',
  'Twenty-First', 'Twenty-Second', 'Twenty-Third', 'Twenty-Fourth', 'Twenty-Fifth',
  'Twenty-Sixth', 'Twenty-Seventh', 'Twenty-Eighth', 'Twenty-Ninth', 'Thirtieth',
  'Thirty-First', 'Thirty-Second', 'Thirty-Third', 'Thirty-Fourth', 'Thirty-Fifth',
  'Thirty-Sixth', 'Thirty-Seventh', 'Thirty-Eighth', 'Thirty-Ninth', 'Fortieth',
  'Forty-First', 'Forty-Second', 'Forty-Third', 'Forty-Fourth', 'Forty-Fifth',
  'Forty-Sixth', 'Forty-Seventh', 'Forty-Eighth', 'Forty-Ninth', 'Fiftieth',
  'Fifty-First', 'Fifty-Second', 'Fifty-Third', 'Fifty-Fourth', 'Fifty-Fifth',
  'Fifty-Sixth', 'Fifty-Seventh', 'Fifty-Eighth', 'Fifty-Ninth', 'Sixtieth',
];

/// Returns the Arabic ordinal text for a number (1–60).
String arabicOrdinal(int n) {
  if (n < 1 || n >= _arabicOrdinals.length) return n.toString();
  return _arabicOrdinals[n];
}

/// Returns the English ordinal text for a number (1–60).
String englishOrdinal(int n) {
  if (n < 1 || n >= _englishOrdinals.length) return n.toString();
  return _englishOrdinals[n];
}

/// Juz label in text form: "الـجـزء السابع والعشرون" / "Juz Twenty-Seventh"
String juzLabel(int juzNumber, bool isArabic) {
  if (isArabic) return '\u0627\u0644\u0640\u062C\u0640\u0632\u0621 ${arabicOrdinal(juzNumber)}';
  return 'Juz ${englishOrdinal(juzNumber)}';
}

/// Hizb label in text form: "الـحـزب السابع والعشرون" / "Hizb Twenty-Seventh"
String hizbLabel(int hizbNumber, bool isArabic) {
  if (isArabic) return '\u0627\u0644\u0640\u062D\u0640\u0632\u0628 ${arabicOrdinal(hizbNumber)}';
  return 'Hizb ${englishOrdinal(hizbNumber)}';
}
