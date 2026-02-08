import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';

/// Service for downloading and managing offline surah audio files
class SurahDownloadService {
  static SurahDownloadService? _instance;
  static SurahDownloadService get instance =>
      _instance ??= SurahDownloadService._();

  SurahDownloadService._();

  // Track active downloads to allow cancellation
  final Map<String, http.Client> _activeDownloads = {};

  /// Cancel a download
  void cancelDownload({
    required int surahNumber,
    required int reciterId,
    required int moshafId,
  }) {
    final key = '${surahNumber}_${reciterId}_$moshafId';
    if (_activeDownloads.containsKey(key)) {
      try {
        _activeDownloads[key]?.close();
        _activeDownloads.remove(key);
        log('🛑 Download cancelled: $key');
      } catch (e) {
        log('Error cancelling download: $e');
      }
    }
  }

  /// Key prefix for storing downloaded surah info in SharedPreferences
  static const String _downloadedSurahsKey = 'downloaded_surahs';

  /// Get the download directory for surah audio files
  Future<Directory> _getDownloadDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory(path.join(appDir.path, 'surah_downloads'));
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    return downloadDir;
  }

  /// Generate a unique filename for a downloaded surah
  String _getFileName(int surahNumber, int reciterId, int moshafId) {
    final surahPadded = surahNumber.toString().padLeft(3, '0');
    return 'surah_${surahPadded}_reciter_${reciterId}_moshaf_$moshafId.mp3';
  }

  /// Check if a surah is downloaded for a specific reciter/moshaf
  Future<bool> isSurahDownloaded({
    required int surahNumber,
    required int reciterId,
    required int moshafId,
  }) async {
    final downloadDir = await _getDownloadDirectory();
    final fileName = _getFileName(surahNumber, reciterId, moshafId);
    final file = File(path.join(downloadDir.path, fileName));
    return await file.exists();
  }

  /// Get the local file path for a downloaded surah
  Future<String?> getDownloadedSurahPath({
    required int surahNumber,
    required int reciterId,
    required int moshafId,
  }) async {
    final downloadDir = await _getDownloadDirectory();
    final fileName = _getFileName(surahNumber, reciterId, moshafId);
    final file = File(path.join(downloadDir.path, fileName));
    if (await file.exists()) {
      return file.path;
    }
    return null;
  }

  /// Download a surah audio file
  /// Returns the local file path on success, null on failure
  /// [onProgress] callback receives progress from 0.0 to 1.0
  Future<String?> downloadSurah({
    required String audioUrl,
    required int surahNumber,
    required int reciterId,
    required int moshafId,
    required String reciterName,
    required String surahName,
    Function(double progress)? onProgress,
  }) async {
    try {
      log('📥 Starting download: $audioUrl');

      final downloadDir = await _getDownloadDirectory();
      final fileName = _getFileName(surahNumber, reciterId, moshafId);
      final filePath = path.join(downloadDir.path, fileName);
      final file = File(filePath);

      final downloadKey = '${surahNumber}_${reciterId}_$moshafId';

      // Allow only one download of same file at a time
      if (_activeDownloads.containsKey(downloadKey)) {
        log('⚠️ Download already in progress for $downloadKey');
        return null;
      }

      final client = http.Client();
      _activeDownloads[downloadKey] = client;

      final request = http.Request('GET', Uri.parse(audioUrl));
      final response = await client.send(request);

      if (response.statusCode != 200) {
        log('❌ Download failed: HTTP ${response.statusCode}');
        return null;
      }

      final totalBytes = response.contentLength ?? 0;
      int receivedBytes = 0;

      // Open file for writing
      final sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        receivedBytes += chunk.length;

        if (totalBytes > 0 && onProgress != null) {
          final progress = receivedBytes / totalBytes;
          onProgress(progress);
        }
      }

      await sink.close();

      // Save download metadata
      await _saveDownloadMetadata(
        surahNumber: surahNumber,
        reciterId: reciterId,
        moshafId: moshafId,
        reciterName: reciterName,
        surahName: surahName,
        filePath: filePath,
      );

      log('✅ Download complete: $filePath');
      return filePath;
    } catch (e) {
      log('❌ Download error (likely cancelled): $e');
      // Clean up partial file if download failed/cancelled
      try {
        final fileName = _getFileName(surahNumber, reciterId, moshafId);
        final downloadDir = await _getDownloadDirectory();
        final file = File(path.join(downloadDir.path, fileName));
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
      return null;
    } finally {
      // Clean up from active downloads map
      final downloadKey = '${surahNumber}_${reciterId}_$moshafId';
      if (_activeDownloads.containsKey(downloadKey)) {
        _activeDownloads[downloadKey]?.close();
        _activeDownloads.remove(downloadKey);
      }
    }
  }

  /// Save download metadata to SharedPreferences
  Future<void> _saveDownloadMetadata({
    required int surahNumber,
    required int reciterId,
    required int moshafId,
    required String reciterName,
    required String surahName,
    required String filePath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final downloads = prefs.getStringList(_downloadedSurahsKey) ?? [];

    // Create a unique key for this download
    final key = '${surahNumber}_${reciterId}_$moshafId';
    final metadata =
        '$key|$surahName|$reciterName|$filePath|${DateTime.now().toIso8601String()}';

    // Remove existing entry if any
    downloads.removeWhere((d) => d.startsWith('$key|'));
    downloads.add(metadata);

    await prefs.setStringList(_downloadedSurahsKey, downloads);
  }

  /// Get list of all downloaded surahs with metadata
  Future<List<DownloadedSurah>> getDownloadedSurahs() async {
    final prefs = await SharedPreferences.getInstance();
    final downloads = prefs.getStringList(_downloadedSurahsKey) ?? [];

    final List<DownloadedSurah> result = [];

    for (final metadata in downloads) {
      final parts = metadata.split('|');
      if (parts.length >= 5) {
        final keyParts = parts[0].split('_');
        if (keyParts.length == 3) {
          final surahNumber = int.tryParse(keyParts[0]) ?? 0;
          final reciterId = int.tryParse(keyParts[1]) ?? 0;
          final moshafId = int.tryParse(keyParts[2]) ?? 0;

          // Verify file still exists
          final file = File(parts[3]);
          if (await file.exists()) {
            result.add(
              DownloadedSurah(
                surahNumber: surahNumber,
                reciterId: reciterId,
                moshafId: moshafId,
                surahName: parts[1],
                reciterName: parts[2],
                filePath: parts[3],
                downloadDate: DateTime.tryParse(parts[4]) ?? DateTime.now(),
              ),
            );
          }
        }
      }
    }

    // Sort by surah number
    result.sort((a, b) => a.surahNumber.compareTo(b.surahNumber));
    return result;
  }

  /// Delete a downloaded surah
  Future<bool> deleteSurah({
    required int surahNumber,
    required int reciterId,
    required int moshafId,
  }) async {
    try {
      final downloadDir = await _getDownloadDirectory();
      final fileName = _getFileName(surahNumber, reciterId, moshafId);
      final file = File(path.join(downloadDir.path, fileName));

      if (await file.exists()) {
        await file.delete();
      }

      // Remove from metadata
      final prefs = await SharedPreferences.getInstance();
      final downloads = prefs.getStringList(_downloadedSurahsKey) ?? [];
      final key = '${surahNumber}_${reciterId}_$moshafId';
      downloads.removeWhere((d) => d.startsWith('$key|'));
      await prefs.setStringList(_downloadedSurahsKey, downloads);

      log('🗑️ Deleted surah: $fileName');
      return true;
    } catch (e) {
      log('❌ Delete error: $e');
      return false;
    }
  }

  /// Get total size of downloaded surahs in bytes
  Future<int> getTotalDownloadSize() async {
    final downloads = await getDownloadedSurahs();
    int totalSize = 0;

    for (final download in downloads) {
      final file = File(download.filePath);
      if (await file.exists()) {
        totalSize += await file.length();
      }
    }

    return totalSize;
  }

  /// Delete all downloaded surahs
  Future<void> deleteAllDownloads() async {
    final downloadDir = await _getDownloadDirectory();
    if (await downloadDir.exists()) {
      await downloadDir.delete(recursive: true);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_downloadedSurahsKey);

    log('🗑️ All downloads deleted');
  }
}

/// Model class for a downloaded surah
class DownloadedSurah {
  final int surahNumber;
  final int reciterId;
  final int moshafId;
  final String surahName;
  final String reciterName;
  final String filePath;
  final DateTime downloadDate;

  const DownloadedSurah({
    required this.surahNumber,
    required this.reciterId,
    required this.moshafId,
    required this.surahName,
    required this.reciterName,
    required this.filePath,
    required this.downloadDate,
  });
}
