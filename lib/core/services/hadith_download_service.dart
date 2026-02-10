import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Service for downloading Hadith database from GitHub
class HadithDownloadService {
  static final HadithDownloadService instance = HadithDownloadService._init();
  HadithDownloadService._init();

  static const String _databaseUrl =
      'https://github.com/Sofianemad4405/furQan_ahadith/releases/download/v1/hadith.db';
  static const String _databaseFileName = 'hadith.db';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5),
    ),
  );

  /// Check if hadith database exists locally
  Future<bool> isDatabaseDownloaded() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _databaseFileName);
      return await File(path).exists();
    } catch (e) {
      log('❌ [HadithDownload] Error checking database: $e');
      return false;
    }
  }

  /// Get the local database file path
  Future<String> getDatabasePath() async {
    final dbPath = await getDatabasesPath();
    return join(dbPath, _databaseFileName);
  }

  /// Download hadith database from GitHub
  /// [onProgress] callback provides download progress (0.0 to 1.0)
  /// [onStatus] callback provides status messages
  Future<bool> downloadDatabase({
    void Function(double progress)? onProgress,
    void Function(String status)? onStatus,
  }) async {
    try {
      final path = await getDatabasePath();

      // Check if already exists
      if (await File(path).exists()) {
        log('✅ [HadithDownload] Database already exists');
        onStatus?.call('Database already exists');
        onProgress?.call(1.0);
        return true;
      }

      log('📥 [HadithDownload] Starting download from GitHub...');
      onStatus?.call('Connecting to server...');

      // Create directory if needed
      await Directory(dirname(path)).create(recursive: true);

      // Download to temporary file first
      final tempPath = '$path.tmp';

      await _dio.download(
        _databaseUrl,
        tempPath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            final mbReceived = (received / 1024 / 1024).toStringAsFixed(1);
            final mbTotal = (total / 1024 / 1024).toStringAsFixed(1);

            log(
              '📥 [HadithDownload] Progress: ${(progress * 100).toStringAsFixed(1)}% ($mbReceived MB / $mbTotal MB)',
            );

            onProgress?.call(progress);
            onStatus?.call('Downloading: $mbReceived MB / $mbTotal MB');
          }
        },
      );

      // Move temp file to final location
      await File(tempPath).rename(path);

      log('✅ [HadithDownload] Database downloaded successfully');
      onStatus?.call('Download complete!');
      onProgress?.call(1.0);

      return true;
    } on DioException catch (e) {
      log('❌ [HadithDownload] Download failed: ${e.message}');
      onStatus?.call('Download failed: ${_getErrorMessage(e)}');

      // Clean up temp file if exists
      try {
        final tempPath = '${await getDatabasePath()}.tmp';
        if (await File(tempPath).exists()) {
          await File(tempPath).delete();
        }
      } catch (_) {}

      return false;
    } catch (e) {
      log('❌ [HadithDownload] Unexpected error: $e');
      onStatus?.call('Error: $e');
      return false;
    }
  }

  /// Delete downloaded database (for reset/retry)
  Future<void> deleteDatabase() async {
    try {
      final path = await getDatabasePath();
      if (await File(path).exists()) {
        await File(path).delete();
        log('🗑️ [HadithDownload] Database deleted');
      }
    } catch (e) {
      log('❌ [HadithDownload] Error deleting database: $e');
    }
  }

  /// Get user-friendly error message
  String _getErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet.';
      case DioExceptionType.badResponse:
        return 'Server error (${e.response?.statusCode ?? 'unknown'}). Please try again.';
      case DioExceptionType.cancel:
        return 'Download cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      default:
        return e.message ?? 'Unknown error. Please try again.';
    }
  }

  /// Get estimated database size (for UI display)
  /// Returns size in MB
  double getEstimatedDatabaseSizeMB() {
    return 118.0; // Hadith.db is ~118 MB
  }
}
