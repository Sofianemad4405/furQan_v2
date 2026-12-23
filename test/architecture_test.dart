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
        if ((path.contains('/domain/') && (data || ui || directIO)) ||
            (path.contains('/data/') && ui) ||
            (path.contains('/presentation/') && directIO)) {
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
        // Route-local factories are created and disposed by their UI owner.
        if (!type.endsWith('Cubit') && type != 'VersePlayback') {
          failures.add('${entry.key} requests $type directly');
        }
      }
    }
    expect(failures, isEmpty);
  });

  test('handwritten app files stay within 1000 lines', () {
    const tables = {
      'core/quran/surah_data.dart',
      'features/quran_renderer/data/quran_data/page_data.dart',
    };
    final oversized = <String, int>{};
    for (final entry in sources.entries) {
      if (tables.contains(entry.key)) continue;
      final count = entry.value.trimRight().split('\n').length;
      if (count > 1000) oversized[entry.key] = count;
    }
    expect(
      oversized,
      isEmpty,
      reason: 'Extract a responsibility into a separately testable unit.',
    );
  });
}
