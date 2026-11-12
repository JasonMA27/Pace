import 'package:supabase_flutter/supabase_flutter.dart';

import '../clerk_bridge.dart';

class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static Future<void> initialize() async {
    if (url.isEmpty || publishableKey.isEmpty) {
      throw StateError('Supabase configuration is missing.');
    }

    await Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
      accessToken: ClerkBridge.getToken,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
