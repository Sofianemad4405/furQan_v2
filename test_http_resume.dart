import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  final url = 'https://server11.mp3quran.net/yasser/025.mp3';
  final file = File('test_http_resume.mp3');
  
  try {
    if (file.existsSync()) {
      file.deleteSync();
    }
    
    int downloaded = 0;
    int expectedTotal = 16690043;
    
    while (downloaded < expectedTotal) {
      try {
        print('Starting/Resuming request at bytes=$downloaded-');
        
        final request = http.Request('GET', Uri.parse(url));
        if (downloaded > 0) {
          request.headers['Range'] = 'bytes=$downloaded-';
        }
        
        final response = await http.Client().send(request);
        final raf = file.openSync(mode: FileMode.append);
        
        await for (final chunk in response.stream) {
          raf.writeFromSync(chunk);
          downloaded += chunk.length;
          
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
