
import 'package:sqflite/sqflite.dart';
import 'database_tables.dart';

class UserMethods {
  // Add a Clerk user to the local SQLite database.
  static Future<void> insertUser({
    required String id,
    required String name,
    required String email,
  }) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert(
      'users',
      {
        'id': id,
        'name': name,
        'email': email,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Get a user using their Clerk user ID.
  static Future<Map<String, Object?>?> getUserById(
    String userId,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return results.first;
  }

  // Get a user using their email address.
  static Future<Map<String, Object?>?> getUserByEmail(
    String email,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return results.first;
  }

  // Update a user's name and email.
  static Future<int> updateUser({
    required String userId,
    required String name,
    required String email,
  }) async {
    final db = await DatabaseHelper.instance.database;

    return await db.update(
      'users',
      {
        'name': name,
        'email': email,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Delete a local user and their associated tasks.
  static Future<int> deleteUser(String userId) async {
    final db = await DatabaseHelper.instance.database;

    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}
