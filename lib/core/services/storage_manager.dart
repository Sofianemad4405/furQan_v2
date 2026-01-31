import 'dart:io';
import 'dart:developer';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized storage management service for cleaning up app data
class StorageManager {
  static const String _lastCleanupKey = 'last_audio_cleanup_timestamp';
  static const Duration _cleanupInterval = Duration(days: 7);
  static const int _maxAudioCacheSizeMB = 100; // Maximum audio cache size in MB

  /// Get storage statistics for the app
  static Future<StorageStats> getStorageStats() async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = await getTemporaryDirectory();

    int documentsSize = 0;
    int cacheSize = 0;
    int audioCacheSize = 0;
    int databasesSize = 0;

    // Calculate documents directory size
    if (await Directory(appDir.path).exists()) {
      documentsSize = await _calculateDirectorySize(appDir);
    }

    // Calculate cache directory size
    if (await Directory(cacheDir.path).exists()) {
      cacheSize = await _calculateDirectorySize(cacheDir);
    }

    // Calculate audio cache size specifically
    final audioDir = Directory(p.join(cacheDir.path, 'ayah_audio'));
    if (await audioDir.exists()) {
      audioCacheSize = await _calculateDirectorySize(audioDir);
    }

    // Calculate databases size
    final dbDirs = [
      'tafsir_databases',
      'recitation_dbs',
      'syllables_databases',
      'topics_databases',
    ];
    for (final dir in dbDirs) {
      final dbDir = Directory(p.join(appDir.path, dir));
      if (await dbDir.exists()) {
        databasesSize += await _calculateDirectorySize(dbDir);
      }
    }

    return StorageStats(
      documentsSize: documentsSize,
      cacheSize: cacheSize,
      audioCacheSize: audioCacheSize,
      databasesSize: databasesSize,
    );
  }

  /// Clean audio cache if it exceeds the maximum size or if cleanup interval has passed
  static Future<int> cleanAudioCacheIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCleanup = prefs.getInt(_lastCleanupKey) ?? 0;
    final lastCleanupDate = DateTime.fromMillisecondsSinceEpoch(lastCleanup);
    final now = DateTime.now();

    // Check if we need to run cleanup
    if (now.difference(lastCleanupDate) < _cleanupInterval) {
      // Check cache size anyway
      final cacheDir = await getTemporaryDirectory();
      final audioDir = Directory(p.join(cacheDir.path, 'ayah_audio'));
      if (!await audioDir.exists()) return 0;

      final cacheSizeMB =
          await _calculateDirectorySize(audioDir) / (1024 * 1024);
      if (cacheSizeMB < _maxAudioCacheSizeMB) {
        log(
          '📦 StorageManager: Audio cache size OK (${cacheSizeMB.toStringAsFixed(1)} MB)',
        );
        return 0;
      }
    }

    return await cleanAudioCache();
  }

  /// Force clean audio cache, keeping only recently accessed files
  static Future<int> cleanAudioCache() async {
    log('🧹 StorageManager: Starting audio cache cleanup...');

    final cacheDir = await getTemporaryDirectory();
    final audioDir = Directory(p.join(cacheDir.path, 'ayah_audio'));

    if (!await audioDir.exists()) {
      log('📦 StorageManager: No audio cache directory found');
      return 0;
    }

    int bytesFreed = 0;
    final now = DateTime.now();
    final maxAge = const Duration(
      days: 14,
    ); // Keep files accessed in last 14 days

    try {
      final files = audioDir.listSync(recursive: true);
      final fileStats = <({File file, FileStat stat})>[];

      // Collect file stats
      for (final entity in files) {
        if (entity is File) {
          final stat = await entity.stat();
          fileStats.add((file: entity, stat: stat));
        }
      }

      // Sort by access time (oldest first)
      fileStats.sort((a, b) => a.stat.accessed.compareTo(b.stat.accessed));

      // Calculate total size and target size
      int totalSize = 0;
      for (final fs in fileStats) {
        totalSize += fs.stat.size;
      }

      final targetSize = _maxAudioCacheSizeMB * 1024 * 1024;

      // Delete old files until we're under the target
      for (final fs in fileStats) {
        final file = fs.file;
        final stat = fs.stat;

        final age = now.difference(stat.accessed);

        // Delete if file is older than max age OR if we need to free space
        if (age > maxAge || totalSize > targetSize) {
          final fileSize = stat.size;
          try {
            await file.delete();
            bytesFreed += fileSize;
            totalSize -= fileSize;
            log('🗑️ Deleted: ${file.path.split('/').last}');
          } catch (e) {
            log('⚠️ Failed to delete ${file.path}: $e');
          }
        }

        // Stop if we're under target
        if (totalSize <= targetSize && age <= maxAge) {
          break;
        }
      }

      // Update last cleanup timestamp
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastCleanupKey, now.millisecondsSinceEpoch);

      log(
        '✅ StorageManager: Cleaned ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB from audio cache',
      );
    } catch (e) {
      log('❌ StorageManager: Error during cleanup: $e');
    }

    return bytesFreed;
  }

  /// Clear all downloaded audio
  static Future<int> clearAllAudioCache() async {
    log('🧹 StorageManager: Clearing all audio cache...');

    final cacheDir = await getTemporaryDirectory();
    final audioDir = Directory(p.join(cacheDir.path, 'ayah_audio'));

    if (!await audioDir.exists()) return 0;

    int bytesFreed = 0;

    try {
      bytesFreed = await _calculateDirectorySize(audioDir);
      await audioDir.delete(recursive: true);
      log(
        '✅ StorageManager: Cleared ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB',
      );
    } catch (e) {
      log('❌ StorageManager: Error clearing audio cache: $e');
    }

    return bytesFreed;
  }

  static Future<int> _calculateDirectorySize(Directory dir) async {
    int size = 0;
    try {
      await for (final entity in dir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) {
          size += await entity.length();
        }
      }
    } catch (e) {
      log('⚠️ Error calculating directory size: $e');
    }
    return size;
  }
}

/// Storage statistics container
class StorageStats {
  final int documentsSize;
  final int cacheSize;
  final int audioCacheSize;
  final int databasesSize;

  StorageStats({
    required this.documentsSize,
    required this.cacheSize,
    required this.audioCacheSize,
    required this.databasesSize,
  });

  int get totalSize => documentsSize + cacheSize;

  String get documentsSizeMB =>
      '${(documentsSize / 1024 / 1024).toStringAsFixed(1)} MB';
  String get cacheSizeMB =>
      '${(cacheSize / 1024 / 1024).toStringAsFixed(1)} MB';
  String get audioCacheSizeMB =>
      '${(audioCacheSize / 1024 / 1024).toStringAsFixed(1)} MB';
  String get databasesSizeMB =>
      '${(databasesSize / 1024 / 1024).toStringAsFixed(1)} MB';
  String get totalSizeMB =>
      '${(totalSize / 1024 / 1024).toStringAsFixed(1)} MB';

  @override
  String toString() {
    return '''
StorageStats:
  Documents: $documentsSizeMB
  Cache: $cacheSizeMB
  Audio Cache: $audioCacheSizeMB
  Databases: $databasesSizeMB
  Total: $totalSizeMB
''';
  }
}
