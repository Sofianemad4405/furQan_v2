import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Path to the basmalah audio asset for verse 0 (Bismillah)
const String kBasmalahAssetPath = 'assets/basmalah.mp3';

/// Key for storing selected reciter in SharedPreferences
const String kSelectedReciterKey = 'selected_reciter_id';

/// Metadata about a reciter with CDN database URL
class LocalReciterInfo {
  final String id;
  final String nameEn;
  final String nameAr;
  final String style;
  final String dbFileName;
  final String cdnUrl;

  const LocalReciterInfo({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.style,
    required this.dbFileName,
    required this.cdnUrl,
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

/// Data source for accessing ayah recitation SQLite databases downloaded from CDN
class RecitationLocalDataSource {
  /// Map of database instances for each reciter
  final Map<String, Database> _databases = {};

  /// Available reciters with CDN database URLs
  static const List<LocalReciterInfo> availableReciters = [
    LocalReciterInfo(
      id: 'abdul_basit',
      nameEn: 'Abdul Basit',
      nameAr: 'عبد الباسط عبد الصمد',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-abdul-basit-abdul-samad-murattal-hafs-950.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-abdul-basit-abdul-samad-murattal-hafs-950.db',
    ),
    LocalReciterInfo(
      id: 'sudais',
      nameEn: 'Abdul Rahman Al-Sudais',
      nameAr: 'عبد الرحمن السديس',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-abdul-rahman-al-sudais-murattal-hafs-951.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-abdul-rahman-al-sudais-murattal-hafs-951.db',
    ),
    LocalReciterInfo(
      id: 'sudais_alt',
      nameEn: 'Abdur Rahman As-Sudais',
      nameAr: 'عبد الرحمن السديس (رواية)',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-abdur-rahman-as-sudais-recitation.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-abdur-rahman-as-sudais-recitation.db',
    ),
    LocalReciterInfo(
      id: 'muaiqly',
      nameEn: 'Maher Al-Mu\'aiqly',
      nameAr: 'ماهر المعيقلي',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-maher-al-mu-aiqly-murattal-hafs-948.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-maher-al-mu-aiqly-murattal-hafs-948.db',
    ),
    LocalReciterInfo(
      id: 'husary',
      nameEn: 'Mahmoud Khalil Al-Husary',
      nameAr: 'محمود خليل الحصري',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mahmoud-khalil-al-husary-murattal-hafs-957.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-mahmoud-khalil-al-husary-murattal-hafs-957.db',
    ),
    LocalReciterInfo(
      id: 'afasy',
      nameEn: 'Mishari Rashid Al-Afasy',
      nameAr: 'مشاري راشد العفاسي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mishari-rashid-al-afasy-murattal-hafs-953.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-mishari-rashid-al-afasy-murattal-hafs-953.db',
    ),
    LocalReciterInfo(
      id: 'tablawi',
      nameEn: 'Mohamed Al-Tablawi',
      nameAr: 'محمد الطبلاوي',
      style: 'Murattal',
      dbFileName:
          'ayah-recitation-mohamed-al-tablawi-recitation-murattal-hafs-73.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-mohamed-al-tablawi-recitation-murattal-hafs-73.db',
    ),
    LocalReciterInfo(
      id: 'ghamdi',
      nameEn: 'Saad Al-Ghamdi',
      nameAr: 'سعد الغامدي',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-saad-al-ghamdi-murattal-hafs-954.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-saad-al-ghamdi-murattal-hafs-954.db',
    ),
    LocalReciterInfo(
      id: 'shuraim',
      nameEn: 'Saud Al-Shuraim',
      nameAr: 'سعود الشريم',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-saud-al-shuraim-murattal-hafs-960.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-saud-al-shuraim-murattal-hafs-960.db',
    ),
    LocalReciterInfo(
      id: 'dosari',
      nameEn: 'Yasser Al-Dosari',
      nameAr: 'ياسر الدوسري',
      style: 'Murattal',
      dbFileName: 'ayah-recitation-yasser-al-dosari-murattal-hafs-961.db',
      cdnUrl:
          'https://recitations.alfurrqan.me/recitations/recitations/ayah-recitation-yasser-al-dosari-murattal-hafs-961.db',
    ),
  ];

  /// Default reciter ID
  static const String defaultReciterId = 'afasy';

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

  /// Check if a reciter's database is already downloaded locally
  Future<bool> isReciterDownloaded(String reciterId) async {
    final reciter = getReciterById(reciterId);
    if (reciter == null) return false;

    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = path.join(
      documentsDir.path,
      'recitation_dbs',
      reciter.dbFileName,
    );
    final file = File(dbPath);
    if (!await file.exists()) return false;
    return await file.length() > 1024;
  }

  /// Get the saved selected reciter ID from SharedPreferences
  Future<String?> getSavedReciterId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(kSelectedReciterKey);
  }

  /// Save the selected reciter ID to SharedPreferences
  Future<void> saveSelectedReciter(String reciterId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kSelectedReciterKey, reciterId);
  }

  /// Download the reciter database from CDN with progress reporting.
  /// [onProgress] receives values from 0.0 to 1.0 during download.
  Future<void> downloadReciter(
    String reciterId, {
    void Function(double)? onProgress,
  }) async {
    final reciter = getReciterById(reciterId);
    if (reciter == null) throw Exception('Reciter not found: $reciterId');

    // Reciters with no CDN URL are not available for download
    if (reciter.cdnUrl.isEmpty) {
      throw Exception('تلاوة ${reciter.nameAr} غير متوفرة للتحميل حالياً');
    }

    final documentsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(path.join(documentsDir.path, 'recitation_dbs'));
    if (!await dbDir.exists()) await dbDir.create(recursive: true);

    final dbPath = path.join(dbDir.path, reciter.dbFileName);
    final dbFile = File(dbPath);

    // Already downloaded and valid?
    if (await dbFile.exists() && await dbFile.length() > 1024) {
      onProgress?.call(1.0);
      return;
    }

    // Remove any incomplete/corrupted file
    if (await dbFile.exists()) await dbFile.delete();

    log('⬇️ Downloading recitation database from CDN: ${reciter.cdnUrl}');
    try {
      final client = http.Client();
      try {
        final request = http.Request('GET', Uri.parse(reciter.cdnUrl));
        final response = await client.send(request);

        if (response.statusCode != 200) {
          throw Exception(
            'CDN download failed with status ${response.statusCode}',
          );
        }

        final contentLength = response.contentLength ?? 0;
        int bytesReceived = 0;
        final bytes = <int>[];

        await for (final chunk in response.stream) {
          bytes.addAll(chunk);
          bytesReceived += chunk.length;
          if (contentLength > 0) {
            onProgress?.call(bytesReceived / contentLength);
          }
        }

        await dbFile.writeAsBytes(bytes, flush: true);
        onProgress?.call(1.0);
        log('✅ Downloaded recitation database: ${bytes.length} bytes');
      } finally {
        client.close();
      }
    } catch (e) {
      if (await dbFile.exists()) await dbFile.delete();
      log('❌ CDN download failed: $e');
      rethrow;
    }
  }

  /// Open an already-downloaded reciter database.
  /// Throws if the database has not been downloaded yet.
  Future<Database> _ensureDatabaseReady(String reciterId) async {
    // Return cached database if available
    if (_databases.containsKey(reciterId)) {
      return _databases[reciterId]!;
    }

    final reciter = getReciterById(reciterId);
    if (reciter == null) throw Exception('Reciter not found: $reciterId');

    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = path.join(
      documentsDir.path,
      'recitation_dbs',
      reciter.dbFileName,
    );
    final dbFile = File(dbPath);

    if (!await dbFile.exists()) {
      throw Exception('Reciter database not downloaded: ${reciter.nameEn}');
    }
    final fileSize = await dbFile.length();
    if (fileSize < 1024) {
      await dbFile.delete();
      throw Exception('Reciter database is corrupted: ${reciter.nameEn}');
    }

    final db = await openDatabase(dbPath, readOnly: true);
    _databases[reciterId] = db;
    log('✅ Database opened for: ${reciter.nameEn}');
    return db;
  }

  /// Get verse audio info from the reciter's SQLite database.
  /// Downloads the database from CDN on first use.
  /// For verse 0 (Basmalah), returns a special constant audio from assets.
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
        return VerseRecitationInfo(
          surahNumber: surahNumber,
          ayahNumber: 0,
          audioUrl: kBasmalahAssetPath,
          duration: null,
          segments: null,
        );
      }

      final db = await _ensureDatabaseReady(reciterId);

      // Build the expected URL pattern: surah and verse padded to 3 digits
      final surahPadded = surahNumber.toString().padLeft(3, '0');
      final versePadded = ayahNumber.toString().padLeft(3, '0');
      final urlPattern = '%$surahPadded$versePadded%';

      final results = await db.query(
        'verses',
        where: 'audio_url LIKE ?',
        whereArgs: [urlPattern],
        limit: 1,
      );

      if (results.isEmpty) {
        log(
          '❌ No audio found for surah $surahNumber ayah $ayahNumber with pattern $urlPattern',
        );
        return null;
      }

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
        final ByteData data = await rootBundle.load(kBasmalahAssetPath);
        return data.buffer.asUint8List();
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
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

  /// Get list of downloaded reciter databases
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
