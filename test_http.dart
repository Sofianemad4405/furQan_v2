import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  try {
    print('Starting download via http...');
    final response = await http.get(Uri.parse('https://server11.mp3quran.net/yasser/025.mp3'));
    print('Status Code: ${response.statusCode}');
    if (response.statusCode == 200) {
      final file = File('test_http.mp3');
      await file.writeAsBytes(response.bodyBytes);
      print('Download complete. Size: ${response.bodyBytes.length}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
