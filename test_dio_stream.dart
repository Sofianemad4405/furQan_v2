import 'dart:io';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  try {
    print('Starting stream via Dio...');
    final response = await dio.get(
      'https://server11.mp3quran.net/yasser/025.mp3',
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          'Accept': '*/*'
        },
      ),
    );
    
    final file = File('test_dio_stream.mp3');
    final raf = file.openSync(mode: FileMode.write);
    int downloaded = 0;
    
    await for (final chunk in response.data.stream) {
      raf.writeFromSync(chunk);
      downloaded += (chunk as List<int>).length;
      if (downloaded % (1024 * 500) < 10000) {
        print('Downloaded: ${(downloaded / 1024 / 1024).toStringAsFixed(2)} MB');
      }
    }
    
    raf.closeSync();
    print('Stream completed successfully.');
  } catch (e) {
    print('Error during stream: $e');
  }
}
