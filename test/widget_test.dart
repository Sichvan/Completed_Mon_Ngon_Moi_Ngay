import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mon_ngon_moi_ngay/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // Verify that the home page is displayed.
    expect(find.text('Meal Navigator'), findsOneWidget);

    // Tap the 'Go to Breakfast' button and trigger a frame.
    await tester.tap(find.text('Go to Breakfast'));
    await tester.pumpAndSettle();

    // Verify that the Breakfast page is displayed.
    expect(find.text('Breakfast'), findsOneWidget);
  });
}