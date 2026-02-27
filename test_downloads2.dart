import 'package:http/http.dart' as http;

void main() async {
  final request = http.Request('HEAD', Uri.parse('https://cdn.alfurrqan.me/Tafaseer/ar_ma3any.json'));
  final response = await http.Client().send(request);
  print('Headers: ${response.headers}');
  print('Content-Length: ${response.contentLength}');
}
