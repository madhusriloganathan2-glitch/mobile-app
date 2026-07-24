// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('Intro screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We mock authenticated as true and lockEnabled as false for the initial test
    await tester.pumpWidget(const MyApp(authenticated: true, lockEnabled: false));

    // Verify that the Intro Screen is shown.
    expect(find.text('SOVEREIGN'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);
  });
}
