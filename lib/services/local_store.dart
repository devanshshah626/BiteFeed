import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class LocalStore {
  static Future<Database>? _database;

  Future<Database> get _db => _database ??= getDatabasesPath().then(
    (path) => openDatabase(
      '$path/bitefeed.db',
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE cache (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      ),
    ),
  );

  bool get _usesSqlite =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<String?> read(String key) async {
    if (!_usesSqlite) {
      return (await SharedPreferences.getInstance()).getString(key);
    }
    final rows = await (await _db).query(
      'cache',
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.firstOrNull?['value'] as String?;
  }

  Future<void> write(String key, String value) async {
    if (!_usesSqlite) {
      if (!await (await SharedPreferences.getInstance()).setString(
        key,
        value,
      )) {
        throw StateError('Could not save local data');
      }
      return;
    }
    await (await _db).insert('cache', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
