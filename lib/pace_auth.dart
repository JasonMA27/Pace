import 'package:flutter/foundation.dart';

import 'clerk_bridge.dart';
import 'data/app_theme.dart';
import 'data/user_preferences_repository.dart';
import 'database/user_methods.dart';

abstract class PaceAuth {
  Future<String> login(String email, String password, bool remember);

  Future<void> register(String name, String email, String password);

  Future<void> resetPassword(String email);

  Future<void> googleSignIn();
}

class UserSession {
  static String? currentUserId;
}

class ClerkPaceAuth implements PaceAuth {
  ClerkPaceAuth({UserPreferencesRepository? preferencesRepository})
    : _preferencesRepository =
          preferencesRepository ?? const ClerkUserPreferencesRepository();

  final UserPreferencesRepository _preferencesRepository;

  // Save the authenticated Clerk user in SQLite.
  Future<void> syncLocalUser({String? userId}) async {
    final id = userId ?? await ClerkBridge.currentUserId();

    if (id == null || id.isEmpty) {
      throw Exception('No authenticated user.');
    }

    late String email;
    late String name;

    try {
      final preferences = await _preferencesRepository.load(userId: id);
      email = preferences.email;
      name = preferences.displayName;
      AppTheme.applyPreference(preferences.theme);
    } catch (error) {
      // Keep authentication usable if optional preference hydration fails.
      // Reset first so a previous user's theme can never leak into this session.
      debugPrint('Could not restore Clerk preferences: $error');
      AppTheme.reset();
      email = await ClerkBridge.currentEmail();
      name = await ClerkBridge.currentName();
    }

    debugPrint('Syncing Clerk user with SQLite: $id');

    await UserMethods.insertUser(id: id, name: name, email: email);

    UserSession.currentUserId = id;

    debugPrint('SQLite user synchronized successfully');
  }

  // Log in using Clerk.
  @override
  Future<String> login(String email, String password, bool remember) async {
    debugPrint('Step 1: Starting Clerk login');

    final id = await ClerkBridge.login(email, password);

    debugPrint('Step 2: Clerk login succeeded: $id');

    await syncLocalUser(userId: id);

    debugPrint('Step 3: SQLite user synchronized');
    debugPrint('Step 4: Returning user ID to login screen');

    return id;
  }

  // Register a new account using Clerk.
  @override
  Future<void> register(String name, String email, String password) async {
    debugPrint('Starting Clerk registration');

    await ClerkBridge.register(name, email, password);

    debugPrint('Registration started; email verification required');
  }

  // Verify the email and complete registration.
  Future<String> verifyEmail(String code) async {
    debugPrint('Starting email verification');

    final id = await ClerkBridge.verifyEmail(code);

    debugPrint('Email verified successfully');

    await syncLocalUser(userId: id);

    return id;
  }

  // Restore the Clerk session when Pace starts.
  Future<String?> restoreSession() async {
    debugPrint('Checking for an existing Clerk session');

    final id = await ClerkBridge.currentUserId();

    if (id == null || id.isEmpty) {
      UserSession.currentUserId = null;
      AppTheme.reset();

      debugPrint('No existing Clerk session found');

      return null;
    }

    debugPrint('Existing Clerk session found');

    await syncLocalUser(userId: id);

    debugPrint('Session restored successfully');

    return id;
  }

  // Sign out of Clerk.
  Future<void> logout() async {
    try {
      await ClerkBridge.logout();
    } finally {
      UserSession.currentUserId = null;
      AppTheme.reset();
    }

    debugPrint('User logged out');
  }

  // Not yet implemented.
  @override
  Future<void> resetPassword(String email) async {
    throw UnimplementedError('Password reset has not been integrated yet.');
  }

  // Not yet implemented.
  @override
  Future<void> googleSignIn() async {
    throw UnimplementedError('Google sign-in has not been integrated yet.');
  }
}
