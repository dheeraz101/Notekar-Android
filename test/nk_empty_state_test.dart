import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/widgets/nk_empty_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final darkPalette = paletteFor('dark');
  final lightPalette = paletteFor('light');
  final amoledPalette = paletteFor('amoled');

  Widget wrap(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  group('NkIllustratedEmptyState', () {
    testWidgets('renders timeline default copy and CustomPaint', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          NkIllustratedEmptyState(
            kind: NkEmptyStateKind.timeline,
            p: darkPalette,
          ),
        ),
      );

      expect(find.text('Your timeline is quiet'), findsOneWidget);
      expect(
        find.text('Capture a quick moment whenever something notable happens.'),
        findsOneWidget,
      );
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('renders insights default copy and CustomPaint', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          NkIllustratedEmptyState(
            kind: NkEmptyStateKind.insights,
            p: darkPalette,
          ),
        ),
      );

      expect(find.text('No patterns to surface yet'), findsOneWidget);
      expect(
        find.text(
          'Log a few days of moments and your rhythms will appear here.',
        ),
        findsOneWidget,
      );
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('renders habits default copy and CustomPaint', (tester) async {
      await tester.pumpWidget(
        wrap(
          NkIllustratedEmptyState(
            kind: NkEmptyStateKind.habits,
            p: darkPalette,
          ),
        ),
      );

      expect(find.text('No habits tracked yet'), findsOneWidget);
      expect(
        find.text(
          'Start a gentle daily checkpoint to build momentum over time.',
        ),
        findsOneWidget,
      );
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('supports custom title and subtitle overrides', (tester) async {
      await tester.pumpWidget(
        wrap(
          NkIllustratedEmptyState(
            kind: NkEmptyStateKind.timeline,
            p: darkPalette,
            title: 'Nothing logged today',
            subtitle: 'Tap below to add your first note.',
          ),
        ),
      );

      expect(find.text('Nothing logged today'), findsOneWidget);
      expect(find.text('Tap below to add your first note.'), findsOneWidget);
      expect(find.text('Your timeline is quiet'), findsNothing);
    });

    testWidgets('hides CTA button when ctaLabel or onCtaPressed is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          NkIllustratedEmptyState(
            kind: NkEmptyStateKind.habits,
            p: darkPalette,
            ctaLabel: 'Add habit',
          ),
        ),
      );

      expect(find.text('Add habit'), findsNothing);
      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets(
      'renders CTA button with >= 48dp touch target and fires callback',
      (tester) async {
        var tapped = 0;

        await tester.pumpWidget(
          wrap(
            NkIllustratedEmptyState(
              kind: NkEmptyStateKind.timeline,
              p: darkPalette,
              ctaLabel: 'Log a moment',
              onCtaPressed: () => tapped++,
            ),
          ),
        );

        final ctaFinder = find.text('Log a moment');
        expect(ctaFinder, findsOneWidget);

        final inkWellSize = tester.getSize(find.byType(InkWell));
        expect(inkWellSize.width, greaterThanOrEqualTo(48));
        expect(inkWellSize.height, greaterThanOrEqualTo(48));

        await tester.tap(ctaFinder);
        await tester.pumpAndSettle();

        expect(tapped, equals(1));
      },
    );

    testWidgets('renders cleanly across light, dark, and amoled palettes', (
      tester,
    ) async {
      for (final palette in [lightPalette, darkPalette, amoledPalette]) {
        await tester.pumpWidget(
          wrap(
            NkIllustratedEmptyState(
              kind: NkEmptyStateKind.insights,
              p: palette,
              ctaLabel: 'Explore',
              onCtaPressed: () {},
            ),
          ),
        );
        expect(find.text('No patterns to surface yet'), findsOneWidget);
        expect(find.text('Explore'), findsOneWidget);
      }
    });
  });
}
