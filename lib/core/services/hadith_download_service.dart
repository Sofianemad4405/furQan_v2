import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class HadithDownloadService {
  static final HadithDownloadService instance =
      HadithDownloadService._internal();

  HadithDownloadService._internal();

  static const String _dbUrl =
      'https://github.com/Sofianemad4405/furQan_ahadith/releases/download/v1/hadith.db';
  static const String _dbName = 'hadith.db';
  static const int _dbVersion = 7;
  static const String _initKey = 'hadith_db_initialized_v$_dbVersion';

  final Dio _dio = Dio();

  bool _isDownloading = false;
  double _currentProgress = 0.0;
  String? _lastError;

  bool get isDownloading => _isDownloading;
  double get currentProgress => _currentProgress;
  String? get lastError => _lastError;

  // Stream controllers to broadcast progress and completion
  final _progressController = StreamController<double>.broadcast();
  final _statusController = StreamController<DownloadStatus>.broadcast();

  Stream<double> get progressStream => _progressController.stream;
  Stream<DownloadStatus> get statusStream => _statusController.stream;

  Future<bool> isDatabaseDownloaded() async {
    final prefs = await SharedPreferences.getInstance();
    final isInit = prefs.getBool(_initKey) ?? false;
    if (!isInit) return false;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return await File(path).exists();
  }

  Future<void> startDownload() async {
    if (_isDownloading) return;

    _isDownloading = true;
    _currentProgress = 0.0;
    _lastError = null;
    _statusController.add(DownloadStatus.downloading);

    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _dbName);

      // Ensure directory exists
      final dir = Directory(dirname(path));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      log('Starting download from $_dbUrl to $path');

      await _dio.download(
        _dbUrl,
        path,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            _currentProgress = received / total;
            _progressController.add(_currentProgress);
          }
        },
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_initKey, true);

      log('Download complete');
      _isDownloading = false;
      _statusController.add(DownloadStatus.success);
    } catch (e) {
      log('Download error: $e');
      _isDownloading = false;
      _lastError = e.toString();
      _statusController.add(DownloadStatus.error);
    }
  }

  void dispose() {
    _progressController.close();
    _statusController.close();
  }
}

enum DownloadStatus { downloading, success, error }
