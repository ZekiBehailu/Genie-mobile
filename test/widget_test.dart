// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/main.dart';

void main() {
  testWidgets('Genie App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: GenieApp()));

    // Verify that the welcome message is displayed
    expect(find.text('Welcome to Genie!'), findsOneWidget);

    // Verify that the sign up button is displayed
    expect(find.text('Sign up'), findsOneWidget);

    // Verify that the log in button is displayed
    expect(find.text('Log in'), findsOneWidget);
  });
}
