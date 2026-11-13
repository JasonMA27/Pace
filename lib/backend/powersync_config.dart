class PowerSyncConfig {
  static const String url = "https://6af4abbbb0047aeb6dfb94fd.powersync.journeyapps.com/";

  static void validate() {
    if (url.isEmpty) {
      throw StateError('PowerSync URL is missing.');
    }
  }
}
