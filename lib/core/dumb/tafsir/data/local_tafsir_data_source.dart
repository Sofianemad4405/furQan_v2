import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/reading/domain/entities/tafsir_provider_entity.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// Local tafsir provider metadata
class LocalTafsirProviderInfo {
  final String id;
  final String fileName;
  final String name;
  final String author;
  final String language;

  const LocalTafsirProviderInfo({
    required this.id,
    required this.fileName,
    required this.name,
    required this.author,
    required this.language,
  });

  TafsirProviderEntity toEntity(int numericId) {
    return TafsirProviderEntity(
      id: numericId,
      name: name,
      language: language,
      author: author,
      bookName: name,
    );
  }
}

/// Static list of available tafsir databases with metadata
const List<LocalTafsirProviderInfo> _availableTafsirs = [
  LocalTafsirProviderInfo(
    id: 'ar-tafsir-muyassar',
    fileName: 'ar-tafsir-muyassar.db',
    name: 'التفسير الميسر',
    author: 'نخبة من العلماء',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'ar-tafsir-ibn-kathir',
    fileName: 'ar-tafsir-ibn-kathir.db',
    name: 'تفسير ابن كثير',
    author: 'ابن كثير',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'tafsir-as-saadi',
    fileName: 'tafsir-as-saadi.db',
    name: 'تفسير السعدي',
    author: 'عبد الرحمن السعدي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'ar-tafseer-al-qurtubi',
    fileName: 'ar-tafseer-al-qurtubi.db',
    name: 'تفسير القرطبي',
    author: 'القرطبي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'ar-tafsir-al-tabari',
    fileName: 'ar-tafsir-al-tabari.db',
    name: 'تفسير الطبري',
    author: 'ابن جرير الطبري',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'ar-tafsir-al-waseet',
    fileName: 'ar-tafsir-al-waseet.db',
    name: 'التفسير الوسيط',
    author: 'محمد سيد طنطاوي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'ar-tafsir-al-baghawi',
    fileName: 'ar-tafsir-al-baghawi.db',
    name: 'تفسير البغوي',
    author: 'البغوي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'abu-bakr-jabir-al-jazairi',
    fileName: 'abu-bakr-jabir-al-jazairi.db',
    name: 'أيسر التفاسير',
    author: 'أبو بكر الجزائري',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'en-tafisr-ibn-kathir',
    fileName: 'en-tafisr-ibn-kathir.db',
    name: 'Ibn Kathir (English)',
    author: 'Ibn Kathir',
    language: 'en',
  ),
  LocalTafsirProviderInfo(
    id: 'en-tafsir-mokhtasar',
    fileName: 'en-tafsir-mokhtasar.db',
    name: 'Mokhtasar (English)',
    author: 'Markaz Tafsir',
    language: 'en',
  ),
  LocalTafsirProviderInfo(
    id: 'fath-al-qadir',
    fileName: 'fath-al-qadir.db',
    name: 'فتح القدير',
    author: 'الشوكاني',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'tafseer-al-kashaf',
    fileName: 'tafseer-al-kashaf.db',
    name: 'تفسير الكشاف',
    author: 'الزمخشري',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'tafseer-al-nasafi',
    fileName: 'tafseer-al-nasafi.db',
    name: 'تفسير النسفي',
    author: 'النسفي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'tafseer-tanweer-al-miqbas',
    fileName: 'tafseer-tanweer-al-miqbas.db',
    name: 'تنوير المقباس',
    author: 'ابن عباس',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'zad-al-maseer',
    fileName: 'zad-al-maseer.db',
    name: 'زاد المسير',
    author: 'ابن الجوزي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'tafsir-al-jalalayn',
    fileName: 'tafsir-al-jalalayn.db',
    name: 'تفسير الجلالين',
    author: 'جلال الدين المحلي وجلال الدين السيوطي',
    language: 'ar',
  ),
];

class LocalTafsirDataSource {
  final Map<String, Database> _openDatabases = {};
  String? _databasesPath;

