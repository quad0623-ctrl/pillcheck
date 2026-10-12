import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pillcheck/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app opens the /ui start page after onboarding', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed_v1': true});

    await tester.pumpWidget(const PillCheckRoot());
    await tester.pumpAndSettle();

    expect(find.text('PillCheck'), findsOneWidget);
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(find.byIcon(Icons.history), findsOneWidget);
  });
}
