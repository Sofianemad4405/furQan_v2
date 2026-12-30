import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Owns one read-only asset copy. Never use this for user data.
class BundledDatabase {
  BundledDatabase(
    this.asset, {
    required this.version,
    this.directory = '',
    Database? database,
  }) : _database = database;

  final String asset;
  final String directory;
  final int version;
  Database? _database;
  Future<Database>? _opening;

  Future<File> _file() async {
    final documents = await getApplicationDocumentsDirectory();
    return File(p.join(documents.path, directory, p.basename(asset)));
  }

  Future<bool> isInstalled() async => (await _file()).exists();

  Future<Database> open() async {
    final db = _database;
    if (db != null && db.isOpen) return db;
    if (_opening != null) return _opening!;
    try {
      _opening = _open();
      return _database = await _opening!;
    } finally {
      _opening = null;
    }
  }

  Future<Database> _open() async {
    final file = await _file();
    if (await file.exists()) {
      Database? current;
      try {
        current = await openDatabase(file.path, readOnly: true);
        if (await current.getVersion() >= version) return current;
      } on DatabaseException {
        // Reinstall a damaged copy from the bundle.
      }
      await current?.close();
    }

    // An interrupted upgrade must not leave a partial database at the live path.
    final data = await rootBundle.load(asset);
    await file.parent.create(recursive: true);
    final temp = await file.parent.createTemp('reading-');
    try {
      final copy = File(p.join(temp.path, p.basename(asset)));
      await copy.writeAsBytes(Uint8List.sublistView(data), flush: true);
      await copy.rename(file.path);
    } finally {
      await temp.delete(recursive: true);
    }
    return openDatabase(file.path, readOnly: true);
  }

  Future<void> close() async {
    await _opening;
    await _database?.close();
    _database = null;
  }
}
