import 'dart:io';

import 'package:dio/dio.dart';

class TafsirRemoteDataSource {
  final Dio _dio;

  TafsirRemoteDataSource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(minutes: 5),
              followRedirects: true,
            ),
          );

  Future<void> downloadTafsirBook(
    String url,
    String localPath, {
    void Function(double)? onProgress,
  }) async {
    final tempPath = '$localPath.tmp';
    final tempFile = File(tempPath);

    try {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      await _dio.download(
        url,
        tempPath,
        onReceiveProgress: (received, total) {
          if (onProgress != null) {
            if (total > 0) {
              onProgress((received / total).clamp(0.0, 1.0));
            } else {
              // Content-Length unknown: signal indeterminate (-1)
              onProgress(-1);
            }
          }
        },
      );

      if (!await tempFile.exists() || await tempFile.length() == 0) {
        throw Exception('Downloaded file is empty');
      }

      final targetFile = File(localPath);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempFile.rename(localPath);
    } on DioException catch (e) {
      await _cleanupTemp(tempFile);
      throw Exception('Network or file error during download: ${e.message}');
    } catch (e) {
      await _cleanupTemp(tempFile);
      throw Exception('Error during download: $e');
    }
  }

  Future<void> _cleanupTemp(File tempFile) async {
    try {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (_) {}
  }
}
