import 'dart:io';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  final url = 'https://server11.mp3quran.net/yasser/025.mp3';
  final file = File('test_dio_resume_working.mp3');
  
  try {
    if (file.existsSync()) {
      file.deleteSync();
    }
    
    int downloaded = 0;
    int maxRetries = 10;
    int retries = 0;
    
    while (retries < maxRetries) {
      try {
        final requestOptions = Options(
          responseType: ResponseType.stream,
          headers: downloaded > 0 ? {'Range': 'bytes=$downloaded-'} : null,
        );
        
        final response = await dio.get(url, options: requestOptions);
        final raf = file.openSync(mode: FileMode.append);
        
        await for (final chunk in response.data.stream) {
          raf.writeFromSync(chunk);
          downloaded += (chunk as List<int>).length;
        }
        
        raf.closeSync();
        print('Finished downloading $downloaded bytes.');
        break; // Successfully finished
      } on DioException catch (dioError) {
        if (dioError.error is HttpException || dioError.type == DioExceptionType.connectionError || dioError.type == DioExceptionType.unknown) {
           print('Interrupted at $downloaded bytes. Retrying...');
           retries++;
           await Future.delayed(Duration(seconds: 1));
        } else {
           rethrow;
        }
      } catch (e) {
        print('Interrupted at $downloaded bytes. Retrying... ($e)');
        retries++;
        await Future.delayed(Duration(seconds: 1));
      }
    }
  } catch (e) {
    print('Fatal Error: $e');
  }
}
