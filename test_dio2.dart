import 'dart:io';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  try {
    print('Starting download...');
    await dio.download(
      'https://server11.mp3quran.net/yasser/025.mp3', // user's failing URL
      'test2.mp3',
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
