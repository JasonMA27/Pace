import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

class SupabaseTaskService {
  SupabaseTaskService._();

  static SupabaseClient get _client => SupabaseConfig.client;

  // Create a task.
  static Future<void> insertTask({
    required String id,
    required String userId,
    required String title,
    required DateTime taskDateTime,
    String taskType = 'assignment',
    bool isCompleted = false,
  }) async {
    await _client.from('tasks').insert({
      'id': id,
      'user_id': userId,
      'title': title,
      'task_datetime': taskDateTime.toIso8601String(),
      'task_type': taskType,
      'is_completed': isCompleted,
    });
  }

  // Retrieve a user's tasks.
  static Future<List<Map<String, dynamic>>> getTasksForUser(
    String userId, {
    bool? isCompleted,
  }) async {
    var query = _client.from('tasks').select().eq('user_id', userId);

    if (isCompleted != null) {
      query = query.eq('is_completed', isCompleted);
    }

    return await query.order('task_datetime', ascending: true);
  }

  // Retrieve a single task.
  static Future<Map<String, dynamic>?> getTaskById(String id) async {
    return await _client.from('tasks').select().eq('id', id).maybeSingle();
  }

  // Update a task.
  static Future<void> updateTask({
    required String id,
    required String userId,
    required String title,
    required DateTime taskDateTime,
    required String taskType,
    required bool isCompleted,
  }) async {
    await _client
        .from('tasks')
        .update({
          'title': title,
          'task_datetime': taskDateTime.toIso8601String(),
          'task_type': taskType,
          'is_completed': isCompleted,
        })
        .eq('id', id)
        .eq('user_id', userId);
  }

  // Mark a task complete or incomplete.
  static Future<void> setTaskCompleted({
    required String id,
    required String userId,
    required bool isCompleted,
  }) async {
    await _client
        .from('tasks')
        .update({'is_completed': isCompleted})
        .eq('id', id)
        .eq('user_id', userId);
  }

  // Delete a task and its subtasks.
  static Future<void> deleteTask({
    required String id,
    required String userId,
  }) async {
    await _client.from('tasks').delete().eq('id', id).eq('user_id', userId);
  }
}
