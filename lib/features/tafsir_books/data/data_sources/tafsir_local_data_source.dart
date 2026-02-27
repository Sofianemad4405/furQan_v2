import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TafsirLocalDataSource {
  final SharedPreferences prefs;

  TafsirLocalDataSource(this.prefs);

  Future<String> getBookPath(String bookId) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = '$bookId.json';
    return '${directory.path}/taafaseer/$fileName';
  }

  Future<bool> isBookDownloaded(String bookId) async {
    final path = await getBookPath(bookId);
    return File(path).exists();
  }

  Future<void> ensureDirectoryExists() async {
    final directory = await getApplicationDocumentsDirectory();
    final targetDir = Directory('${directory.path}/taafaseer');
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
  }
}
