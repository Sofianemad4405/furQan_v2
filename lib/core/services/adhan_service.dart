import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class AdhanReciter {
  final String id;
  final String nameEn;
  final String nameAr;
  final String audioUrl;

  AdhanReciter({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.audioUrl,
  });

  factory AdhanReciter.fromJson(Map<String, dynamic> json) {
    return AdhanReciter(
      id: json['id'] as String,
      nameEn: json['name_en'] as String,
      nameAr: json['name_ar'] as String,
      audioUrl: json['audio_url'] as String,
    );
  }

  String getName(bool isArabic) => isArabic ? nameAr : nameEn;

  String get fileName => 'adhan_$id.mp3';
}

class AdhanService {
  final Dio _dio = Dio();

  Future<List<AdhanReciter>> getReciters() async {
    final String jsonString = await rootBundle.loadString(
      'assets/data/adhan_reciters.json',
    );
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((json) => AdhanReciter.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<String> _getDownloadPath() async {
    final directory = await getApplicationSupportDirectory();
    final adhanDir = Directory('${directory.path}/adhans');
    if (!await adhanDir.exists()) {
      await adhanDir.create(recursive: true);
    }
    return adhanDir.path;
  }

  Future<bool> isAdhanDownloaded(String reciterId) async {
    if (reciterId == 'makkah') return true; // Bundled
    final path = await getAdhanFilePath(reciterId);
    return path != null;
  }

  Future<String?> getAdhanFilePath(String reciterId) async {
    final fileName = 'adhan_$reciterId.mp3';
    final newPath = await _getDownloadPath();
    final newFile = File('$newPath/$fileName');

    if (await newFile.exists()) {
      return newFile.path;
    }

    // Migration/Check old paths (Documents or External)
    try {
      final List<Directory> oldDirs = [
        await getApplicationDocumentsDirectory(),
      ];

      if (Platform.isAndroid) {
        final List<Directory>? extDirs = await getExternalStorageDirectories(
          type: StorageDirectory.music,
        );
        if (extDirs != null) oldDirs.addAll(extDirs);
      }

      for (final oldDir in oldDirs) {
        final oldFile = File('${oldDir.path}/adhans/$fileName');
        if (await oldFile.exists()) {
          if (oldFile.path != newFile.path) {
            await oldFile.copy(newFile.path);
            log('🚚 Migrated adhan file for $reciterId to $newPath');
          }
          return newFile.path;
        }
      }
    } catch (e) {
      log('⚠️ Error checking old adhan path: $e');
    }

    return null;
  }

  Future<void> downloadAdhan(
    AdhanReciter reciter,
    Function(double) onProgress,
  ) async {
    final path = await _getDownloadPath();
    final savePath = '$path/${reciter.fileName}';

    await _dio.download(
      reciter.audioUrl,
      savePath,
      options: Options(
        headers: {'User-Agent': 'FurQanApp/1.0', 'Accept': '*/*'},
      ),
      onReceiveProgress: (received, total) {
        if (total != -1) {
          onProgress(received / total);
        }
      },
    );
  }
}
