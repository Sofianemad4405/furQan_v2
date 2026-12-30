import 'dart:io';
import 'package:dio/dio.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  sqfliteFfiInit();
  var databaseFactory = databaseFactoryFfi;
  const dbPath = 'hadith.db';

  if (!File(dbPath).existsSync()) {
    stdout.writeln('Downloading...');
    final dio = Dio();
    await dio.download('https://github.com/Sofianemad4405/furQan_ahadith/releases/download/v1/hadith.db', dbPath);
  }

  stdout.writeln('Opening DB...');
  var db = await databaseFactory.openDatabase(dbPath);
  var result = await db.query('books');
  stdout.writeln('Books:');
  for (var row in result) {
    stdout.writeln('    BookModel(');
    stdout.writeln('      id: ${row['id']},');
    stdout.writeln('      name: "${row['name']}",');
    stdout.writeln('      titleAr: "${row['title_ar']}",');
    stdout.writeln('      titleEn: "${row['title_en']}",');
    stdout.writeln('      authorAr: "${row['author_ar']}",');
    stdout.writeln('      authorEn: "${row['author_en']}",');
    stdout.writeln('      hadithCount: ${row['hadith_count']},');
    stdout.writeln('    ),');
  }
  await db.close();
}
