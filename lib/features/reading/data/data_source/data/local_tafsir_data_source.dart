import 'dart:developer';
import 'dart:io';

import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// Local tafsir provider metadata
class LocalTafsirProviderInfo {
  final String id;
  final String fileName;
  final String cdnUrl;
  final String name;
  final String nameEn;
  final String author;
  final String language;

  const LocalTafsirProviderInfo({
    required this.id,
    required this.fileName,
    required this.cdnUrl,
    required this.name,
    required this.nameEn,
    required this.author,
    required this.language,
  });

  TafsirProviderEntity toEntity(int numericId) {
    return TafsirProviderEntity(
      id: numericId,
      name: name,
      nameEn: nameEn,
      language: language,
      author: author,
      bookName: name,
    );
  }
}

/// Static list of available tafsir databases hosted on CDN
const List<LocalTafsirProviderInfo> availableTafsirs = [
  LocalTafsirProviderInfo(
    id: 'ar-tafsir-muyassar',
    fileName: 'ar-tafsir-muyassar.db',
    cdnUrl: 'https://tafasir.alfurrqan.me/tafasir/ar-tafsir-muyassar.db',
    name: 'التفسير الميسر',
    nameEn: 'Al-Tafsir Al-Muyassar',
    author: 'نخبة من العلماء',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'ar-tafsir-al-baghawi',
    fileName: 'ar-tafsir-al-baghawi.db',
    cdnUrl: 'https://tafasir.alfurrqan.me/tafasir/ar-tafsir-al-baghawi.db',
    name: 'تفسير البغوي',
    nameEn: 'Tafsir Al-Baghawi',
    author: 'الحسين بن مسعود البغوي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'ar-tafseer-al-saddi',
    fileName: 'ar-tafseer-al-saddi.db',
    cdnUrl: 'https://tafasir.alfurrqan.me/tafasir/ar-tafseer-al-saddi.db',
    name: 'تفسير السعدي',
    nameEn: 'Tafsir Al-Saadi',
    author: 'عبد الرحمن السعدي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'tafsir-al-nasafi',
    fileName: 'tafsir-al-nasafi.db',
    cdnUrl: 'https://tafasir.alfurrqan.me/tafasir/tafsir-al-nasafi.db',
    name: 'تفسير النسفي',
    nameEn: 'Tafsir Al-Nasafi',
    author: 'عبد الله بن أحمد النسفي',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'arabic-al-mukhtasar',
    fileName: 'arabic-al-mukhtasar-in-interpreting-the-noble-quran.db',
    cdnUrl:
        'https://tafasir.alfurrqan.me/tafasir/arabic-al-mukhtasar-in-interpreting-the-noble-quran.db',
    name: 'المختصر في تفسير القرآن الكريم',
    nameEn: 'Mukhtasar Tafsir',
    author: 'مركز تفسير للدراسات القرآنية',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'abu-bakr-jabir-al-jazairi',
    fileName: 'abu-bakr-jabir-al-jazairi.db',
    cdnUrl:
        'https://tafasir.alfurrqan.me/tafasir/abu-bakr-jabir-al-jazairi.db',
    name: 'أيسر التفاسير',
    nameEn: 'Aysar Al-Tafasir (Abu Bakr Al-Jazairi)',
    author: 'أبو بكر جابر الجزائري',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'asseraj-fi-bayan-gharib-alquran',
    fileName: 'asseraj-fi-bayan-gharib-alquran.db',
    cdnUrl:
        'https://tafasir.alfurrqan.me/tafasir/asseraj-fi-bayan-gharib-alquran.db',
    name: 'السراج في بيان غريب القرآن',
    nameEn: 'As-Seraj fi Bayan Gharib Al-Quran',
    author: 'محمد بن عبد العزيز الخضيري',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'al-i-rab-al-muyassar',
    fileName: 'al-i-rab-al-muyassar.db',
    cdnUrl: 'https://tafasir.alfurrqan.me/tafasir/al-i-rab-al-muyassar.db',
    name: 'الإعراب الميسر',
    nameEn: "Al-I'rab Al-Muyassar",
    author: 'محمد علي طه الدرة',
    language: 'ar',
  ),
  LocalTafsirProviderInfo(
    id: 'al-muyassar-fi-al-gharib',
    fileName: 'al-muyassar-fi-al-gharib.db',
    cdnUrl:
        'https://tafasir.alfurrqan.me/tafasir/al-muyassar-fi-al-gharib.db',
    name: 'الميسر في غريب القرآن الكريم',
    nameEn: 'Al-Muyassar fi Al-Gharib',
    author: 'مجمع الملك فهد لطباعة المصحف الشريف',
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

    final dir = Directory(_databasesPath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    return _databasesPath!;
  }

  /// Download tafsir database from CDN with progress reporting.
  /// [onProgress] receives values from 0.0 to 1.0 during download.
  Future<void> downloadTafsir(
    String tafsirId, {
    void Function(double)? onProgress,
  }) async {
    final info = availableTafsirs.firstWhere(
      (t) => t.id == tafsirId,
      orElse: () => throw Exception('Tafsir not found: $tafsirId'),
    );

    final dbPath = await _getDatabasesPath();
    final targetPath = p.join(dbPath, info.fileName);
    final file = File(targetPath);

    // Already downloaded?
    if (await file.exists()) {
      onProgress?.call(1.0);
      return;
    }

    log('📥 Downloading tafsir database: ${info.fileName}');
    final tempPath = '$targetPath.tmp';
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(info.cdnUrl));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }

      final contentLength = response.contentLength ?? 0;
      int received = 0;
      final sink = File(tempPath).openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (contentLength > 0) {
          onProgress?.call(received / contentLength);
        }
      }

      await sink.flush();
      await sink.close();
      await File(tempPath).rename(targetPath);
      onProgress?.call(1.0);
      log('✅ Downloaded tafsir database: $received bytes');
    } catch (e) {
      // Clean up partial/temp files on failure
      final tmp = File(tempPath);
      if (await tmp.exists()) await tmp.delete();
      if (await file.exists()) await file.delete();
      log('❌ Download failed: $e');
      rethrow;
    } finally {
      client.close();
    }
  }

  /// Open an already-downloaded tafsir database.
  /// Throws if the database has not been downloaded yet.
  Future<String> _ensureDatabaseReady(String fileName, String cdnUrl) async {
    final dbPath = await _getDatabasesPath();
    final targetPath = p.join(dbPath, fileName);

    if (!await File(targetPath).exists()) {
      throw Exception('Tafsir database not downloaded: $fileName');
    }

    return targetPath;
  }

  /// Open a tafsir database (downloads from CDN if needed)
  Future<Database> _openDatabase(String fileName, String cdnUrl) async {
    if (_openDatabases.containsKey(fileName)) {
      return _openDatabases[fileName]!;
    }

    final dbPath = await _ensureDatabaseReady(fileName, cdnUrl);
    final db = await openDatabase(dbPath, readOnly: true);
    _openDatabases[fileName] = db;
    return db;
  }

  /// Check if a specific tafsir database is downloaded locally
  Future<bool> isTafsirDownloaded(String fileName) async {
    final dbPath = await _getDatabasesPath();
    return File(p.join(dbPath, fileName)).exists();
  }

  /// Get list of downloaded tafsir database filenames
  Future<List<String>> getDownloadedTafsirs() async {
    final dbPath = await _getDatabasesPath();
    final dir = Directory(dbPath);
    if (!await dir.exists()) return [];

    final files =
        await dir.list().where((e) => e.path.endsWith('.db')).toList();
    return files.map((f) => p.basename(f.path)).toList();
  }

  /// Delete a specific tafsir database to free storage
  Future<bool> deleteTafsir(String fileName) async {
    try {
      if (_openDatabases.containsKey(fileName)) {
        await _openDatabases[fileName]!.close();
        _openDatabases.remove(fileName);
      }

      final dbPath = await _getDatabasesPath();
      final file = File(p.join(dbPath, fileName));

      if (await file.exists()) {
        await file.delete();
        log('🗑️ Deleted tafsir database: $fileName');
        return true;
      }
      return false;
    } catch (e) {
      log('❌ Failed to delete tafsir database $fileName: $e');
      return false;
    }
  }

  /// Delete all downloaded tafsir databases to free storage
  Future<int> deleteAllDownloadedTafsirs() async {
    int bytesFreed = 0;
    final downloaded = await getDownloadedTafsirs();

    for (final fileName in downloaded) {
      final dbPath = await _getDatabasesPath();
      final file = File(p.join(dbPath, fileName));
      if (await file.exists()) {
        bytesFreed += await file.length();
      }
      await deleteTafsir(fileName);
    }

    log(
      '🧹 Freed ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB from tafsir databases',
    );
    return bytesFreed;
  }

  /// Get storage size of downloaded tafsirs in bytes
  Future<int> getDownloadedTafsirsSize() async {
    final dbPath = await _getDatabasesPath();
    final dir = Directory(dbPath);
    if (!await dir.exists()) return 0;

    int size = 0;
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.db')) {
        size += await entity.length();
      }
    }
    return size;
  }

  /// Get list of available tafsir providers
  Future<List<TafsirProviderEntity>> getTafsirProviders() async {
    log('🔄 LocalTafsirDataSource: Getting local tafsir providers...');

    final providers = <TafsirProviderEntity>[];
    for (int i = 0; i < availableTafsirs.length; i++) {
      final info = availableTafsirs[i];
      providers.add(info.toEntity(i + 1));
    }

    log('✅ LocalTafsirDataSource: Returning ${providers.length} providers');
    return providers;
  }

  /// Get tafsir info by numeric ID
  LocalTafsirProviderInfo? getTafsirInfoById(int id) {
    if (id < 1 || id > availableTafsirs.length) return null;
    return availableTafsirs[id - 1];
  }

  /// Get verse tafsir from local database (downloads from CDN if needed)
  Future<VerseTafsirEntity> getVerseTafsir(
    int tafseerId,
    int surahNo,
    int ayahNo,
  ) async {
    final tafsirInfo = getTafsirInfoById(tafseerId);
    if (tafsirInfo == null) {
      throw Exception('Tafsir with ID $tafseerId not found');
    }

    log(
      '🔄 LocalTafsirDataSource: Getting tafsir for $surahNo:$ayahNo from ${tafsirInfo.name}',
    );

    try {
      final db = await _openDatabase(tafsirInfo.fileName, tafsirInfo.cdnUrl);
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
    final withoutTags = html.replaceAll(RegExp(r'<[^>]*>'), '');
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
