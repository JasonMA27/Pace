
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final String path;

    if (kIsWeb) {
      path = 'pace.db';
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, 'pace.db');
    }

    return await openDatabase(
      path,
      version: 3,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: (db, version) async {
        await _createTables(db);
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Keep existing tasks if upgrading from version 1.
          // Add users and subtasks without deleting data.
          await db.execute('''
            CREATE TABLE IF NOT EXISTS users (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS subtasks (
              id TEXT PRIMARY KEY,
              task_id TEXT NOT NULL,
              title TEXT NOT NULL,
              is_completed INTEGER NOT NULL DEFAULT 0,
              FOREIGN KEY (task_id)
                REFERENCES tasks(id)
                ON DELETE CASCADE
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE users ADD COLUMN password_salt TEXT');
          await db.execute('ALTER TABLE users ADD COLUMN password_hash TEXT');
        }
      },
    );
  }

  Future<void> _createTables(Database db) async {
    // USERS TABLE
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_salt TEXT,
        password_hash TEXT
      )
    ''');

    // TASKS TABLE
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        task_datetime TEXT NOT NULL,
        task_type TEXT NOT NULL DEFAULT 'assignment',
        is_completed INTEGER NOT NULL DEFAULT 0,
        sync_status TEXT NOT NULL DEFAULT 'pending',

        FOREIGN KEY (user_id)
          REFERENCES users(id)
          ON DELETE CASCADE
      )
    ''');

    // SUBTASKS TABLE
    await db.execute('''
      CREATE TABLE subtasks (
        id TEXT PRIMARY KEY,
        task_id TEXT NOT NULL,
        title TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,

        FOREIGN KEY (task_id)
          REFERENCES tasks(id)
          ON DELETE CASCADE
      )
    ''');
  }
}
