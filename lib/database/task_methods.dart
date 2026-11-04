import 'package:sqflite/sqflite.dart';

import 'database_tables.dart';

/// CRUD helpers for the `tasks` table.
///
/// Store [taskDateTime] as an ISO-8601 string (for example,
/// `2026-10-28T15:30:00.000`). IDs are supplied by the caller.
class TaskMethods {
  TaskMethods._();

  static Future<int> insertTask({
    required String id,
    required String userId,
    required String title,
    required DateTime taskDateTime,
    String taskType = 'assignment',
    bool isCompleted = false,
    String syncStatus = 'pending',
  }) async {
    final db = await DatabaseHelper.instance.database;
    return db.insert('tasks', {
      'id': id,
      'user_id': userId,
      'title': title,
      'task_datetime': taskDateTime.toIso8601String(),
      'task_type': taskType,
      'is_completed': isCompleted ? 1 : 0,
      'sync_status': syncStatus,
    });
  }

  static Future<List<Map<String, Object?>>> getTasksForUser(
    String userId, {
    bool? isCompleted,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final whereParts = <String>['user_id = ?'];
    final whereArgs = <Object?>[userId];
    if (isCompleted != null) {
      whereParts.add('is_completed = ?');
      whereArgs.add(isCompleted ? 1 : 0);
    }

    return db.query(
      'tasks',
      where: whereParts.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'task_datetime ASC',
    );
  }

  static Future<Map<String, Object?>?> getTaskById(String id) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  static Future<int> updateTask({
    required String id,
    required String title,
    required DateTime taskDateTime,
    required String taskType,
    required bool isCompleted,
    required String syncStatus,
  }) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'tasks',
      {
        'title': title,
        'task_datetime': taskDateTime.toIso8601String(),
        'task_type': taskType,
        'is_completed': isCompleted ? 1 : 0,
        'sync_status': syncStatus,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> setTaskCompleted({
    required String id,
    required bool isCompleted,
  }) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'tasks',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deleting a task also deletes its subtasks through ON DELETE CASCADE.
  static Future<int> deleteTask(String id) async {
    final db = await DatabaseHelper.instance.database;
    return db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}