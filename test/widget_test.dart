import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chromashift/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ChromaShiftApp());

    // Verify that the title text is present
    expect(find.text('ACTIVE NOW'), findsOneWidget);

    // Check if navigation bar items are present
    expect(
      find.byIcon(Icons.home),
      findsNothing,
    ); // We use LucideIcons which might not match exact Icons.home if mapped differently, looking for text instead
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
  });
}
