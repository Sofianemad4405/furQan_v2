import 'package:dio/dio.dart';

class TafsirRemoteDataSource {
  Future<void> downloadTafsirBook(
    String url,
    String localPath, {
    void Function(double)? onProgress,
  }) async {
    final dio = Dio();
    try {
      await dio.download(
        url,
        localPath,
        onReceiveProgress: (received, total) {
          if (onProgress != null) {
            if (total != -1) {
              onProgress(received / total);
            } else {
              // Content-Length unknown — signal indeterminate (-1)
              onProgress(-1);
            }
          }
        },
      );
    } on DioException catch (e) {
      throw Exception('Network or file error during download: ${e.message}');
    } catch (e) {
      throw Exception('Error during download: $e');
    }
  }
}