  /// Get the path to the databases directory
  Future<String> _getDatabasesPath() async {
    if (_databasesPath != null) return _databasesPath!;

    final appDir = await getApplicationDocumentsDirectory();
    _databasesPath = p.join(appDir.path, 'tafsir_databases');

    // Create directory if it doesn't exist
    final dir = Directory(_databasesPath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    return _databasesPath!;
  }

  /// Copy database from assets to documents directory if not exists
  Future<String> _ensureDatabaseExists(String fileName) async {
    final dbPath = await _getDatabasesPath();
    final targetPath = p.join(dbPath, fileName);

    // Check if file already exists
    if (await File(targetPath).exists()) {
      return targetPath;
    }

    // Copy from assets
    try {
      final data = await rootBundle.load('assets/tafsir_sqlites/$fileName');
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes, flush: true);
      log('✅ Copied tafsir database: $fileName');
    } catch (e) {
      log('❌ Failed to copy tafsir database $fileName: $e');
      rethrow;
    }

    return targetPath;
  }

  /// Open a tafsir database
  Future<Database> _openDatabase(String fileName) async {
    if (_openDatabases.containsKey(fileName)) {
      return _openDatabases[fileName]!;
    }

    final dbPath = await _ensureDatabaseExists(fileName);
    final db = await openDatabase(dbPath, readOnly: true);
    _openDatabases[fileName] = db;
    return db;
  }

  /// Get list of available tafsir providers
  Future<List<TafsirProviderEntity>> getTafsirProviders() async {
    log('🔄 LocalTafsirDataSource: Getting local tafsir providers...');

    final providers = <TafsirProviderEntity>[];
    for (int i = 0; i < _availableTafsirs.length; i++) {
      final info = _availableTafsirs[i];
      providers.add(info.toEntity(i + 1));
    }

    log('✅ LocalTafsirDataSource: Returning ${providers.length} providers');
    return providers;
  }

  /// Get tafsir info by numeric ID
  LocalTafsirProviderInfo? _getTafsirInfoById(int id) {
    if (id < 1 || id > _availableTafsirs.length) return null;
    return _availableTafsirs[id - 1];
  }

  /// Get verse tafsir from local database
  Future<VerseTafsirEntity> getVerseTafsir(
    int tafseerId,
    int surahNo,
    int ayahNo,
  ) async {
    final tafsirInfo = _getTafsirInfoById(tafseerId);
    if (tafsirInfo == null) {
      throw Exception('Tafsir with ID $tafseerId not found');
    }

    log('🔄 LocalTafsirDataSource: Getting tafsir for $surahNo:$ayahNo from ${tafsirInfo.name}');

    try {
      final db = await _openDatabase(tafsirInfo.fileName);
      final ayahKey = '$surahNo:$ayahNo';

      final results = await db.query(
        'tafsir',
        where: 'ayah_key = ?',
        whereArgs: [ayahKey],
        limit: 1,
      );

      if (results.isEmpty) {
        log('⚠️ No tafsir found for ayah $ayahKey');
        return VerseTafsirEntity(
          tafseerId: tafseerId,
          tafseerName: tafsirInfo.name,
          ayahUrl: '',
          ayahNumber: ayahNo,
          text: 'لا يوجد تفسير متاح لهذه الآية',
        );
      }

      final row = results.first;
      String text = row['text'] as String? ?? '';

      // Strip HTML tags for cleaner display
      text = _stripHtmlTags(text);

      log('✅ LocalTafsirDataSource: Found tafsir (${text.length} chars)');

      return VerseTafsirEntity(
        tafseerId: tafseerId,
        tafseerName: tafsirInfo.name,
        ayahUrl: '',
        ayahNumber: ayahNo,
        text: text,
      );
    } catch (e) {
      log('❌ LocalTafsirDataSource: Error getting tafsir: $e');
      rethrow;
    }
  }

  /// Strip HTML tags from text
  String _stripHtmlTags(String html) {
    // Remove HTML tags
    final withoutTags = html.replaceAll(RegExp(r'<[^>]*>'), '');
    // Decode HTML entities
    return withoutTags
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Close all open databases
  Future<void> dispose() async {
    for (final db in _openDatabases.values) {
      await db.close();
    }
    _openDatabases.clear();
  }
}
