
import 'package:flutter/foundation.dart';

import 'clerk_bridge.dart';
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

  // Save the authenticated Clerk user in SQLite.
  Future<void> syncLocalUser({String? userId}) async {
    final id = userId ?? await ClerkBridge.currentUserId();

    if (id == null || id.isEmpty) {
      throw Exception('No authenticated user.');
    }

    final email = await ClerkBridge.currentEmail();
    final name = await ClerkBridge.currentName();

    debugPrint('Syncing Clerk user with SQLite: $id');

    await UserMethods.insertUser(
      id: id,
      name: name,
      email: email,
    );

    UserSession.currentUserId = id;

    debugPrint('SQLite user synchronized successfully');
  }

  // Log in using Clerk.
  @override
  Future<String> login(
    String email,
    String password,
    bool remember,
  ) async {
    debugPrint('Step 1: Starting Clerk login');

    final id = await ClerkBridge.login(
      email,
      password,
    );

    debugPrint('Step 2: Clerk login succeeded: $id');

    await syncLocalUser(userId: id);

    debugPrint('Step 3: SQLite user synchronized');
    debugPrint('Step 4: Returning user ID to login screen');

    return id;
  }

  // Register a new account using Clerk.
  @override
  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    debugPrint('Starting Clerk registration');

    await ClerkBridge.register(
      name,
      email,
      password,
    );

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
    await ClerkBridge.logout();

    UserSession.currentUserId = null;

    debugPrint('User logged out');
  }

  // Not yet implemented.
  @override
  Future<void> resetPassword(String email) async {
    throw UnimplementedError(
      'Password reset has not been integrated yet.',
    );
  }

  // Not yet implemented.
  @override
  Future<void> googleSignIn() async {
    throw UnimplementedError(
      'Google sign-in has not been integrated yet.',
    );
  }
}
