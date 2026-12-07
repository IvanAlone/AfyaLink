// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:afyalink_frontend/main.dart';

void main() {
  testWidgets('AfyaLink opens on the consumer map', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AfyaLinkApp());

    expect(find.text('Consumer App'), findsOneWidget);
    expect(find.text('Clinician / Student'), findsOneWidget);
    expect(find.text('REQUEST EMERGENCY HELP'), findsOneWidget);
  });
}
