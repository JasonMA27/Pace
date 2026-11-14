
import '../backend/powersync_database.dart';

class TaskMethods {
  TaskMethods._();

  // Add a new task
  static Future<int> insertTask({
    required String id,
    required String userId,
    required String title,
    required DateTime taskDateTime,
    String taskType = 'assignment',
    bool isCompleted = false,
    String syncStatus = 'pending',
  }) async {
    final db = await PacePowerSyncDatabase.initialize();

    await db.execute(
      '''
      INSERT INTO tasks (
        id,
        user_id,
        title,
        task_datetime,
        task_type,
        is_completed
      )
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      [
        id,
        userId,
        title,
        taskDateTime.toIso8601String(),
        taskType,
        isCompleted ? 1 : 0,
      ],
    );

    return 1;
  }

  // Get all tasks belonging to a user
  static Future<List<Map<String, Object?>>> getTasksForUser(
    String userId, {
    bool? isCompleted,
  }) async {
    final db = await PacePowerSyncDatabase.initialize();

    String sql = '''
      SELECT *
      FROM tasks
      WHERE user_id = ?
    ''';

    final parameters = <Object?>[userId];

    if (isCompleted != null) {
      sql += ' AND is_completed = ?';
      parameters.add(isCompleted ? 1 : 0);
    }

    sql += ' ORDER BY task_datetime ASC';

    final rows = await db.getAll(sql, parameters);

    return rows
        .map((row) => Map<String, Object?>.from(row))
        .toList();
  }

  // Get a single task
  static Future<Map<String, Object?>?> getTaskById(
    String id,
  ) async {
    final db = await PacePowerSyncDatabase.initialize();

    final rows = await db.getAll(
      '''
      SELECT *
      FROM tasks
      WHERE id = ?
      LIMIT 1
      ''',
      [id],
    );

    if (rows.isEmpty) {
      return null;
    }

    return Map<String, Object?>.from(rows.first);
  }

  // Update an existing task
  static Future<int> updateTask({
    required String id,
    required String title,
    required DateTime taskDateTime,
    required String taskType,
    required bool isCompleted,
    required String syncStatus,
  }) async {
    final db = await PacePowerSyncDatabase.initialize();

    await db.execute(
      '''
      UPDATE tasks
      SET title = ?,
          task_datetime = ?,
          task_type = ?,
          is_completed = ?
      WHERE id = ?
      ''',
      [
        title,
        taskDateTime.toIso8601String(),
        taskType,
        isCompleted ? 1 : 0,
        id,
      ],
    );

    return 1;
  }

  // Mark a task as completed or incomplete
  static Future<int> setTaskCompleted({
    required String id,
    required bool isCompleted,
  }) async {
    final db = await PacePowerSyncDatabase.initialize();

    await db.execute(
      '''
      UPDATE tasks
      SET is_completed = ?
      WHERE id = ?
      ''',
      [
        isCompleted ? 1 : 0,
        id,
      ],
    );

    return 1;
  }

  // Delete a task
  static Future<int> deleteTask(String id) async {
    final db = await PacePowerSyncDatabase.initialize();

    await db.execute(
      '''
      DELETE FROM tasks
      WHERE id = ?
      ''',
      [id],
    );

    return 1;
  }
}
