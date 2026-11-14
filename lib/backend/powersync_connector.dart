import 'package:powersync/powersync.dart';

import '../clerk_bridge.dart';
import 'powersync_config.dart';
import 'supabase_config.dart';
import 'package:flutter/foundation.dart';

class PacePowerSyncConnector extends PowerSyncBackendConnector {
  @override
Future<PowerSyncCredentials?> fetchCredentials() async {
  PowerSyncConfig.validate();

  final token = await ClerkBridge.getPowerSyncToken();

  if (token == null || token.isEmpty) {
    debugPrint('PowerSync: No authentication token available');
    return null;
  }

  debugPrint('PowerSync: Clerk JWT retrieved successfully');

  return PowerSyncCredentials(
    endpoint: PowerSyncConfig.url,
    token: token,
  );
}

  Map<String, dynamic> prepareData(
  String table,
  Map<String, dynamic> data,
) {
  final result = Map<String, dynamic>.from(data);

  if ((table == 'tasks' || table == 'subtasks') &&
      result.containsKey('is_completed')) {
    final value = result['is_completed'];

    if (value is int) {
      result['is_completed'] = value != 0;
    }
  }

  return result;
}

@override
Future<void> uploadData(PowerSyncDatabase database) async {
  final transaction = await database.getNextCrudTransaction();

  if (transaction == null) {
    debugPrint('PowerSync: No pending uploads');
    return;
  }

  final rest = SupabaseConfig.client.rest;

  try {
    for (final operation in transaction.crud) {
      if (!{'profiles', 'tasks', 'subtasks'}.contains(operation.table)) {
        throw StateError('Unexpected PowerSync table: ${operation.table}');
      }

      debugPrint(
        'PowerSync uploading: ${operation.op} '
        '${operation.table} ID: ${operation.id}',
      );

      final table = rest.from(operation.table);

      switch (operation.op) {
        case UpdateType.put:
          final data = prepareData(
            operation.table,
            operation.opData!,
          );

          await table.upsert({
            ...data,
            'id': operation.id,
          });

          break;

        case UpdateType.patch:
          final data = prepareData(
            operation.table,
            operation.opData!,
          );

          await table.update(data).eq('id', operation.id);

          break;

        case UpdateType.delete:
          await table.delete().eq('id', operation.id);

          break;
      }
    }

    await transaction.complete();

    debugPrint('PowerSync: Upload transaction completed');
  } catch (error, stackTrace) {
    debugPrint('PowerSync upload failed: $error');
    debugPrintStack(stackTrace: stackTrace);

    rethrow;
  }
}
}
