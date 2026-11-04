import 'package:flutter_test/flutter_test.dart';

import 'package:pace/main.dart';

void main() {
  testWidgets('Pace shows the focus screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());
// 우리 앱(MainApp)을 띄워요.
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MainApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Pace.'), findsOneWidget);
// 화면에 "Pace." 글자가 하나 있는지 확인해요.
  });
}