import 'package:flutter/material.dart';

import '../models/user_preferences.dart';

// shared app theme class that changes the apps primary color across all screens
class AppTheme {
  static const Map<PaceThemePreference, String> _themeNames = {
    PaceThemePreference.sageGreen: 'Sage Green',
    PaceThemePreference.oceanBlue: 'Ocean Blue',
    PaceThemePreference.lavender: 'Lavender',
    PaceThemePreference.rosePink: 'Rose Pink',
    PaceThemePreference.sunsetOrange: 'Sunset Orange',
  };

  static const Map<PaceThemePreference, Color> _themeColors = {
    PaceThemePreference.sageGreen: Color(0xFF8A9A86),
    PaceThemePreference.oceanBlue: Color(0xFF397FC2),
    PaceThemePreference.lavender: Color(0xFF9775C8),
    PaceThemePreference.rosePink: Color(0xFFD77E9C),
    PaceThemePreference.sunsetOrange: Color(0xFFDF8A45),
  };

  static PaceThemePreference _selectedPreference =
      PaceThemePreference.sageGreen;

  static final ValueNotifier<Color> selectedColor = ValueNotifier<Color>(
    const Color(0xFF8A9A86),
  );

  static PaceThemePreference get selectedPreference => _selectedPreference;

  static String get selectedTheme => _themeNames[_selectedPreference]!;

  static PaceThemePreference preferenceForName(String name) {
    for (final entry in _themeNames.entries) {
      if (entry.value == name) {
        return entry.key;
      }
    }

    return PaceThemePreference.sageGreen;
  }

  static void applyPreference(PaceThemePreference preference) {
    _selectedPreference = preference;
    selectedColor.value = _themeColors[preference]!;
  }

  static void reset() {
    applyPreference(PaceThemePreference.sageGreen);
  }
}
