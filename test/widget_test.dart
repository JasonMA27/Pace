import 'package:flutter_test/flutter_test.dart';

import 'package:pace/main.dart';

void main() {
  testWidgets('Pace shows the focus screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());
// Build the MainApp widget and trigger a frame.

    expect(find.text('Pace.'), findsOneWidget);
  });
} // end.