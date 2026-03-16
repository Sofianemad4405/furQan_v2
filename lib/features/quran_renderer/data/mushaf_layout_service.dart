import 'dart:developer' as dev;
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Line type in the Mushaf layout.
enum MushafLineType {
  surahName,
  basmallah,
  ayah,
}

/// A single line in the Mushaf layout.
class MushafLine {
  final int pageNumber;
  final int lineNumber;
  final MushafLineType type;
  final bool isCentered;
  final int? firstWordId;
  final int? lastWordId;
  final int? surahNumber;

  const MushafLine({
    required this.pageNumber,
    required this.lineNumber,
    required this.type,
    required this.isCentered,
    this.firstWordId,
    this.lastWordId,
    this.surahNumber,
  });
}

/// A word from the Quran text database.
class MushafWord {
  final int id;
  final int surah;
  final int ayah;
  final int wordPosition;
  final String text;
  final bool isAyahNumber;

  const MushafWord({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.wordPosition,
    required this.text,
    required this.isAyahNumber,
  });
}

/// A complete line with its text content.
class MushafLineWithText {
  final MushafLine line;
  final List<MushafWord> words;
  final String plainText;

  const MushafLineWithText({
    required this.line,
    required this.words,
    required this.plainText,
  });
}

/// Service for reading Mushaf layout data.
///
/// Uses the QPC v2 15-lines layout database and the words database
/// to provide exact positioning for each word on each page.
class MushafLayoutService {
  static final MushafLayoutService instance = MushafLayoutService._();
  MushafLayoutService._();

  Database? _layoutDb;
  Database? _wordsDb;
  bool _initialized = false;

  // Cache for page layouts
  final Map<int, List<MushafLineWithText>> _pageCache = {};

  /// Initialize the databases.
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      final dbDir = await getDatabasesPath();

      // Copy layout database from assets
      final layoutDbPath = p.join(dbDir, 'qpc-v2-15-lines.db');
      await _copyDatabaseFromAssets(
        'assets/layout/qpc-v2-15-lines.db/qpc-v2-15-lines.db',
        layoutDbPath,
      );
      _layoutDb = await openDatabase(layoutDbPath, readOnly: true);

      // Copy words database from assets
      final wordsDbPath = p.join(dbDir, 'qpc-hafs-tajweed.db');
      await _copyDatabaseFromAssets(
        'assets/quran/db/qpc-hafs-tajweed.db',
        wordsDbPath,
      );
      _wordsDb = await openDatabase(wordsDbPath, readOnly: true);

