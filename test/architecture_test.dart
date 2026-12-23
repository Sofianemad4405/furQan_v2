import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Run by the existing Flutter CI test job. Resolve relative imports as well
/// as package imports so changing the spelling cannot change a layer boundary.
void main() {
  final lib = Directory('lib').absolute.uri;
  final files = Directory('lib')
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .where(
        (file) => file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'),
      );
  final sources = {
    for (final file in files)
      file.absolute.uri.path.substring(lib.path.length): file
          .readAsStringSync(),
  };

  test('feature dependencies point toward domain contracts', () {
    final failures = <String>[];
    final directive = RegExp(
      r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    for (final entry in sources.entries) {
      final path = entry.key;
      final file = lib.resolve(path);
      for (final match in directive.allMatches(entry.value)) {
        final name = match[1]!;
        final target = name.startsWith('package:furqan/')
            ? lib.resolve(name.substring('package:furqan/'.length))
            : file.resolve(name);
        final dep = target.toString().startsWith(lib.toString())
            ? target.path.substring(lib.path.length)
            : name;
        final ui = dep.contains('/presentation/');
        final data = dep.startsWith('data/') || dep.contains('/data/');
        final directIO =
            dep.startsWith('data/local/databases/') ||
            dep.contains('/data/data_source/remote/') ||
            dep.endsWith('_database_helper.dart') ||
            dep.endsWith('_impl.dart') ||
            RegExp(r'^package:(dio|drift|sqflite|retrofit)/').hasMatch(dep);
        final isView =
            path.contains('/presentation/') || path == 'app/root_page.dart';
        if ((path.contains('/domain/') && (data || ui || directIO)) ||
            (path.contains('/data/') && ui) ||
            (isView &&
                (data || directIO || dep.endsWith('/get_it_service.dart')))) {
          failures.add('$path imports $dep');
        }
      }
    }
    expect(failures, isEmpty);
  });

  test('screens obtain shared services from the widget tree', () {
    final lookup = RegExp(r'\bsl\s*<\s*([\w.]+)\s*>\s*\(');
    final failures = <String>[];
    for (final entry in sources.entries.where(
      (e) => e.key.contains('/presentation/'),
    )) {
      for (final hit in lookup.allMatches(entry.value)) {
        final type = hit[1]!;
        failures.add('${entry.key} requests $type directly');
      }
    }
    expect(failures, isEmpty);
  });

  test('feature UI uses shared brand tokens', () {
    final violations = <String>[];
    final rawBrand = RegExp(
      r'Color\(0xff(059669|10b981|047857|064e3b|d4af37)\)',
      caseSensitive: false,
    );
    for (final entry in sources.entries) {
      if (!entry.key.contains('/presentation/')) continue;
      if (rawBrand.hasMatch(entry.value)) {
        violations.add(entry.key);
      }
    }
    expect(violations, isEmpty);
  });

  test('handwritten app files stay within 800 lines', () {
    const tables = {
      'core/quran/surah_data.dart',
      'core/quran/quran_data/page_data.dart',
    };
    final oversized = <String, int>{};
    for (final entry in sources.entries) {
      if (tables.contains(entry.key)) continue;
      final count = entry.value.trimRight().split('\n').length;
      if (count > 800) oversized[entry.key] = count;
    }
    expect(
      oversized,
      isEmpty,
      reason: 'Extract a responsibility into a separately testable unit.',
    );
  });
}
