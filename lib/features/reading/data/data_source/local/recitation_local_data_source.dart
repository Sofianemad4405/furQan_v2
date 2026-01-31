import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Path to the basmalah audio asset for verse 0 (Bismillah)
const String kBasmalahAssetPath = 'assets/basmalah.mp3';

/// Metadata about a local reciter
class LocalReciterInfo {
  final String id;
  final String nameEn;
  final String nameAr;
  final String style;
  final String dbFileName;

  const LocalReciterInfo({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.style,
    required this.dbFileName,
  });
}

/// Result from querying verse audio
class VerseRecitationInfo {
  final int surahNumber;
  final int ayahNumber;
  final String audioUrl;
  final int? duration;
  final String? segments;

  VerseRecitationInfo({
    required this.surahNumber,
    required this.ayahNumber,
    required this.audioUrl,
    this.duration,
    this.segments,
  });

  factory VerseRecitationInfo.fromMap(Map<String, dynamic> map) {
    return VerseRecitationInfo(
      surahNumber: map['surah_number'] as int,
      ayahNumber: map['ayah_number'] as int,
      audioUrl: map['audio_url'] as String,
      duration: map['duration'] as int?,
      segments: map['segments'] as String?,
    );
  }
}

/// Data source for accessing local ayah recitation SQLite databases
class RecitationLocalDataSource {
  /// Map of database instances for each reciter
  final Map<String, Database> _databases = {};

  /// Available local reciters with metadata
  /// These match the SQLite files in assets/ayah_recitation_sqlites/
  static const List<LocalReciterInfo> availableReciters = [
    LocalReciterInfo(
      id: 'mishari-rashid-al-afasy',
      nameEn: 'Mishari Rashid Al-Afasy',
      nameAr: 'مشاري راشد العفاسي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mishari-rashid-al-afasy-murattal-hafs-953.db',
    ),
    LocalReciterInfo(
      id: 'abdul-basit-abdul-samad',
      nameEn: 'Abdul Basit Abdul Samad',
      nameAr: 'عبد الباسط عبد الصمد',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-abdul-basit-abdul-samad-murattal-hafs-950.db',
    ),
    LocalReciterInfo(
      id: 'abdul-rahman-al-sudais',
      nameEn: 'Abdul Rahman Al-Sudais',
      nameAr: 'عبد الرحمن السديس',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-abdul-rahman-al-sudais-murattal-hafs-951.db',
    ),
    LocalReciterInfo(
      id: 'mahmoud-khalil-al-husary',
      nameEn: 'Mahmoud Khalil Al-Husary',
      nameAr: 'محمود خليل الحصري',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mahmoud-khalil-al-husary-murattal-hafs-955.db',
    ),
    LocalReciterInfo(
      id: 'khalifa-al-tunaiji',
      nameEn: 'Khalifa Al-Tunaiji',
      nameAr: 'خليفة الطنيجي',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-khalifa-al-tunaiji-murattal-hafs-958.db',
    ),
    LocalReciterInfo(
      id: 'saud-al-shuraim',
      nameEn: 'Saud Al-Shuraim',
      nameAr: 'سعود الشريم',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-saud-al-shuraim-murattal-hafs-960.db',
    ),
    LocalReciterInfo(
      id: 'yasser-al-dosari',
      nameEn: 'Yasser Al-Dosari',
      nameAr: 'ياسر الدوسري',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-yasser-al-dosari-murattal-hafs-961.db',
    ),
    LocalReciterInfo(
      id: 'muhammad-siddiq-al-minshawi',
      nameEn: 'Muhammad Siddiq Al-Minshawi',
      nameAr: 'محمد صديق المنشاوي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-muhammad-siddiq-al-minshawi-murattal-hafs-959.db',
    ),
    LocalReciterInfo(
      id: 'hani-ar-rifai',
      nameEn: 'Hani Ar-Rifai',
      nameAr: 'هاني الرفاعي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-hani-ar-rifai-recitation-murattal-hafs-68.db',
    ),
    LocalReciterInfo(
      id: 'mohamed-al-tablawi',
      nameEn: 'Mohamed Al-Tablawi',
      nameAr: 'محمد الطبلاوي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mohamed-al-tablawi-recitation-murattal-hafs-73.db',
    ),
  ];

