enum PaceThemePreference {
  sageGreen('sageGreen'),
  oceanBlue('oceanBlue'),
  lavender('lavender'),
  rosePink('rosePink'),
  sunsetOrange('sunsetOrange');

  const PaceThemePreference(this.storageKey);

  final String storageKey;

  static PaceThemePreference fromStorageKey(Object? value) {
    for (final preference in values) {
      if (preference.storageKey == value) {
        return preference;
      }
    }

    return PaceThemePreference.sageGreen;
  }
}

class UserPreferences {
  static const String fallbackDisplayName = 'Pace User';

  const UserPreferences({
    required this.displayName,
    required this.email,
    required this.theme,
  });

  final String displayName;
  final String email;
  final PaceThemePreference theme;

  factory UserPreferences.fromClerkSnapshot(Map<String, dynamic> snapshot) {
    final rawDisplayName = snapshot['displayName'];
    final displayName =
        rawDisplayName is String && rawDisplayName.trim().isNotEmpty
        ? rawDisplayName.trim()
        : fallbackDisplayName;
    final rawEmail = snapshot['email'];

    return UserPreferences(
      displayName: displayName,
      email: rawEmail is String ? rawEmail : '',
      theme: PaceThemePreference.fromStorageKey(snapshot['themeKey']),
    );
  }
}
