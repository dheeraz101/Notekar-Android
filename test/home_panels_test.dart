import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/screens/home/day_summary_strip.dart';
import 'package:notekar/screens/home/forgotten_timer_sheet.dart';

Widget _wrapWithTheme(Widget child, {String theme = 'dark'}) {
  final palette = paletteFor(theme);
  return MaterialApp(
    theme: ThemeData(extensions: [palette]),
    home: Scaffold(body: child),
  );
}

void main() {
  group('DaySummaryStrip', () {
    testWidgets('renders total tracked time and top categories', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          DaySummaryStrip(
            totalTracked: const Duration(hours: 3, minutes: 25),
            topCategories: const [
              DayCategorySummary(
                label: 'Deep Work',
                duration: Duration(hours: 2, minutes: 10),
                color: Colors.blue,
              ),
              DayCategorySummary(
                label: 'Reading',
                duration: Duration(minutes: 45),
                color: Colors.green,
              ),
              DayCategorySummary(
                label: 'Review',
                duration: Duration(minutes: 30),
                color: Colors.orange,
              ),
              DayCategorySummary(
                label: 'Extra',
                duration: Duration(minutes: 10),
                color: Colors.purple,
              ),
            ],
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('3h 25m'), findsOneWidget);
      expect(find.text('Deep Work'), findsOneWidget);
      expect(find.text('2h 10m'), findsOneWidget);
      expect(find.text('Reading'), findsOneWidget);
      expect(find.text('45m'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Extra'), findsNothing);

      await tester.tap(find.byType(DaySummaryStrip));
      expect(tapped, isTrue);
    });

    testWidgets('renders empty state when no categories are present', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const DaySummaryStrip(totalTracked: Duration.zero, topCategories: []),
          theme: 'light',
        ),
      );

      expect(find.text('0m'), findsOneWidget);
      expect(find.text('No tracked sessions today'), findsOneWidget);
    });
  });

  group('ForgottenTimerSheet', () {
    testWidgets('renders options and triggers End now and Keep running', (
      tester,
    ) async {
      var endedNow = false;
      var keptRunning = false;

      await tester.pumpWidget(
        _wrapWithTheme(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ForgottenTimerSheet.show(
                context,
                sessionLabel: 'Deep Work',
                startedAt: DateTime(2026, 12, 1, 8, 0),
                elapsed: const Duration(hours: 4, minutes: 32),
                onEndNow: () => endedNow = true,
                onSetCustomEndTime: (_) {},
                onKeepRunning: () => keptRunning = true,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Timer running over 4h'), findsOneWidget);
      expect(find.text('Deep Work • 4h 32m elapsed'), findsOneWidget);
      expect(find.text('End now'), findsOneWidget);
      expect(find.text('Set custom end time'), findsOneWidget);
      expect(find.text('Keep running'), findsOneWidget);

      await tester.tap(find.text('End now'));
      await tester.pumpAndSettle();
      expect(endedNow, isTrue);
      expect(find.text('Timer running over 4h'), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep running'));
      await tester.pumpAndSettle();
      expect(keptRunning, isTrue);
      expect(find.text('Timer running over 4h'), findsNothing);
    });

    testWidgets('Set custom end time opens time picker and returns DateTime', (
      tester,
    ) async {
      DateTime? pickedEnd;

      await tester.pumpWidget(
        _wrapWithTheme(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ForgottenTimerSheet.show(
                context,
                sessionLabel: 'Coding',
                startedAt: DateTime(2020, 1, 1, 0, 0),
                elapsed: const Duration(hours: 5),
                onEndNow: () {},
                onSetCustomEndTime: (dt) => pickedEnd = dt,
                onKeepRunning: () {},
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Set custom end time'));
      await tester.pumpAndSettle();

      expect(find.text('OK'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(pickedEnd, isNotNull);
    });
  });
}
