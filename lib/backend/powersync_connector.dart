import 'package:powersync/powersync.dart';

import '../clerk_bridge.dart';
import 'powersync_config.dart';
import 'supabase_config.dart';

class PacePowerSyncConnector extends PowerSyncBackendConnector {
  @override
  Future<PowerSyncCredentials?> fetchCredentials() async {
    PowerSyncConfig.validate();

    final token = await ClerkBridge.getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    return PowerSyncCredentials(endpoint: PowerSyncConfig.url, token: token);
  }

  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    final transaction = await database.getNextCrudTransaction();

    if (transaction == null) {
      return;
    }

    final rest = SupabaseConfig.client.rest;

    for (final operation in transaction.crud) {
      // Restrict uploads to Pace's synchronized tables.
      if (!{'profiles', 'tasks', 'subtasks'}.contains(operation.table)) {
        throw StateError('Unexpected PowerSync table.');
      }

      final table = rest.from(operation.table);

      switch (operation.op) {
        case UpdateType.put:
          await table.upsert({...operation.opData!, 'id': operation.id});
        case UpdateType.patch:
          await table.update(operation.opData!).eq('id', operation.id);
        case UpdateType.delete:
          await table.delete().eq('id', operation.id);
      }
    }

    // Only clear the upload queue after all writes succeed.
    await transaction.complete();
  }
}
