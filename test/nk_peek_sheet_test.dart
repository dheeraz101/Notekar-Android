import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/widgets/nk_peek_sheet.dart';

void main() {
  group('NkPeekSheet', () {
    testWidgets('showNkPeekSheet opens sheet and renders content', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showNkPeekSheet<void>(
                    context: context,
                    builder: (context, scrollController) => ListView(
                      controller: scrollController,
                      children: const [
                        ListTile(title: Text('Peek Item 1')),
                        ListTile(title: Text('Peek Item 2')),
                      ],
                    ),
                  );
                },
                child: const Text('Open Peek'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Peek'));
      await tester.pumpAndSettle();

      expect(find.byType(NkPeekSheet), findsOneWidget);
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('Peek Item 1'), findsOneWidget);
      expect(find.text('Peek Item 2'), findsOneWidget);
    });

    testWidgets('renders drag handle and squircleSheetBorder shape', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NkPeekSheet(
              builder: (context, scrollController) =>
                  const Center(child: Text('Peek Content')),
            ),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey('nk_peek_sheet_drag_handle')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Drag handle'), findsOneWidget);

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(NkPeekSheet),
          matching: find.byType(Material),
        ),
      );
      expect(material.shape, NkTokens.radii.squircleSheetBorder());

      final sheet = tester.widget<DraggableScrollableSheet>(
        find.byType(DraggableScrollableSheet),
      );
      expect(sheet.initialChildSize, 0.4);
      expect(sheet.minChildSize, 0.15);
      expect(sheet.maxChildSize, 0.95);
      expect(sheet.snap, isTrue);
    });
  });
}
