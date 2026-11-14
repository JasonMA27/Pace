import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:pace/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Pace app loads successfully', (WidgetTester tester) async {
    // Build the main Pace application with a test user ID.
    await tester.pumpWidget(
      const MaterialApp(home: MainApp(userId: 'test_user_123')),
    );

    // Verify that the main navigation bar appears.
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
