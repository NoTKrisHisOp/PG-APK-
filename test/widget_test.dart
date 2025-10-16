import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_accommodation_manager/main.dart';

void main() {
  testWidgets('App starts and shows home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SharedAccommodationApp());

    // Verify that the app title is displayed
    expect(find.text('Shared Accommodation Manager'), findsOneWidget);
    
    // Verify that the dashboard is displayed
    expect(find.text('Dashboard'), findsOneWidget);
  });
}

