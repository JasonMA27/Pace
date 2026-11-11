import 'package:powersync/powersync.dart';

import 'powersync_schema.dart';
import 'powersync_connector.dart';

class PacePowerSyncDatabase {
  static PowerSyncDatabase? _database;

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

  static Future<void> connect() async {
    final database = await initialize();
    await database.connect(connector: PacePowerSyncConnector());
  }
}

