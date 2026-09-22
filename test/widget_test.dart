import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pillcheck/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app loads capture tab after onboarding', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed_v1': true});

    await tester.pumpWidget(const PillCheckApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.photo_camera_outlined), findsWidgets);
  });
}
