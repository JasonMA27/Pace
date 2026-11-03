import 'package:sqflite/sqflite.dart';

import 'database_tables.dart';

/// CRUD helpers for the `subtasks` table. IDs are supplied by the caller.
class SubtaskMethods {
  SubtaskMethods._();

  static Future<int> insertSubtask({
    required String id,
    required String taskId,
    required String title,
    bool isCompleted = false,
  }) async {
    final db = await DatabaseHelper.instance.database;
    return db.insert('subtasks', {
      'id': id,
      'task_id': taskId,
      'title': title,
      'is_completed': isCompleted ? 1 : 0,
    });
  }

  static Future<List<Map<String, Object?>>> getSubtasksForTask(
    String taskId,
  ) async {
    final db = await DatabaseHelper.instance.database;
    return db.query(
      'subtasks',
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'rowid ASC',
    );
  }

  static Future<int> updateSubtask({
    required String id,
    required String title,
    required bool isCompleted,
  }) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'subtasks',
      {
        'title': title,
        'is_completed': isCompleted ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> setSubtaskCompleted({
    required String id,
    required bool isCompleted,
  }) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'subtasks',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deleteSubtask(String id) async {
    final db = await DatabaseHelper.instance.database;
    return db.delete('subtasks', where: 'id = ?', whereArgs: [id]);
  }
}