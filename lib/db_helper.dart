// lib/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static const _dbName = 'tasks.db';
  static const _dbVersion = 1;
  static const table = 'tasks';

  static Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, v) async {
        await db.execute('''
        CREATE TABLE $table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT,
          isCompleted INTEGER NOT NULL DEFAULT 0
        )
        ''');
      },
    );
  }

  static Future<int> insert(Map<String, dynamic> task) async {
    final db = await _open();
    return db.insert(table, task);
  }

  static Future<List<Map<String, dynamic>>> getAll({
    int limit = 10,
    int offset = 0,
    String? search,
  }) async {
    final db = await _open();
    String where = '';
    List<String> whereArgs = [];

    if (search != null && search.isNotEmpty) {
      where = 'WHERE title LIKE ? OR description LIKE ?';
      whereArgs = ['%$search%', '%$search%'];
    }

    final result = await db.rawQuery('''
      SELECT * FROM $table
      $where
      ORDER BY id DESC
      LIMIT $limit OFFSET $offset
    ''', whereArgs);

    return result;
  }

  static Future<int> update(int id, Map<String, dynamic> data) async {
    final db = await _open();
    return db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> delete(int id) async {
    final db = await _open();
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> count({String? search}) async {
    final db = await _open();
    String where = '';
    List<String> whereArgs = [];

    if (search != null && search.isNotEmpty) {
      where = 'WHERE title LIKE ? OR description LIKE ?';
      whereArgs = ['%$search%', '%$search%'];
    }

    final result = await db.rawQuery('SELECT COUNT(*) as total FROM $table $where', whereArgs);
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
