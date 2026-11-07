import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

class SupabaseSubtaskService {
  SupabaseSubtaskService._();

  static SupabaseClient get _client => SupabaseConfig.client;

  // Create a subtask.
  static Future<void> insertSubtask({
    required String id,
    required String taskId,
    required String title,
    bool isCompleted = false,
  }) async {
    await _client.from('subtasks').insert({
      'id': id,
      'task_id': taskId,
      'title': title,
      'is_completed': isCompleted,
    });
  }

  // Get all subtasks belonging to a task.
  static Future<List<Map<String, dynamic>>> getSubtasksForTask(
    String taskId,
  ) async {
    return await _client
        .from('subtasks')
        .select()
        .eq('task_id', taskId)
        .order('id', ascending: true);
  }

  // Update a subtask.
  static Future<void> updateSubtask({
    required String id,
    required String title,
    required bool isCompleted,
  }) async {
    await _client
        .from('subtasks')
        .update({'title': title, 'is_completed': isCompleted})
        .eq('id', id);
  }

  // Mark a subtask complete or incomplete.
  static Future<void> setSubtaskCompleted({
    required String id,
    required bool isCompleted,
  }) async {
    await _client
        .from('subtasks')
        .update({'is_completed': isCompleted})
        .eq('id', id);
  }

  // Delete a subtask.
  static Future<void> deleteSubtask(String id) async {
    await _client.from('subtasks').delete().eq('id', id);
  }
}
