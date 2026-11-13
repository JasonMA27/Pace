import 'dart:js_interop';

@JS('paceClerk.currentUserId')
external JSPromise<JSString?> _currentUserId();

@JS('paceClerk.currentEmail')
external JSPromise<JSString> _currentEmail();

@JS('paceClerk.currentName')
external JSPromise<JSString> _currentName();

@JS('paceClerk.getToken')
external JSPromise<JSString?> _getToken();

@JS('paceClerk.login')
external JSPromise<JSString> _login(JSString email, JSString password);

@JS('paceClerk.register')
external JSPromise<JSString> _register(
  JSString name,
  JSString email,
  JSString password,
);

@JS('paceClerk.verifyEmail')
external JSPromise<JSString> _verifyEmail(JSString code);

@JS('paceClerk.logout')
external JSPromise<JSAny?> _logout();

class ClerkBridge {
  static Future<String?> currentUserId() async {
    final value = await _currentUserId().toDart;
    return value?.toDart;
  }

  static Future<String> currentEmail() async {
    return (await _currentEmail().toDart).toDart;
  }

  static Future<String> currentName() async {
    return (await _currentName().toDart).toDart;
  }

  static Future<String?> getToken() async {
    final value = await _getToken().toDart;
    return value?.toDart;
  }

  static Future<String> login(String email, String password) async {
    return (await _login(email.toJS, password.toJS).toDart).toDart;
  }

  static Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    await _register(name.toJS, email.toJS, password.toJS).toDart;
  }

  static Future<String> verifyEmail(String code) async {
    return (await _verifyEmail(code.toJS).toDart).toDart;
  }

  static Future<void> logout() async {
    await _logout().toDart;
  }
}