      _initialized = true;
      dev.log('✅ [MushafLayoutService] Databases initialized');
    } catch (e, st) {
      dev.log('❌ [MushafLayoutService] Failed to initialize: $e\n$st');
      rethrow;
    }
  }

  Future<void> _copyDatabaseFromAssets(String assetPath, String targetPath) async {
    final file = File(targetPath);
    // Skip if file already exists and is non-empty
    if (await file.exists() && (await file.length()) > 0) return;

    final data = await rootBundle.load(assetPath);
    final bytes = data.buffer.asUint8List();
    await file.writeAsBytes(bytes, flush: true);
    dev.log('✅ [MushafLayoutService] Copied $assetPath → $targetPath (${bytes.length} bytes)');
  }

  /// Safely parse a value from SQLite that may be int or String.
  int _parseInt(dynamic v, {int fallback = 0}) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? fallback;
    if (v is double) return v.toInt();
    return fallback;
  }

  int? _parseIntNullable(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    if (v is double) return v.toInt();
    return null;
  }

  /// Get layout lines for a specific page.
  Future<List<MushafLine>> getPageLayout(int pageNumber) async {
    await initialize();
    if (_layoutDb == null) return [];

    final rows = await _layoutDb!.query(
      'pages',
      where: 'page_number = ?',
      whereArgs: [pageNumber],
      orderBy: 'line_number ASC',
    );

    return rows.map((row) {
      final lineType = switch (row['line_type'] as String?) {
        'surah_name' => MushafLineType.surahName,
        'basmallah' => MushafLineType.basmallah,
        _ => MushafLineType.ayah,
      };

      return MushafLine(
        pageNumber: _parseInt(row['page_number']),
        lineNumber: _parseInt(row['line_number']),
        type: lineType,
        isCentered: _parseInt(row['is_centered']) == 1,
        firstWordId: _parseIntNullable(row['first_word_id']),
        lastWordId: _parseIntNullable(row['last_word_id']),
        surahNumber: _parseIntNullable(row['surah_number']),
      );
    }).toList();
  }

  /// Get words for a range of word IDs.
  Future<List<MushafWord>> getWords(int firstId, int lastId) async {
    await initialize();
    if (_wordsDb == null) return [];

    final rows = await _wordsDb!.query(
      'words',
      where: 'id >= ? AND id <= ?',
      whereArgs: [firstId, lastId],
      orderBy: 'id ASC',
    );

    return rows.map((row) {
      final rawText = row['text'] as String? ?? '';
      final plainText = _stripHtmlTags(rawText);
      final isAyahNum = _isAyahNumber(plainText);

      return MushafWord(
        id: _parseInt(row['id']),
        surah: _parseInt(row['surah']),
        ayah: _parseInt(row['ayah']),
        wordPosition: _parseInt(row['word']),
        text: plainText,
        isAyahNumber: isAyahNum,
      );
    }).toList();
  }

  /// Get complete page layout with text.
  Future<List<MushafLineWithText>> getPageWithText(int pageNumber) async {
    // Check cache first
    if (_pageCache.containsKey(pageNumber)) {
      return _pageCache[pageNumber]!;
    }

    final lines = await getPageLayout(pageNumber);
    final result = <MushafLineWithText>[];

    for (final line in lines) {
      if (line.type == MushafLineType.ayah &&
          line.firstWordId != null &&
          line.lastWordId != null) {
        final words = await getWords(line.firstWordId!, line.lastWordId!);
        final plainText = words.map((w) => w.text).join(' ');
        result.add(MushafLineWithText(
          line: line,
          words: words,
          plainText: plainText,
        ));
      } else {
        result.add(MushafLineWithText(
          line: line,
          words: const [],
          plainText: '',
        ));
      }
    }

    // Cache the result
    _pageCache[pageNumber] = result;
    return result;
  }

  /// Strip HTML tags from tajweed markup.
  String _stripHtmlTags(String text) {
    // Remove <rule ...>...</rule> tags but keep the content
    final rulePattern = RegExp(r"<rule[^>]*>([^<]*)</rule>");
    String result = text;
    while (rulePattern.hasMatch(result)) {
      result = result.replaceAllMapped(rulePattern, (m) => m.group(1) ?? '');
    }
    // Remove any remaining HTML tags
    result = result.replaceAll(RegExp(r'<[^>]*>'), '');
    // Remove Arabic End of Ayah marker (U+06DD) from word text;
    // it is added separately by _AyahNumberFrame to avoid duplication.
    result = result.replaceAll('\u06DD', '');
    return result;
  }

  /// Check if text is an Arabic numeral (ayah number).
  bool _isAyahNumber(String text) {
    if (text.isEmpty) return false;
    // Arabic-Indic digits are U+0660 to U+0669
    return text.runes.every((r) => r >= 0x0660 && r <= 0x0669);
  }

  /// Get total page count.
  Future<int> getTotalPages() async {
    await initialize();
    if (_layoutDb == null) return 604;

    final result = await _layoutDb!.rawQuery(
      'SELECT number_of_pages FROM info LIMIT 1',
    );
    if (result.isNotEmpty) {
      return _parseInt(result.first['number_of_pages'], fallback: 604);
    }
    return 604;
  }

  /// Preload nearby pages for smoother navigation.
  Future<void> preloadPages(int centerPage, {int radius = 2}) async {
    for (int i = centerPage - radius; i <= centerPage + radius; i++) {
      if (i >= 1 && i <= 604 && !_pageCache.containsKey(i)) {
        // Load in background
        getPageWithText(i);
      }
    }
  }

  /// Clear cache to free memory.
  void clearCache() {
    _pageCache.clear();
  }

  /// Close databases.
  Future<void> close() async {
    await _layoutDb?.close();
    await _wordsDb?.close();
    _layoutDb = null;
    _wordsDb = null;
    _initialized = false;
    _pageCache.clear();
  }
}
