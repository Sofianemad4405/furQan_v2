import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart' as dio_pkg;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/download_notification_service.dart';

class BulkDownloadState {
  final bool isDownloading;
  final int current;
  final int total;
  final double progress;

  const BulkDownloadState({
    this.isDownloading = false,
    this.current = 0,
    this.total = 0,
    this.progress = 0.0,
  });
}

class SingleDownloadState {
  final bool isDownloading;
  final double progress;
  final int? surahNumber;
  final int? reciterId;
  final int? moshafId;

  const SingleDownloadState({
    this.isDownloading = false, 
    this.progress = 0.0,
    this.surahNumber,
    this.reciterId,
    this.moshafId,
  });
}

/// Service for downloading and managing offline surah audio files
class SurahDownloadService {
  static SurahDownloadService? _instance;
  static SurahDownloadService get instance =>
      _instance ??= SurahDownloadService._();

  SurahDownloadService._();

  // Track active downloads to allow cancellation
  final Map<String, dio_pkg.CancelToken> _activeDownloads = {};

  // Global state for UI to listen to
  final ValueNotifier<BulkDownloadState> bulkState = ValueNotifier(
    const BulkDownloadState(),
  );

  final ValueNotifier<SingleDownloadState> singleState = ValueNotifier(
    const SingleDownloadState(),
  );

  bool _bulkDownloadCancelled = false;

  /// Cancel a bulk download
  void cancelBulkDownload() {
    _bulkDownloadCancelled = true;
    for (final cancelToken in _activeDownloads.values) {
      try {
        if (!cancelToken.isCancelled) {
          cancelToken.cancel();
        }
      } catch (_) {}
    }
    // Each owner releases its slot after cleaning up its temporary file.
    bulkState.value = const BulkDownloadState();
  }

