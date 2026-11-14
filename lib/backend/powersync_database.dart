
import 'package:powersync/powersync.dart';
import 'package:flutter/foundation.dart';

import 'powersync_schema.dart';
import 'powersync_connector.dart';

class PacePowerSyncDatabase {
  static PowerSyncDatabase? _database;
  static bool _monitoring = false;

  // Initialize PowerSync local SQLite database
  static Future<PowerSyncDatabase> initialize() async {
    if (_database != null) {
      return _database!;
    }

    final database = PowerSyncDatabase(
      schema: schema,
      path: 'pace_powersync.db',
    );

    await database.initialize();

    _database = database;

    return database;
  }

  // Check PowerSync synchronization status
  static Future<void> checkSyncStatus() async {
    final db = await initialize();

    final status = db.currentStatus;

    debugPrint('PowerSync connected: ${status.connected}');
    debugPrint('PowerSync downloading: ${status.downloading}');
    debugPrint('PowerSync uploading: ${status.uploading}');
    debugPrint('PowerSync last synced: ${status.lastSyncedAt}');

    final pending = await db.getAll(
      'SELECT COUNT(*) AS count FROM ps_crud',
    );

    debugPrint(
      'Pending upload operations: ${pending.first['count']}',
    );
  }

  // Monitor PowerSync connection status
  static void monitorConnection() {
    // Prevent duplicate listeners
    if (_monitoring) {
      return;
    }

    final database = _database;

    if (database == null) {
      debugPrint('PowerSync database is not initialized');
      return;
    }

    _monitoring = true;

    database.statusStream.listen((status) {
      debugPrint('-----------------------------');
      debugPrint('PowerSync connected: ${status.connected}');
      debugPrint('PowerSync downloading: ${status.downloading}');
      debugPrint('PowerSync uploading: ${status.uploading}');
      debugPrint('PowerSync last synced: ${status.lastSyncedAt}');
      debugPrint('PowerSync connecting: ${status.connecting}');
      debugPrint('PowerSync download error: ${status.downloadError}');
      debugPrint('PowerSync upload error: ${status.uploadError}');
      debugPrint('-----------------------------');
    });
  }

  // Connect PowerSync to the cloud
  static Future<void> connect() async {
    debugPrint('PowerSync: Attempting connection...');

    try {
      final database = await initialize();
      final connector = PacePowerSyncConnector();

      final credentials = await connector.fetchCredentials();

      if (credentials == null) {
        debugPrint('PowerSync: No Clerk token available');
        return;
      }

      debugPrint('PowerSync: Clerk token available');

      await database.connect(
        connector: connector,
      );

      monitorConnection();

      debugPrint('PowerSync: Connection request completed');
      debugPrint(
        'PowerSync connected: ${database.currentStatus.connected}',
      );
    } catch (error, stackTrace) {
      debugPrint('PowerSync connection error: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // Disconnect PowerSync when logging out
  static Future<void> disconnect() async {
    final database = _database;

    if (database == null) {
      return;
    }

    await database.disconnect();

    debugPrint('PowerSync disconnected successfully');
  }
}
