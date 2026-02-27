import 'package:http/http.dart' as http;

void main() async {
  final url = 'https://server7.mp3quran.net/basit/001.mp3';
  try {
    final client = http.Client();
    final request = http.Request('GET', Uri.parse(url));
    final response = await client.send(request);
    print('Status: ${response.statusCode}');
  } catch (e) {
    print('Error: $e');
  }
}
