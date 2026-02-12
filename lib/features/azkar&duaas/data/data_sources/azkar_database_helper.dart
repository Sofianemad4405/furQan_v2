import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AzkarDatabaseHelper {
  static final AzkarDatabaseHelper instance = AzkarDatabaseHelper._init();
  static Database? _database;

  AzkarDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('azkar_user_data.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    // Favorites table
    // Storing zekr_id as TEXT to be flexible, but usually it is int.
    await db.execute('''
      CREATE TABLE azkar_favorites (
        zekr_id INTEGER PRIMARY KEY
      )
    ''');

    // Reminders table
    await db.execute('''
      CREATE TABLE azkar_reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        zekr_id INTEGER NOT NULL,
        time TEXT NOT NULL, 
        is_enabled INTEGER NOT NULL,
        title TEXT,
        body TEXT
      )
    ''');
  }

  // Favorites Operations
  Future<void> toggleFavorite(int zekrId) async {
    final db = await database;
    final exists = await isFavorite(zekrId);
    if (exists) {
      await db.delete(
        'azkar_favorites',
        where: 'zekr_id = ?',
        whereArgs: [zekrId],
      );
    } else {
      await db.insert('azkar_favorites', {'zekr_id': zekrId});
    }
  }

  Future<bool> isFavorite(int zekrId) async {
    final db = await database;
    final maps = await db.query(
      'azkar_favorites',
      where: 'zekr_id = ?',
      whereArgs: [zekrId],
    );
    return maps.isNotEmpty;
  }

  Future<List<int>> getFavorites() async {
    final db = await database;
    final result = await db.query('azkar_favorites');
    return result.map((json) => json['zekr_id'] as int).toList();
  }

  // Reminders Operations
  Future<int> addReminder(
    int zekrId,
    String time,
    String title,
    String body,
  ) async {
    final db = await database;
    return await db.insert('azkar_reminders', {
      'zekr_id': zekrId,
      'time': time,
      'is_enabled': 1,
      'title': title,
      'body': body,
    });
  }

  Future<void> deleteReminder(int id) async {
    final db = await database;
    await db.delete('azkar_reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateReminderStatus(int id, bool isEnabled) async {
    final db = await database;
    await db.update(
      'azkar_reminders',
      {'is_enabled': isEnabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getReminders() async {
    final db = await database;
    return await db.query('azkar_reminders');
  }

  Future<List<Map<String, dynamic>>> getRemindersForZekr(int zekrId) async {
    final db = await database;
    return await db.query(
      'azkar_reminders',
      where: 'zekr_id = ?',
      whereArgs: [zekrId],
    );
  }
}
