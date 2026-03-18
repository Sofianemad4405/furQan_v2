import 'dart:io';
import 'package:dio/dio.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

void main() async {
  sqfliteFfiInit();
  var databaseFactory = databaseFactoryFfi;
  final dbPath = 'hadith.db';

  if (!File(dbPath).existsSync()) {
    print('Downloading...');
    final dio = Dio();
    await dio.download('https://github.com/Sofianemad4405/furQan_ahadith/releases/download/v1/hadith.db', dbPath);
  }

  print('Opening DB...');
  var db = await databaseFactory.openDatabase(dbPath);
  var result = await db.query('books');
  print('Books:');
  for (var row in result) {
    print('    BookModel(');
    print('      id: ${row['id']},');
    print('      name: "${row['name']}",');
    print('      titleAr: "${row['title_ar']}",');
    print('      titleEn: "${row['title_en']}",');
    print('      authorAr: "${row['author_ar']}",');
    print('      authorEn: "${row['author_en']}",');
    print('      hadithCount: ${row['hadith_count']},');
    print('    ),');
  }
}
