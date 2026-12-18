import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// easy_localization renders a missing key as the raw key, so users saw text like
/// `prayer_jumuah_benefit` on screen. These checks catch that before release.
void main() {
  final translations = {
    for (final locale in ['en', 'ar'])
      locale:
          (jsonDecode(
                    File('assets/translations/$locale.json').readAsStringSync(),
                  )
                  as Map)
              .cast<String, dynamic>(),
  };

  // 'key'.tr(...) and tr('key', ...) with a literal key.
  final literalKey = RegExp(
    r'''['"]([A-Za-z0-9_]+)['"]\s*\.tr\(|\btr\(\s*['"]([A-Za-z0-9_]+)['"]''',
  );
  // 'key'.tr(args: ...) and 'key'.tr(namedArgs: ...).
  final keyWithArgs = RegExp(
    r'''['"]([A-Za-z0-9_]+)['"]\s*\.tr\(\s*(args|namedArgs)\s*:''',
  );
  final namedPlaceholder = RegExp(r'\{(\w+)\}');

  final sources = {
    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart')) file.path: file.readAsLinesSync(),
  };

  test('every literal translation key used in lib/ exists in every locale', () {
    final missing = <String>[];
    sources.forEach((path, lines) {
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].trimLeft().startsWith('//')) continue;
        for (final match in literalKey.allMatches(lines[i])) {
          final key = match.group(1) ?? match.group(2)!;
          for (final entry in translations.entries) {
            if (!entry.value.containsKey(key)) {
              missing.add('${entry.key} $key ($path:${i + 1})');
            }
          }
        }
      }
    });
    expect(missing, isEmpty);
  });

  test('every prayer has a benefit text', () {
    // Built at runtime as '${prayerKey}_benefit', so the literal check cannot see it.
    // Sunrise has no benefit dialog.
    const prayers = ['fajr', 'dhuhr', 'jumuah', 'asr', 'maghrib', 'isha'];
    for (final entry in translations.entries) {
      for (final prayer in prayers) {
        expect(
          entry.value,
          contains('prayer_${prayer}_benefit'),
          reason: '${entry.key} prayer_$prayer',
        );
      }
    }
  });

  test('positional args are not passed to texts with named placeholders', () {
    final wrong = <String>[];
    sources.forEach((path, lines) {
      for (final match in keyWithArgs.allMatches(lines.join('\n'))) {
        if (match.group(2) != 'args') continue;
        for (final entry in translations.entries) {
          final text = entry.value[match.group(1)];
          if (text is String &&
              namedPlaceholder.hasMatch(text) &&
              !text.contains('{}')) {
            wrong.add('${entry.key} ${match.group(1)} ($path)');
          }
        }
      }
    });
    expect(wrong, isEmpty);
  });
}
