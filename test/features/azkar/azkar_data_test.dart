import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The counter stops at REPEAT, so a REPEAT that disagrees with the text
/// ("(سبع مرات)" with REPEAT 1) makes the counter look broken to users.
void main() {
  const files = {
    'assets/quran/ar_azkar.json': 'العربية',
    'assets/quran/en_azkar.json': 'English',
  };
  const counts = {'ثلاث': 3, 'أربع': 4, 'سبع': 7, 'عشر': 10};
  final diacritics = RegExp('[ً-ْٰـ]');
  // A dhikr whose text ends with its own count, e.g. "... (ثلاث مرات)."
  final timesAtEnd = RegExp(r'\((ثلاث|أربع|سبع|عشر) مرات\)\.?$');
  final hundredAtEnd = RegExp(r'\(مائة مرة\)\.?$');

  for (final entry in files.entries) {
    test('REPEAT matches the count written in the text: ${entry.key}', () {
      final json = jsonDecode(File(entry.key).readAsStringSync()) as Map;
      final wrong = <String>[];
      var checked = 0;
      for (final category in json[entry.value] as List) {
        for (final zikr in (category['AZKAR'] as List?) ?? const []) {
          final text = ((zikr['ARABIC_TEXT'] as String?) ?? '')
              .replaceAll(diacritics, '')
              .trim();
          final match = timesAtEnd.firstMatch(text);
          final expected = match != null
              ? counts[match.group(1)]
              : (hundredAtEnd.hasMatch(text) ? 100 : null);
          if (expected == null) continue;
          checked++;
          if (zikr['REPEAT'] != expected) {
            wrong.add(
              'ID ${zikr['ID']}: REPEAT ${zikr['REPEAT']}, '
              'text says $expected',
            );
          }
        }
      }
      expect(checked, greaterThan(0));
      expect(wrong, isEmpty);
    });
  }
}
