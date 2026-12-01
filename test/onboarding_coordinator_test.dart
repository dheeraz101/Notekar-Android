import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/onboarding/onboarding_coordinator.dart';

void main() {
  Widget buildSubject({required VoidCallback onComplete}) {
    return MaterialApp(home: OnboardingCoordinator(onComplete: onComplete));
  }

  testWidgets('displays 3-card flow and advances via Next to Get Started', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(buildSubject(onComplete: () => completed = true));

    // Card 1
    expect(find.text('Your time, beautifully tracked'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Advance to Card 2
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Tap once to start'), findsOneWidget);
    expect(find.text('Start Demo'), findsOneWidget);

    // Interactive demo toggle
    await tester.tap(find.text('Start Demo'));
    await tester.pump();
    expect(find.text('Stop Demo'), findsOneWidget);

    // Advance to Card 3
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Everything stays on your phone'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Complete onboarding
    await tester.tap(find.text('Get Started'));
    await tester.pump();
    expect(completed, isTrue);
  });

  testWidgets('Skip button invokes onComplete immediately', (tester) async {
    var completed = false;
    await tester.pumpWidget(buildSubject(onComplete: () => completed = true));

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(completed, isTrue);
  });
}
