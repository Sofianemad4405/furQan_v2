import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  final response = await dio.get('https://cdn.alfurrqan.me/Tafaseer/ar_ma3any.json', options: Options(responseType: ResponseType.stream));
  print('Headers: ${response.headers.value("content-length")}');
}
