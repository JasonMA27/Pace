import 'database/user_methods.dart';

abstract class PaceAuth {
  Future<void> login(String email, String password, bool remember);

  Future<void> register(String name, String email, String password);

  Future<void> resetPassword(String email);

  Future<void> googleSignIn();
}

class SqlitePaceAuth implements PaceAuth {
  @override
  Future<void> register(String name, String email, String password) async {
    await UserMethods.register(
      name: name,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> login(String email, String password, bool remember) async {
    final user = await UserMethods.login(
      email: email,
      password: password,
    );

    if (user == null) {
      throw Exception('Email or password is incorrect.');
    }

    // The remember option doesn't save a session yet.
  }

  @override
  Future<void> resetPassword(String email) async {
    throw Exception('Password reset is not available for local accounts yet.');
  }

  @override
  Future<void> googleSignIn() async {
    throw Exception('Google sign-in is not available in local mode yet.');
  }
}