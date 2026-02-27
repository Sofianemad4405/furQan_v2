import 'dart:io';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  try {
    print('Starting download...');
    await dio.download(
      'https://server8.mp3quran.net/afs/001.mp3', // example URL
      'test.mp3',
      onReceiveProgress: (receivedBytes, totalBytes) {
        if (totalBytes > 0) {
          print('Progress: ${(receivedBytes / totalBytes * 100).toStringAsFixed(1)}%');
        }
      },
    );
    print('Download complete');
  } catch (e) {
    print('Error: $e');
  }
}
