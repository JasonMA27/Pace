import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pace/data/app_theme.dart';
import 'package:pace/data/user_preferences_repository.dart';
import 'package:pace/models/user_preferences.dart';
import 'package:pace/screens/profile_page.dart';

class FakeUserPreferencesRepository implements UserPreferencesRepository {
  FakeUserPreferencesRepository(this.preferencesByUser);

  final Map<String, UserPreferences> preferencesByUser;

  @override
  Future<UserPreferences> load({required String userId}) async {
    return preferencesByUser[userId]!;
  }

  @override
  Future<void> saveDisplayName({
    required String userId,
    required String displayName,
  }) async {
    final current = preferencesByUser[userId]!;
    preferencesByUser[userId] = UserPreferences(
      displayName: displayName,
      email: current.email,
      theme: current.theme,
    );
  }

  @override
  Future<void> saveTheme({
    required String userId,
    required PaceThemePreference theme,
  }) async {
    final current = preferencesByUser[userId]!;
    preferencesByUser[userId] = UserPreferences(
      displayName: current.displayName,
      email: current.email,
      theme: theme,
    );
  }
}

void main() {
  setUp(AppTheme.reset);
  tearDown(AppTheme.reset);

  testWidgets('restores and saves profile preferences per Clerk user', (
    tester,
  ) async {
    final repository = FakeUserPreferencesRepository({
      'user_a': const UserPreferences(
        displayName: 'Alice',
        email: 'alice@example.com',
        theme: PaceThemePreference.sageGreen,
      ),
      'user_b': const UserPreferences(
        displayName: 'Bob',
        email: 'bob@example.com',
        theme: PaceThemePreference.lavender,
      ),
    });

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileSettings(
          key: const ValueKey('user_a'),
          userId: 'user_a',
          onLogout: () {},
          preferencesRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('alice@example.com'), findsOneWidget);

    await tester.tap(find.text('App Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ocean Blue'));
    await tester.pumpAndSettle();

    expect(
      repository.preferencesByUser['user_a']!.theme,
      PaceThemePreference.oceanBlue,
    );
    expect(AppTheme.selectedPreference, PaceThemePreference.oceanBlue);

    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Alice Updated');
    await tester.enterText(fields.at(1), 'ignored@example.com');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      repository.preferencesByUser['user_a']!.displayName,
      'Alice Updated',
    );
    expect(repository.preferencesByUser['user_a']!.email, 'alice@example.com');
    expect(find.text('Alice Updated'), findsOneWidget);
    expect(find.text('alice@example.com'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileSettings(
          key: const ValueKey('user_b'),
          userId: 'user_b',
          onLogout: () {},
          preferencesRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('bob@example.com'), findsOneWidget);
    expect(AppTheme.selectedPreference, PaceThemePreference.lavender);
    expect(
      repository.preferencesByUser['user_a']!.theme,
      PaceThemePreference.oceanBlue,
    );
  });
}
