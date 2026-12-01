import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/dialogs/settings/settings_ia_model.dart';

void main() {
  group('SettingsIA', () {
    test('defines exactly 7 top-level categories in canonical order', () {
      final categories = SettingsIA.categories;
      expect(categories, hasLength(7));
      expect(
        categories.map((c) => c.title).toList(),
        equals(<String>[
          'Appearance',
          'Sounds & Haptics',
          'Sessions & Tracking',
          'Notifications',
          'Data & Privacy',
          'Language & Region',
          'About NoteKar',
        ]),
      );
    });

    test('every category has a unique non-empty id and at least one item', () {
      final categories = SettingsIA.categories;
      final ids = categories.map((c) => c.id).toSet();
      expect(ids, hasLength(categories.length));

      for (final category in categories) {
        expect(category.id.trim(), isNotEmpty);
        expect(category.title.trim(), isNotEmpty);
        expect(category.items, isNotEmpty);
      }
    });

    test('every item has a unique non-empty id and human-voiced label', () {
      final allItems = SettingsIA.categories.expand((c) => c.items).toList();
      final itemIds = allItems.map((i) => i.id).toSet();
      expect(itemIds, hasLength(allItems.length));

      for (final item in allItems) {
        expect(item.id.trim(), isNotEmpty);
        expect(item.label.trim(), isNotEmpty);
      }
    });
  });
}
