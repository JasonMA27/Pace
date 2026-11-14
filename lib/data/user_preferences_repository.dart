import 'dart:convert';

import '../clerk_bridge.dart';
import '../models/user_preferences.dart';

abstract class UserPreferencesRepository {
  Future<UserPreferences> load({required String userId});

  Future<void> saveDisplayName({
    required String userId,
    required String displayName,
  });

  Future<void> saveTheme({
    required String userId,
    required PaceThemePreference theme,
  });
}

class ClerkUserPreferencesRepository implements UserPreferencesRepository {
  const ClerkUserPreferencesRepository();

  @override
  Future<UserPreferences> load({required String userId}) async {
    final snapshotJson = await ClerkBridge.currentPaceSettingsJson(userId);
    final decoded = jsonDecode(snapshotJson);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Clerk returned invalid Pace settings.');
    }

    if (decoded['userId'] != userId) {
      throw StateError('Clerk returned settings for a different user.');
    }

    return UserPreferences.fromClerkSnapshot(decoded);
  }

  @override
  Future<void> saveDisplayName({
    required String userId,
    required String displayName,
  }) async {
    final normalizedName = displayName.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Display name cannot be empty.',
      );
    }

    await ClerkBridge.updateDisplayName(userId, normalizedName);
  }

  @override
  Future<void> saveTheme({
    required String userId,
    required PaceThemePreference theme,
  }) async {
    await ClerkBridge.updateThemeKey(userId, theme.storageKey);
  }
}
