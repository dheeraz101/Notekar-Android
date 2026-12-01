import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/utils/nk_icons.dart';
import 'package:notekar/widgets/nk_anchored_context_menu.dart';

void main() {
  group('NkAnchoredContextMenu', () {
    testWidgets('renders all menu items with labels and icons', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: NkAnchoredContextMenu(
                items: [
                  NkMenuItem(label: 'Edit', icon: NkIcons.edit, onTap: () {}),
                  NkMenuItem(
                    label: 'Delete',
                    icon: NkIcons.delete,
                    onTap: () {},
                    isDestructive: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.byIcon(NkIcons.edit), findsOneWidget);
      expect(find.byIcon(NkIcons.delete), findsOneWidget);
    });

    testWidgets('invokes onTap callback when enabled item is tapped', (
      tester,
    ) async {
      var editTapped = 0;
      var disabledTapped = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: NkAnchoredContextMenu(
                items: [
                  NkMenuItem(
                    label: 'Edit',
                    icon: NkIcons.edit,
                    onTap: () => editTapped++,
                  ),
                  NkMenuItem(
                    label: 'Locked',
                    icon: NkIcons.lock,
                    onTap: () => disabledTapped++,
                    isEnabled: false,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit'));
      await tester.pump();
      expect(editTapped, 1);

      await tester.tap(find.text('Locked'));
      await tester.pump();
      expect(disabledTapped, 0);
    });

    testWidgets('applies destructive red styling to destructive items', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(
            body: Center(
              child: NkAnchoredContextMenu(
                items: [
                  NkMenuItem(label: 'Edit', icon: NkIcons.edit, onTap: () {}),
                  NkMenuItem(
                    label: 'Delete',
                    icon: NkIcons.delete,
                    onTap: () {},
                    isDestructive: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final deleteText = tester.widget<Text>(find.text('Delete'));
      final deleteIcon = tester.widget<Icon>(find.byIcon(NkIcons.delete));
      expect(deleteText.style?.color, const Color(0xFFFF3B30));
      expect(deleteIcon.color, const Color(0xFFFF3B30));
    });
  });
}
