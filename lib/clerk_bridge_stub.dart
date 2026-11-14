class ClerkBridge {
  static UnsupportedError _unsupported() {
    return UnsupportedError('The Clerk bridge is only available on web.');
  }

  static Future<String?> currentUserId() async {
    throw _unsupported();
  }

  static Future<String> currentEmail() async {
    throw _unsupported();
  }

  static Future<String> currentName() async {
    throw _unsupported();
  }

  static Future<String> currentPaceSettingsJson(String userId) async {
    throw _unsupported();
  }

  static Future<void> updateDisplayName(
    String userId,
    String displayName,
  ) async {
    throw _unsupported();
  }

  static Future<void> updateThemeKey(String userId, String themeKey) async {
    throw _unsupported();
  }

  static Future<String?> getToken() async {
    throw _unsupported();
  }

  static Future<String> login(String email, String password) async {
    throw _unsupported();
  }

  static Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    throw _unsupported();
  }

  static Future<String> verifyEmail(String code) async {
    throw _unsupported();
  }

  static Future<void> logout() async {
    throw _unsupported();
  }
}