  /// Default reciter ID
  static const String defaultReciterId = 'mishari-rashid-al-afasy';

  /// Get reciter info by ID
  LocalReciterInfo? getReciterById(String id) {
    try {
      return availableReciters.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get all available reciters
  List<LocalReciterInfo> getAvailableReciters() => availableReciters;

  /// Ensure database is copied from assets and opened
  Future<Database> _ensureDatabaseReady(String reciterId) async {
    // Return cached database if available
    if (_databases.containsKey(reciterId)) {
      log('📦 Using cached database for: $reciterId');
      return _databases[reciterId]!;
    }

    final reciter = getReciterById(reciterId);
    if (reciter == null) {
      log('❌ Reciter not found: $reciterId');
      throw Exception('Reciter not found: $reciterId');
    }

    log('📦 Preparing database for reciter: ${reciter.nameEn}');

    // Get application documents directory
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(path.join(documentsDir.path, 'recitation_dbs'));

    // Create directory if it doesn't exist
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
      log('📁 Created recitation_dbs directory');
    }

    final dbPath = path.join(dbDir.path, reciter.dbFileName);
    final dbFile = File(dbPath);

    log('📁 Database path: $dbPath');

    // Check if database exists and has valid size (> 1KB to avoid corrupted empty files)
    bool needsCopy = !await dbFile.exists();
    if (!needsCopy) {
      final fileSize = await dbFile.length();
      log('📁 Existing database size: $fileSize bytes');
      if (fileSize < 1024) {
        log('⚠️ Database file is too small, re-copying...');
        needsCopy = true;
        await dbFile.delete();
      }
    }

    // Copy from assets if needed
    if (needsCopy) {
      log('📦 Copying recitation database: ${reciter.dbFileName}');
      try {
        final assetPath =
            'assets/ayah_recitation_sqlites/${reciter.dbFileName}';
        log('📦 Loading from asset: $assetPath');
        final ByteData data = await rootBundle.load(assetPath);
        log('📦 Asset loaded, size: ${data.lengthInBytes} bytes');
        final bytes = data.buffer.asUint8List();
        await dbFile.writeAsBytes(bytes, flush: true);
        log('✅ Database copied successfully to: $dbPath');
      } catch (e) {
        log('❌ Error copying database: $e');
        rethrow;
      }
    } else {
      log('📦 Database already exists at: $dbPath');
    }

    // Open database
    log('📦 Opening database...');
    final db = await openDatabase(dbPath, readOnly: true);
    _databases[reciterId] = db;
    log('✅ Database opened successfully');
    return db;
  }

  /// Get verse audio info from local database
  /// Note: The database's ayah_number is a global sequential number (1-6236),
  /// not the verse number within the surah. We query by URL pattern instead.
  /// For verse 0 (Basmalah), we return a special constant audio from assets.
  Future<VerseRecitationInfo?> getVerseAudioInfo({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    try {
      log(
        '🎵 getVerseAudioInfo called: reciter=$reciterId, surah=$surahNumber, ayah=$ayahNumber',
      );

      // Handle Basmalah (verse 0) - use constant asset instead of database
      if (ayahNumber == 0) {
        log('🎵 Basmalah requested, returning constant asset');
        return VerseRecitationInfo(
          surahNumber: surahNumber,
          ayahNumber: 0,
          audioUrl: kBasmalahAssetPath, // Special marker for local asset
          duration: null,
          segments: null,
        );
      }

      final db = await _ensureDatabaseReady(reciterId);
      log('✅ Database ready for reciter: $reciterId');

      // Build the expected URL pattern: surah and verse padded to 3 digits
      // e.g., surah 3 verse 2 -> "003002"
      final surahPadded = surahNumber.toString().padLeft(3, '0');
      final versePadded = ayahNumber.toString().padLeft(3, '0');
      final urlPattern = '%$surahPadded$versePadded%';

      log('🔍 Searching for audio with pattern: $urlPattern');

      final results = await db.query(
        'verses',
        where: 'audio_url LIKE ?',
        whereArgs: [urlPattern],
        limit: 1,
      );

      log('📊 Query returned ${results.length} results');

      if (results.isEmpty) {
        // Debug: try to see what's in the database
        final allCount = await db.rawQuery(
          'SELECT COUNT(*) as count FROM verses',
        );
        log('📊 Total verses in database: ${allCount.first['count']}');

        // Try a sample query
        final sample = await db.rawQuery(
          'SELECT audio_url FROM verses LIMIT 3',
        );
        for (var row in sample) {
          log('📊 Sample URL: ${row['audio_url']}');
        }

        log(
          '❌ No audio found for surah $surahNumber ayah $ayahNumber with pattern $urlPattern',
        );
        return null;
      }

      log('✅ Found audio: ${results.first['audio_url']}');
      return VerseRecitationInfo.fromMap(results.first);
    } catch (e) {
      log('❌ Error getting verse audio info: $e');
      return null;
    }
  }

  /// Download audio from URL and return bytes
  Future<Uint8List?> downloadAudioFromUrl(String url) async {
    try {
      // Check if this is the basmalah asset
      if (url == kBasmalahAssetPath) {
        log('📥 Loading basmalah from assets');
        final ByteData data = await rootBundle.load(kBasmalahAssetPath);
        log('✅ Basmalah loaded successfully');
        return data.buffer.asUint8List();
      }

      log('📥 Downloading audio from: $url');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        log('✅ Audio downloaded successfully');
        return response.bodyBytes;
      } else {
        log('❌ Failed to download audio: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      log('❌ Error downloading audio: $e');
      return null;
    }
  }

  /// Close all databases
  Future<void> closeAll() async {
    for (final db in _databases.values) {
      await db.close();
    }
    _databases.clear();
  }

  /// Get list of downloaded (copied) reciter databases
  Future<List<String>> getDownloadedReciters() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(path.join(documentsDir.path, 'recitation_dbs'));
    if (!await dbDir.exists()) return [];

    final files = await dbDir
        .list()
        .where((e) => e.path.endsWith('.db'))
        .toList();
    return files.map((f) => path.basename(f.path)).toList();
  }

  /// Delete a specific reciter database to free storage
  Future<bool> deleteReciterDatabase(String reciterId) async {
    try {
      final reciter = getReciterById(reciterId);
      if (reciter == null) return false;

      // Close database if open
      if (_databases.containsKey(reciterId)) {
        await _databases[reciterId]!.close();
        _databases.remove(reciterId);
      }

      final documentsDir = await getApplicationDocumentsDirectory();
      final dbPath = path.join(
        documentsDir.path,
        'recitation_dbs',
        reciter.dbFileName,
      );
      final file = File(dbPath);

      if (await file.exists()) {
        await file.delete();
        log('🗑️ Deleted reciter database: ${reciter.nameEn}');
        return true;
      }
      return false;
    } catch (e) {
      log('❌ Failed to delete reciter database: $e');
      return false;
    }
  }

  /// Delete all downloaded reciter databases to free storage
  Future<int> deleteAllDownloadedReciters() async {
    int bytesFreed = 0;
    final downloaded = await getDownloadedReciters();

    final documentsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(path.join(documentsDir.path, 'recitation_dbs'));

    for (final fileName in downloaded) {
      final file = File(path.join(dbDir.path, fileName));
      if (await file.exists()) {
        bytesFreed += await file.length();
        await file.delete();
      }
    }

    // Close all open databases
    await closeAll();

    log(
      '🧹 Freed ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB from reciter databases',
    );
    return bytesFreed;
  }

  /// Get storage size of downloaded reciters in bytes
  Future<int> getDownloadedRecitersSize() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(path.join(documentsDir.path, 'recitation_dbs'));
    if (!await dbDir.exists()) return 0;

    int size = 0;
    await for (final entity in dbDir.list()) {
      if (entity is File && entity.path.endsWith('.db')) {
        size += await entity.length();
      }
    }
    return size;
  }
}
