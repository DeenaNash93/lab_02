import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lab_02/main.dart';

void main() {
  testWidgets('Shows a spinner while posts load', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: PostListScreen()));

    expect(find.text('Post Reader'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Network is blocked in widget tests: let the 10 s timeout fire
    // so the error screen appears and no timer is left pending.
    await tester.pump(const Duration(seconds: 11));
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);
  });
}
