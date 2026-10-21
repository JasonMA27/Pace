import 'package:flutter/material.dart';

/// Replace this adapter with your API or Firebase implementation.

/// The demo never claims to authenticate, send email, or create an account.

abstract class PaceAuth {

  Future<void> login(String email, String password, bool remember);

  Future<void> register(String email, String password);

  Future<void> resetPassword(String email);

  Future<void> googleSignIn();

}



class DemoAuth implements PaceAuth {

  Future<void> unavailable() async => throw Exception(

      'Connect an authentication provider to enable this action.');

  @override

  Future<void> login(String email, String password, bool remember) => unavailable();

  @override

  Future<void> register(String email, String password) => unavailable();

  @override

  Future<void> resetPassword(String email) => unavailable();

  @override

  Future<void> googleSignIn() => unavailable();

}
