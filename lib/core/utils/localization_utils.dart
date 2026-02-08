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
