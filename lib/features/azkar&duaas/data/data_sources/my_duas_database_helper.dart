import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';

class MyDuasDatabaseHelper {
  static final MyDuasDatabaseHelper instance = MyDuasDatabaseHelper._init();
  static Database? _database;

  MyDuasDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('my_duas_data.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE my_duas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        arabic_text TEXT NOT NULL,
        translated_text TEXT,
        repeat_count INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<int> addDua(
    String arabicText,
    String translation,
    int repeatCount,
  ) async {
    final db = await database;
    return await db.insert('my_duas', {
      'arabic_text': arabicText,
      'translated_text': translation,
      'repeat_count': repeatCount,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteDua(int id) async {
    final db = await database;
    // Strip offset if it was added
    final realId = id >= 1000000 ? id - 1000000 : id;
    await db.delete('my_duas', where: 'id = ?', whereArgs: [realId]);
  }

  Future<List<ZikrItemEntity>> getMyDuas() async {
    final db = await database;
    final result = await db.query('my_duas', orderBy: 'created_at DESC');

    return result
        .map(
          (json) => ZikrItemEntity(
            id:
                (json['id'] as int) +
                1000000, // Offset to avoid returning matching IDs with static azkar
            arabicText: json['arabic_text'] as String,
            translatedText: json['translated_text'] as String? ?? '',
            languageArabicTranslatedText: '',
            repeatCount: json['repeat_count'] as int,
            audioUrl: '',
          ),
        )
        .toList();
  }
}
