import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DbHelper {
  static Database? _db;
  static final int _version = 1;
  static final String _tableName = "tasks";

  static Future<void> initDb() async {
    if (_db != null) {
      return;
    }
    try {
      String path = await getDatabasesPath() + 'tasks.db';
      _db = await openDatabase(
        path,
        version: _version,
        onCreate: (db, version) {
          print("Creating a new database");
          return db.execute(
            "CREATE TABLE $_tableName("
                "id INTEGER PRIMARY KEY AUTOINCREMENT, "
                "title STRING, "
                "note TEXT, "
                "date STRING, "
                "startTime STRING, "
                "endTime STRING, "
                "remind INTEGER, "
                "repeat STRING, "
                "color INTEGER, "
                "isCompleted INTEGER)",
          );
        },
      );
    } catch (e) {
      print("Error creating database: $e");
    }
  }

  static Future<int> insert(Map<String, dynamic> row) async {
    print('Insert function called');
    return await _db?.insert(_tableName, row) ?? 0;
  }

  static Future<List<Map<String, dynamic>>> query() async {
    print('Query function called');
    return await _db!.query(_tableName);
  }

  static Future<int> delete(Task task) async {
    print('Delete function called');
    return await _db!.delete(_tableName, where: 'id=?', whereArgs: [task.id]);
  }

  static Future<int> update(int id) async {
    print('Update function called');
    return await _db!.rawUpdate('''
      UPDATE $_tableName
      SET isCompleted = ?
      WHERE id = ?
    ''', [1, id]);
  }

  // ✅ NOUVELLE MÉTHODE : Mettre à jour toute la tâche
  static Future<int> updateTask(Task task) async {
    print('Update task function called');
    return await _db!.update(
      _tableName,
      task.toJson(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  static Future<int> deleteAll() async {
    print('Delete all function called');
    return await _db!.delete(_tableName);
  }
}