import 'dart:io';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  final url = 'https://server11.mp3quran.net/yasser/025.mp3';
  final file = File('test_dio_resume.mp3');
  
  try {
    if (file.existsSync()) {
      file.deleteSync();
    }
    
    int downloaded = 0;
    int expectedTotal = 16690043;
    
    while (downloaded < expectedTotal) {
      try {
        print('Starting/Resuming request at bytes=$downloaded-');
        
        final response = await dio.get(
          url,
          options: Options(
            responseType: ResponseType.stream,
            headers: downloaded > 0 ? {'Range': 'bytes=$downloaded-'} : null,
          ),
        );
        
        final raf = file.openSync(mode: FileMode.append);
        
        await for (final chunk in response.data.stream) {
          raf.writeFromSync(chunk);
          downloaded += (chunk as List<int>).length;
          
          if (downloaded % (1024 * 500) < 10000) {
            print('Progress: ${(downloaded / expectedTotal * 100).toStringAsFixed(1)}%');
          }
        }
        
        raf.closeSync();
        print('Stream finished cleanly.');
        break;
      } catch (e) {
        print('Interrupted at $downloaded bytes. Error: $e');
        await Future.delayed(Duration(seconds: 1)); // Small backoff
      }
    }
    
    print('Download entirely complete. Total bytes: $downloaded / $expectedTotal');
  } catch (e) {
    print('Fatal Error: $e');
  }
}
