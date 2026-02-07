import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:furqan/features/discover/data/models/topic_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class DiscoverLocalDataSource {
  Database? _database;
  String? _databasePath;

  static const String _fileName = 'topics.db';
  static const String _assetPath = 'assets/topics/$_fileName';

  Future<void> init() async {
    await _openDatabase();
  }

  /// Get the path to the database directory
  Future<String> _getDatabasePath() async {
    if (_databasePath != null) return _databasePath!;

    final appDir = await getApplicationDocumentsDirectory();
    _databasePath = p.join(appDir.path, 'topics_databases');

    // Create directory if it doesn't exist
    final dir = Directory(_databasePath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    return _databasePath!;
  }

  /// Copy database from assets to documents directory if not exists
  Future<String> _ensureDatabaseExists() async {
    final dbPath = await _getDatabasePath();
    final targetPath = p.join(dbPath, _fileName);

    // Check if file already exists
    if (await File(targetPath).exists()) {
      return targetPath;
    }

    // Copy from assets
    try {
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes, flush: true);
      log('✅ Copied topics database');
    } catch (e) {
      log('❌ Failed to copy topics database: $e');
      rethrow;
    }

    return targetPath;
  }

  /// Open the topics database
  Future<Database> _openDatabase() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    final dbPath = await _ensureDatabaseExists();
    _database = await openDatabase(dbPath, readOnly: true);
    return _database!;
  }

  Map<String, String> _localizationMap = {};

  Future<void> _loadLocalization() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/topics_localization.json',
      );
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      _localizationMap = jsonMap.map(
        (key, value) => MapEntry(key, value.toString()),
      );
    } catch (e) {
      log('❌ Failed to load topics localization: $e');
    }
  }

  Future<List<TopicModel>> getAllTopics() async {
    try {
      if (_localizationMap.isEmpty) {
        await _loadLocalization();
      }

      final db = await _openDatabase();
      final results = await db.query('topics', orderBy: 'name ASC');
      return results.map((map) {
        final mutableMap = Map<String, dynamic>.from(map);
        final name = mutableMap['name'] as String;
        // If arabic_name is missing, try to get it from our map
        if (mutableMap['arabic_name'] == null) {
          mutableMap['arabic_name'] = _localizationMap[name];
        }
        return TopicModel.fromMap(mutableMap);
      }).toList();
    } catch (e) {
      log('❌ Error getting all topics: $e');
      return [];
    }
  }

  Future<List<TopicModel>> searchTopics(String query) async {
    if (query.isEmpty) return getAllTopics();

    try {
      if (_localizationMap.isEmpty) {
        await _loadLocalization();
      }

      final db = await _openDatabase();
      final results = await db.query(
        'topics',
        where: 'name LIKE ? OR arabic_name LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'name ASC',
      );
      return results.map((map) {
        final mutableMap = Map<String, dynamic>.from(map);
        final name = mutableMap['name'] as String;
        if (mutableMap['arabic_name'] == null) {
          mutableMap['arabic_name'] = _localizationMap[name];
        }
        return TopicModel.fromMap(mutableMap);
      }).toList();
    } catch (e) {
      log('❌ Error searching topics: $e');
      return [];
    }
  }

  Future<TopicModel?> getTopicById(int id) async {
    try {
      final db = await _openDatabase();
      final results = await db.query(
        'topics',
        where: 'topic_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (results.isEmpty) return null;
      return TopicModel.fromMap(results.first);
    } catch (e) {
      log('❌ Error getting topic by id: $e');
      return null;
    }
  }

  Future<void> dispose() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
