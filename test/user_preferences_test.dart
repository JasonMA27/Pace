import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pace/data/app_theme.dart';
import 'package:pace/models/user_preferences.dart';

void main() {
  tearDown(AppTheme.reset);

  group('UserPreferences', () {
    test('parses a Clerk settings snapshot', () {
      final preferences = UserPreferences.fromClerkSnapshot({
        'displayName': '  Alice Pace  ',
        'email': 'alice@example.com',
        'themeKey': 'oceanBlue',
      });

      expect(preferences.displayName, 'Alice Pace');
      expect(preferences.email, 'alice@example.com');
      expect(preferences.theme, PaceThemePreference.oceanBlue);
    });

    test('uses safe defaults for missing or invalid metadata', () {
      final preferences = UserPreferences.fromClerkSnapshot({
        'displayName': '   ',
        'themeKey': 'not-a-theme',
      });

      expect(preferences.displayName, UserPreferences.fallbackDisplayName);
      expect(preferences.email, isEmpty);
      expect(preferences.theme, PaceThemePreference.sageGreen);
    });
  });

  group('AppTheme', () {
    test('applies and resets a restored preference', () {
      AppTheme.applyPreference(PaceThemePreference.rosePink);

      expect(AppTheme.selectedPreference, PaceThemePreference.rosePink);
      expect(AppTheme.selectedTheme, 'Rose Pink');
      expect(AppTheme.selectedColor.value, const Color(0xFFD77E9C));

      AppTheme.reset();

      expect(AppTheme.selectedPreference, PaceThemePreference.sageGreen);
      expect(AppTheme.selectedTheme, 'Sage Green');
      expect(AppTheme.selectedColor.value, const Color(0xFF8A9A86));
    });
  });
}
