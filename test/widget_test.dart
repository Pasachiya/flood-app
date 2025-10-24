// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitor/main.dart'; // Import your main app file

void main() {
  testWidgets('App initializes and shows loading indicator',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that loading indicator is shown.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Initializing Flood Monitor...'), findsOneWidget);
  });

  testWidgets('App shows MaterialApp with correct title',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Find the MaterialApp widget
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));

    // Verify app properties
    expect(materialApp.title, 'Flood Monitor');
    expect(materialApp.debugShowCheckedModeBanner, false);
  });

  testWidgets('AppInitializer is present in widget tree',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that AppInitializer is in the widget tree
    expect(find.byType(AppInitializer), findsOneWidget);
  });
}
