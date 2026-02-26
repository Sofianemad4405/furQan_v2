import 'dart:developer';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// Data source for Mushaf layout (pages and words)
/// Uses qpc-nastaleeq-15-lines.db for page layout
/// Uses qpc-hafs.db for verse text
class MushafLayoutDataSource {
  Database? _layoutDb;
  Database? _versesDb;
  String? _databasePath;

  static const String _layoutFileName = 'qpc-nastaleeq-15-lines.db';
  static const String _versesFileName = 'qpc-hafs.db';
  static const String _layoutAssetPath = 'assets/quran/db/$_layoutFileName';
  static const String _versesAssetPath = 'assets/quran/db/$_versesFileName';

  // Global word index cache (word_index -> word_text)
  final Map<int, QuranWord> _wordCache = {};
  bool _wordsCached = false;

  /// Helper to safely parse int from SQLite (handles String or int)
  int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Helper to safely parse int (non-null) from SQLite
  int _parseIntRequired(dynamic value, [int defaultValue = 0]) {
    return _parseInt(value) ?? defaultValue;
  }

  Future<void> init() async {
    await _openDatabases();
    await _buildWordCache();
  }

  Future<String> _getDatabasePath() async {
    if (_databasePath != null) return _databasePath!;

    final appDir = await getApplicationDocumentsDirectory();
    _databasePath = p.join(appDir.path, 'quran_databases');

    final dir = Directory(_databasePath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    return _databasePath!;
  }

  Future<String> _ensureDatabaseExists(
    String fileName,
    String assetPath,
  ) async {
    final dbPath = await _getDatabasePath();
    final targetPath = p.join(dbPath, fileName);

    if (await File(targetPath).exists()) {
      return targetPath;
    }

    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes, flush: true);
      log('✅ Copied $fileName to $targetPath');
    } catch (e) {
      log('❌ Failed to copy $fileName: $e');
      rethrow;
    }

    return targetPath;
  }

  Future<void> _openDatabases() async {
    if (_layoutDb != null &&
        _layoutDb!.isOpen &&
        _versesDb != null &&
        _versesDb!.isOpen) {
      return;
    }

    final layoutPath = await _ensureDatabaseExists(
      _layoutFileName,
      _layoutAssetPath,
    );
    final versesPath = await _ensureDatabaseExists(
      _versesFileName,
      _versesAssetPath,
    );

    _layoutDb = await openDatabase(layoutPath, readOnly: true);
    _versesDb = await openDatabase(versesPath, readOnly: true);

    log('✅ Mushaf databases opened successfully');
  }

  /// Build a global word index from all verses
  Future<void> _buildWordCache() async {
    if (_wordsCached) return;

    try {
      final db = _versesDb!;
      final results = await db.query('verses', orderBy: 'id ASC');

      int globalWordIndex = 1;

      for (final row in results) {
        final text = row['text'] as String;
        final surah = _parseIntRequired(row['surah']);
        final ayah = _parseIntRequired(row['ayah']);

        // Split text into words (remove verse number marker at end)
        final cleanText = text.replaceAll(RegExp(r'\s*[٠-٩]+\s*$'), '').trim();
        final words = cleanText.split(RegExp(r'\s+'));

        for (final word in words) {
          if (word.isNotEmpty) {
            _wordCache[globalWordIndex] = QuranWord(
              wordIndex: globalWordIndex,
              text: word,
              surah: surah,
              ayah: ayah,
            );
            globalWordIndex++;
          }
        }
      }

      _wordsCached = true;
      log('✅ Built word cache with ${_wordCache.length} words');
    } catch (e) {
      log('❌ Error building word cache: $e');
      rethrow;
    }
  }

  /// Get a single Mushaf page with all its lines
  Future<MushafPage?> getPage(int pageNumber) async {
    try {
      final db = _layoutDb!;

      final results = await db.query(
        'pages',
        where: 'page_number = ?',
        whereArgs: [pageNumber],
        orderBy: 'line_number ASC',
      );

      if (results.isEmpty) return null;

      final lines = <MushafLine>[];

      for (final row in results) {
        final lineType = row['line_type'] as String;
        final isCentered = _parseIntRequired(row['is_centered']) == 1;
        final firstWordId = _parseInt(row['first_word_id']);
        final lastWordId = _parseInt(row['last_word_id']);
        final surahNumber = _parseInt(row['surah_number']);

        String text = '';
        List<QuranWord> words = [];

        if (firstWordId != null && lastWordId != null) {
          // Get words for this line
          for (int i = firstWordId; i <= lastWordId; i++) {
            final word = _wordCache[i];
            if (word != null) {
              words.add(word);
            }
          }
          text = words.map((w) => w.text).join(' ');
        }

        lines.add(
          MushafLine(
            lineNumber: _parseIntRequired(row['line_number']),
            lineType: lineType,
            isCentered: isCentered,
            text: text,
            words: words,
            surahNumber: surahNumber,
          ),
        );
      }

      return MushafPage(pageNumber: pageNumber, lines: lines);
    } catch (e) {
      log('❌ Error getting page $pageNumber: $e');
      return null;
    }
  }

  Future<void> dispose() async {
    if (_layoutDb != null && _layoutDb!.isOpen) {
      await _layoutDb!.close();
      _layoutDb = null;
    }
    if (_versesDb != null && _versesDb!.isOpen) {
      await _versesDb!.close();
      _versesDb = null;
    }
    log('✅ Mushaf databases closed');
  }
}

/// Represents a single word in the Quran
class QuranWord {
  final int wordIndex;
  final String text;
  final int surah;
  final int ayah;

  QuranWord({
    required this.wordIndex,
    required this.text,
    required this.surah,
    required this.ayah,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuranWord &&
          runtimeType == other.runtimeType &&
          wordIndex == wordIndex;

  @override
  int get hashCode => wordIndex.hashCode;
}

/// Represents a single line on a Mushaf page
class MushafLine {
  final int lineNumber;
  final String lineType; // 'ayah', 'surah_name', 'basmallah'
  final bool isCentered;
  final String text;
  final List<QuranWord> words;
  final int? surahNumber;

  MushafLine({
    required this.lineNumber,
    required this.lineType,
    required this.isCentered,
    required this.text,
    required this.words,
    this.surahNumber,
  });
}

/// Represents a complete Mushaf page
class MushafPage {
  final int pageNumber;
  final List<MushafLine> lines;

  MushafPage({required this.pageNumber, required this.lines});

  /// Get all unique ayahs on this page for progress tracking
  List<({int surah, int ayah})> getUniqueAyahs() {
    final Set<String> seen = {};
    final List<({int surah, int ayah})> ayahs = [];

    for (final line in lines) {
      if (line.lineType == 'ayah') {
        for (final word in line.words) {
          final key = '${word.surah}:${word.ayah}';
          if (!seen.contains(key)) {
            seen.add(key);
            ayahs.add((surah: word.surah, ayah: word.ayah));
          }
        }
      }
    }

    return ayahs;
  }
}
