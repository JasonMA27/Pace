
import 'package:flutter/foundation.dart';

import 'backend/powersync_database.dart';
import 'backend/supabase_config.dart';
import 'clerk_bridge.dart';
import 'data/app_theme.dart';
import 'data/user_preferences_repository.dart';
import 'database/user_methods.dart';

abstract class PaceAuth {
  Future<String> login(
    String email,
    String password,
    bool remember,
  );

  Future<void> register(
    String name,
    String email,
    String password,
  );

  Future<void> resetPassword(String email);

  Future<void> googleSignIn();
}

class UserSession {
  static String? currentUserId;
}

class ClerkPaceAuth implements PaceAuth {
  ClerkPaceAuth({
    UserPreferencesRepository? preferencesRepository,
  }) : _preferencesRepository =
           preferencesRepository ??
           const ClerkUserPreferencesRepository();

  final UserPreferencesRepository _preferencesRepository;

  // Synchronize Clerk user with local SQLite and Supabase
  Future<void> syncLocalUser({String? userId}) async {
    final id = userId ?? await ClerkBridge.currentUserId();

    if (id == null || id.isEmpty) {
      throw Exception('No authenticated user.');
    }

    late String email;
    late String name;

    try {
      final preferences = await _preferencesRepository.load(
        userId: id,
      );
      email = preferences.email;
      name = preferences.displayName;
      AppTheme.applyPreference(preferences.theme);
    } catch (error) {
      // Preference failures must not prevent authentication.
      // Reset first so another user's theme cannot leak.
      debugPrint('Could not restore Clerk preferences: $error');
      AppTheme.reset();
      email = await ClerkBridge.currentEmail();
      name = await ClerkBridge.currentName();
    }

    debugPrint('Syncing Clerk user: $id');

    // STEP 1: Save user locally
    await UserMethods.insertUser(
      id: id,
      name: name,
      email: email,
    );

    debugPrint('Local SQLite user synchronized successfully');

    // STEP 2: Create or update Supabase profile
    try {
      await SupabaseConfig.client
          .from('profiles')
          .upsert({
            'id': id,
            'display_name': name,
          }, onConflict: 'id');

      debugPrint('Supabase profile synchronized successfully');
    } catch (error) {
      debugPrint('Supabase profile synchronization failed: $error');
      rethrow;
    }

    // STEP 3: Store current user ID
    UserSession.currentUserId = id;

    debugPrint('User synchronization completed successfully');
  }

  // Login with Clerk
  @override
  Future<String> login(
    String email,
    String password,
    bool remember,
  ) async {
    debugPrint('Starting Clerk login');

    final id = await ClerkBridge.login(
      email,
      password,
      remember,
    );

    // Ensure profile exists before uploading tasks
    await syncLocalUser(userId: id);

    // Connect PowerSync
    await PacePowerSyncDatabase.connect();

    debugPrint('Clerk login successful');

    return id;
  }

  // Register with Clerk
  @override
  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    await ClerkBridge.register(
      name,
      email,
      password,
    );

    debugPrint('Registration started; verification required');
  }

  // Verify email after registration
  Future<String> verifyEmail(String code) async {
    final id = await ClerkBridge.verifyEmail(code);

    // Create user profile after verification
    await syncLocalUser(userId: id);

    // Connect PowerSync
    await PacePowerSyncDatabase.connect();

    debugPrint('Email verified successfully');

    return id;
  }

  // Restore existing Clerk session
  Future<String?> restoreSession() async {
    debugPrint('Checking for an existing Pace session');

    final id = await ClerkBridge.restoreUserId();

    if (id == null || id.isEmpty) {
      UserSession.currentUserId = null;
      AppTheme.reset();
      return null;
    }

    // Ensure Supabase profile exists
    await syncLocalUser(userId: id);

    // Reconnect PowerSync
    await PacePowerSyncDatabase.connect();

    debugPrint('Session restored successfully');

    return id;
  }

  // Logout
  Future<void> logout() async {
    try {
      await ClerkBridge.logout();
    } finally {
      UserSession.currentUserId = null;
      AppTheme.reset();
    }

    debugPrint('User logged out');
  }

  // Request password reset
  @override
  Future<void> resetPassword(String email) async {
    await ClerkBridge.requestPasswordReset(email);
  }

  // Confirm password reset
  Future<void> confirmPasswordReset(
    String code,
    String newPassword,
  ) async {
    await ClerkBridge.confirmPasswordReset(
      code,
      newPassword,
    );

    UserSession.currentUserId = null;
  }

  // Google sign-in
  @override
  Future<void> googleSignIn() async {
    throw UnimplementedError(
      'Google sign-in has not been integrated yet.',
    );
  }
}
