class PowerSyncConfig {
  static const String url = String.fromEnvironment('POWERSYNC_URL');

  static void validate() {
    if (url.isEmpty) {
      throw StateError('PowerSync URL is missing.');
    }
  }
}
