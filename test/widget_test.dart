import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pillcheck/app.dart';

void main() {
  testWidgets('app loads capture tab', (WidgetTester tester) async {
    await tester.pumpWidget(const PillCheckApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
  });
}