  /// Cancel a download
  void cancelDownload({
    required int surahNumber,
    required int reciterId,
    required int moshafId,
  }) {
    final key = '${surahNumber}_${reciterId}_$moshafId';
    if (_activeDownloads.containsKey(key)) {
      try {
        if (!_activeDownloads[key]!.isCancelled) {
          _activeDownloads[key]!.cancel();
        }
        log('🛑 Download cancelled: $key');
      } catch (e) {
        log('Error cancelling download: $e');
      }
    }
    singleState.value = const SingleDownloadState();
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
    String moshafName = 'Recitation',
    String moshafNameAr = 'تلاوة',
    Function(double progress)? onProgress,
  }) async {
    // Claim the file before any await. A duplicate must never run the
    // owner's cleanup, even if cancellation is already in progress.
    final downloadKey = '${surahNumber}_${reciterId}_$moshafId';
    if (_activeDownloads.containsKey(downloadKey)) return null;
    final cancelToken = dio_pkg.CancelToken();
    _activeDownloads[downloadKey] = cancelToken;
    dio_pkg.Dio? dio;
    try {
      log('📥 Starting download: $audioUrl');

      final downloadDir = await _getDownloadDirectory();
      final fileName = _getFileName(surahNumber, reciterId, moshafId);
      final filePath = path.join(downloadDir.path, fileName);

      if (cancelToken.isCancelled) return null;

      // Always update SingleDownloadState at start
      singleState.value = SingleDownloadState(
        isDownloading: true,
        progress: 0.0,
        surahNumber: surahNumber,
        reciterId: reciterId,
        moshafId: moshafId,
      );

      // Determine local language once
      final isArabic = sl<Prefs>().locale == 'ar';

      dio = dio_pkg.Dio(
        dio_pkg.BaseOptions(
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(minutes: 10),
          followRedirects: true,
          maxRedirects: 5,
        ),
      );

      final secureAudioUrl = audioUrl.replaceFirst('http://', 'https://');
      final tempFilePath = '$filePath.tmp';
      final tempFile = File(tempFilePath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      int downloaded = 0;
      int? totalBytes;
      int retries = 0;
      const maxRetries = 5;
      var streamCompleted = false;
      DateTime lastProgressEmit = DateTime.fromMillisecondsSinceEpoch(0);

      // Try fetching headers first to get file length if possible
      try {
        final headResponse = await dio.head(
          secureAudioUrl,
          cancelToken: cancelToken,
        );
        final lengthStr = headResponse.headers.value(
          HttpHeaders.contentLengthHeader,
        );
        if (lengthStr != null) {
          totalBytes = int.tryParse(lengthStr);
        }
      } catch (_) {}

      while (retries < maxRetries && !cancelToken.isCancelled) {
        RandomAccessFile? raf;
        try {
          final isResumeAttempt = downloaded > 0;
          final options = dio_pkg.Options(
            responseType: dio_pkg.ResponseType.stream,
            receiveTimeout: const Duration(minutes: 10),
            headers: isResumeAttempt ? {'Range': 'bytes=$downloaded-'} : null,
          );

          final response = await dio.get(
            secureAudioUrl,
            options: options,
            cancelToken: cancelToken,
          );

          final statusCode = response.statusCode ?? 200;
          final isPartialContent = statusCode == HttpStatus.partialContent;

          // If server ignored Range and sent full 200 response, restart cleanly
          // instead of appending duplicate bytes onto the temp file.
          if (isResumeAttempt && !isPartialContent) {
            downloaded = 0;
          }

          // Fall back to GET Content-Length when HEAD was unavailable or omitted it.
          final getLength = int.tryParse(
            response.headers.value(HttpHeaders.contentLengthHeader) ?? '',
          );
          if (isPartialContent) {
            totalBytes = resumedFileSize(
              response.headers.value(HttpHeaders.contentRangeHeader),
              downloaded,
            );
          } else if (getLength != null && getLength > 0) {
            totalBytes = getLength;
          }

          raf = await tempFile.open(
            mode: isPartialContent && downloaded > 0
                ? FileMode.append
                : FileMode.write,
          );

          await for (final chunk in response.data.stream) {
            if (cancelToken.isCancelled) {
              await raf.close();
              throw dio_pkg.DioException.requestCancelled(
                requestOptions: response.requestOptions,
                reason: "Cancelled by user",
              );
            }

            await raf.writeFrom(chunk);
            downloaded += (chunk as List<int>).length;

            final now = DateTime.now();
            final isComplete = totalBytes != null && downloaded >= totalBytes;
            if (!isComplete &&
                now.difference(lastProgressEmit).inMilliseconds < 250) {
              continue;
            }
            lastProgressEmit = now;

            // Report progress
            final progress = (totalBytes != null && totalBytes > 0)
                ? (downloaded / totalBytes).clamp(0.0, 1.0)
                : 0.0;
            if (onProgress != null) onProgress(progress);
            singleState.value = SingleDownloadState(
              isDownloading: true,
              progress: progress,
              surahNumber: surahNumber,
              reciterId: reciterId,
              moshafId: moshafId,
            );
            if (!bulkState.value.isDownloading) {
              DownloadNotificationService.instance.showSingleProgress(
                surahName: surahName,
                reciterName: reciterName,
                progress: progress,
                isArabic: isArabic,
              );
            }
          }

          await raf.close();
          if (downloaded <= 0) {
            throw Exception('Downloaded audio stream was empty');
          }
          // If we finish the stream normally, break the retry loop
          streamCompleted = true;
          break;
        } on dio_pkg.DioException catch (e) {
          if (raf != null) {
            try {
              await raf.close();
            } catch (_) {}
          }
          if (e.type == dio_pkg.DioExceptionType.cancel ||
              cancelToken.isCancelled) {
            rethrow;
          }
          // Fail fast on permanent client errors (except 408 timeout / 429 rate-limit).
          final code = e.response?.statusCode;
          if (code != null &&
              code >= 400 &&
              code < 500 &&
              code != 408 &&
              code != 429) {
            rethrow;
          }
          // Connection closed or timed out
          retries++;
          if (retries >= maxRetries) rethrow; // Give up
          log(
            '⚠️ Interrupted at $downloaded bytes. Retrying ($retries/$maxRetries)...',
          );
          await Future.delayed(const Duration(seconds: 1));
        } catch (e) {
          if (raf != null) {
            try {
              await raf.close();
            } catch (_) {}
          }
          retries++;
          if (retries >= maxRetries) rethrow;
          log(
            '⚠️ Interrupted at $downloaded bytes. Retrying ($retries/$maxRetries). Error: $e',
          );
          await Future.delayed(const Duration(seconds: 1));
        }
      }

      // The loop also exits when the download is cancelled while waiting to
      // retry; a partial temp file must never be promoted to a finished one.
      final tempLength = await tempFile.exists() ? await tempFile.length() : 0;
      final failure = validateCompletedDownload(
        cancelled: cancelToken.isCancelled,
        streamCompleted: streamCompleted,
        bytesOnDisk: tempLength,
        expectedBytes: totalBytes,
      );
      if (failure != null) throw Exception(failure);
      await tempFile.rename(filePath);

      // Save download metadata
      await _saveDownloadMetadata(
        surahNumber: surahNumber,
        reciterId: reciterId,
        moshafId: moshafId,
        reciterName: reciterName,
        surahName: surahName,
        filePath: filePath,
        moshafName: moshafName,
        moshafNameAr: moshafNameAr,
      );

      log('✅ Download complete: $filePath');
      singleState.value = const SingleDownloadState();
      
      if (!bulkState.value.isDownloading) {
        DownloadNotificationService.instance.showSingleComplete(
          surahName: surahName,
          reciterName: reciterName,
          isArabic: isArabic,
        );
      }
      
      return filePath;
    } catch (e) {
      log('❌ Download error (likely cancelled): $e');
      // Clean up partial temp file if download failed/cancelled
      try {
        final fileName = _getFileName(surahNumber, reciterId, moshafId);
        final downloadDir = await _getDownloadDirectory();
        final tempFile = File(path.join(downloadDir.path, '$fileName.tmp'));
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
      singleState.value = const SingleDownloadState();
      
      if (!bulkState.value.isDownloading) {
        DownloadNotificationService.instance.dismissSingle();
      }
      
      return null;
    } finally {
      dio?.close(force: true);
      _activeDownloads.remove(downloadKey);
    }
  }

  /// A 206 Content-Length describes only the returned slice. Accept it only
  /// when it starts at our offset and reaches the end of the audio file.
  @visibleForTesting
  static int resumedFileSize(String? range, int offset) {
    final match = RegExp(r'^bytes (\d+)-(\d+)/(\d+)$', caseSensitive: false)
        .firstMatch(range?.trim() ?? '');
    if (match != null) {
      final start = int.parse(match[1]!);
      final end = int.parse(match[2]!);
      final size = int.parse(match[3]!);
      if (start == offset && end >= start && end == size - 1) return size;
    }
    throw const FormatException('Invalid or incomplete audio byte range');
  }

  /// Returns why a finished download loop must not be saved, or null when the
  /// temp file is a complete download.
  @visibleForTesting
  static String? validateCompletedDownload({
    required bool cancelled,
    required bool streamCompleted,
    required int bytesOnDisk,
    int? expectedBytes,
  }) {
    if (cancelled) return 'Download cancelled';
    if (!streamCompleted) return 'Download did not finish';
    if (bytesOnDisk <= 0) return 'Downloaded audio file is empty';
    if (expectedBytes != null &&
        expectedBytes > 0 &&
        bytesOnDisk != expectedBytes) {
      return 'Downloaded $bytesOnDisk of $expectedBytes bytes';
    }
    return null;
  }

  /// Download multiple surahs in sequence (background safe)
  Future<void> downloadAllSurahs({
    required List<int> surahsToDownload,
    required int reciterId,
    required int moshafId,
    required String reciterName,
    required Map<int, String> surahNames,
    required String? Function(int) getAudioUrl,
    String moshafName = 'Recitation',
    String moshafNameAr = 'تلاوة',
    bool isArabic = false,
    Function(int successCount)? onComplete,
  }) async {
    if (bulkState.value.isDownloading) return;

    _bulkDownloadCancelled = false;
    DownloadNotificationService.instance.resetBulkThrottle();
    DownloadNotificationService.instance.showProgress(
      reciterName: reciterName, 
      current: 1, 
      total: surahsToDownload.length, 
      currentSurahProgress: 0.0, 
      isArabic: isArabic,
    );
    
    bulkState.value = BulkDownloadState(
      isDownloading: true,
      current: 0,
      total: surahsToDownload.length,
      progress: 0.0,
    );

    int successCount = 0;

    for (final surahNum in surahsToDownload) {
      if (_bulkDownloadCancelled) break;

      final url = getAudioUrl(surahNum);
      if (url == null) continue;

      bulkState.value = BulkDownloadState(
        isDownloading: true,
        current: successCount + 1,
        total: surahsToDownload.length,
        progress: 0.0,
      );

      final result = await downloadSurah(
        audioUrl: url,
        surahNumber: surahNum,
        reciterId: reciterId,
        moshafId: moshafId,
        reciterName: reciterName,
        surahName: surahNames[surahNum] ?? 'Surah $surahNum',
        moshafName: moshafName,
        moshafNameAr: moshafNameAr,
        onProgress: (p) {
          if (!_bulkDownloadCancelled) {
            final current = successCount + 1;
            bulkState.value = BulkDownloadState(
              isDownloading: true,
              current: current,
              total: surahsToDownload.length,
              progress: p,
            );
            DownloadNotificationService.instance.showProgress(
              reciterName: reciterName,
              current: current,
              total: surahsToDownload.length,
              currentSurahProgress: p,
              isArabic: isArabic,
            );
          }
        },
      );

      if (result != null) successCount++;
    }

    bulkState.value = const BulkDownloadState();

    if (!_bulkDownloadCancelled) {
      DownloadNotificationService.instance.showComplete(
        reciterName: reciterName,
        count: successCount,
        isArabic: isArabic,
      );
    } else {
      DownloadNotificationService.instance.dismiss();
    }

    onComplete?.call(successCount);
  }

  /// Save download metadata to SharedPreferences
  Future<void> _saveDownloadMetadata({
    required int surahNumber,
    required int reciterId,
    required int moshafId,
    required String reciterName,
    required String surahName,
    required String filePath,
    String moshafName = 'Recitation',
    String moshafNameAr = 'تلاوة',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final downloads = prefs.getStringList(_downloadedSurahsKey) ?? [];

    // Create a unique key for this download
    final key = '${surahNumber}_${reciterId}_$moshafId';
    final metadata =
        '$key|$surahName|$reciterName|$filePath|${DateTime.now().toIso8601String()}|$moshafName|$moshafNameAr';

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
                moshafName: parts.length > 5 ? parts[5] : 'Recitation',
                moshafNameAr: parts.length > 6 ? parts[6] : 'تلاوة',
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
  final String moshafName;
  final String moshafNameAr;

  const DownloadedSurah({
    required this.surahNumber,
    required this.reciterId,
    required this.moshafId,
    required this.surahName,
    required this.reciterName,
    required this.filePath,
    required this.downloadDate,
    this.moshafName = 'Recitation',
    this.moshafNameAr = 'تلاوة',
  });
}
