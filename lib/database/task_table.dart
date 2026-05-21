import 'package:sqflite/sqflite.dart';
import 'sqlite_db.dart';

/// Data-access object (DAO) for the `tasks` table.
///
/// All methods are static and obtain the database through [SQLiteDB.database],
/// so callers never need to manage the connection directly.
class TaskTable {
  static Future<Database> get _db async => SQLiteDB.database;

  /// Inserts a new task row, or replaces an existing one if the same `id` is
  /// already present. This makes upsert-style operations safe without needing
  /// a separate update path.
  static Future<void> insertTask(Map<String, dynamic> task) async {
    final db = await _db;
    await db.insert(
      'tasks',
      task,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Returns all tasks that belong to [uid], ordered chronologically by start
  /// time so callers can render them in order without extra sorting.
  static Future<List<Map<String, dynamic>>> getTasks(String uid) async {
    final db = await _db;
    return await db.query(
      'tasks',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'startHour ASC, startMinute ASC',
    );
  }

  /// Updates every column of an existing task row, matched by its `id`.
  static Future<void> updateTask(Map<String, dynamic> task) async {
    final db = await _db;
    await db.update('tasks', task, where: 'id = ?', whereArgs: [task['id']]);
  }

  /// Deletes a single task by its unique [id].
  static Future<void> deleteTask(String id) async {
    final db = await _db;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  /// Deletes every task belonging to [uid]. Used during logout cleanup and
  /// guest-task migration (removing the old 'guest' rows after reassignment).
  static Future<void> deleteAllForUser(String uid) async {
    final db = await _db;
    await db.delete('tasks', where: 'uid = ?', whereArgs: [uid]);
  }
}
