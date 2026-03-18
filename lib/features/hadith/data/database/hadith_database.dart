import 'dart:developer';
import 'dart:io';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Singleton class for managing the Hadith SQLite database
class HadithDatabase {
  static final HadithDatabase instance = HadithDatabase._init();
  static Database? _database;

  HadithDatabase._init();

  /// Database version - increment when schema changes
  static const int _dbVersion = 7;

  /// Key for tracking initialization status
  static const String _initKey = 'hadith_db_initialized_v$_dbVersion';

  /// Get database instance
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDB('hadith.db');
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    final prefs = await SharedPreferences.getInstance();
    final isInit = prefs.getBool(_initKey) ?? false;

    // Check if database exists in internal storage
    final exists = await databaseExists(path);

    if (!exists || !isInit) {
      log(
        '📦 [HadithDB] Database not found in storage or not initialized. Expecting download to have completed...',
      );
      throw Exception(
        'Hadith database not downloaded. Please download it first.',
      );
    }

    return await openDatabase(path, version: _dbVersion, onUpgrade: _upgradeDB);
  }

  /// Handle database upgrades
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    log('📦 [HadithDB] Upgrading database from v$oldVersion to v$newVersion');
    // If upgrading, we can just replace the file by deleting it and letting _initDB copy it again next time,
    // or perform migrations. Since it's bundled in assets, replacing is safest.
  }

  /// Check if database is already populated and initialized for current version
  Future<bool> isInitialized() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isInit = prefs.getBool(_initKey) ?? false;

      if (!isInit) return false;

      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'hadith.db');
      return await File(path).exists();
    } catch (e) {
      return false;
    }
  }

  /// Close the database
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
    _database = null;
  }

  /// Reset database (for debugging/testing)
  Future<void> reset() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hadith.db');

    await close();
    await deleteDatabase(path);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_initKey);

    _database = null;
    log('🗑️ [HadithDB] Database reset');
  }
}
