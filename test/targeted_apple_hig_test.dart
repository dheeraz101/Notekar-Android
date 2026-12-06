import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/dialogs/changelog_dialog.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/widgets/toolbar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final p = paletteFor('dark');

  group('Toolbar Last Timestamp Tests', () {
    testWidgets('Displays lastTimestamp instead of History when provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Toolbar(
              p: p,
              mode: 'two-way',
              onMode: () {},
              onHistory: () {},
              onSettings: () {},
              showLabels: true,
              largeControls: false,
              showBackgroundPill: true,
              animateIcons: false,
              motionX: 0,
              motionY: 0,
              showHistoryText: true,
              lastTimestamp: '19:45',
            ),
          ),
        ),
      );

      expect(find.text('19:45'), findsOneWidget);
      expect(find.text('History'), findsNothing);
    });

    testWidgets('Falls back to History when lastTimestamp is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Toolbar(
              p: p,
              mode: 'two-way',
              onMode: () {},
              onHistory: () {},
              onSettings: () {},
              showLabels: true,
              largeControls: false,
              showBackgroundPill: true,
              animateIcons: false,
              motionX: 0,
              motionY: 0,
              showHistoryText: true,
              lastTimestamp: null,
            ),
          ),
        ),
      );

      expect(find.text('History'), findsOneWidget);
    });
  });

  group("What's New Separation Tests", () {
    testWidgets(
      'Omits detailed bullet changelog items when latestOnly is true',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ChangelogDialog(p: p, latestOnly: true),
              ),
            ),
          ),
        );

        // What's New title should appear
        expect(find.text("What's New"), findsOneWidget);
        // Full Release History should NOT appear when latestOnly is true
        expect(find.text('Full Release History'), findsNothing);
      },
    );

    testWidgets('Shows detailed changelog items when latestOnly is false', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ChangelogDialog(p: p, latestOnly: false),
            ),
          ),
        ),
      );

      // Changelog title and Full Release History should appear
      expect(find.text('Changelog'), findsOneWidget);
      expect(find.text('Full Release History'), findsOneWidget);
    });
  });
}
