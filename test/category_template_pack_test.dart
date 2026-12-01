import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/category_template_pack.dart';

void main() {
  group('CategoryTemplatePacks', () {
    test('contains all 5 community-shaped packs in expected order', () {
      expect(CategoryTemplatePacks.all, hasLength(5));
      expect(
        CategoryTemplatePacks.all.map((p) => p.name).toList(),
        equals([
          'Student Pack',
          'Remote Worker',
          'Creator Pack',
          'Health Journey',
          'Minimalist',
        ]),
      );
    });

    test('every pack has unique id, non-empty metadata, and categories', () {
      final ids = <String>{};
      for (final pack in CategoryTemplatePacks.all) {
        expect(ids.add(pack.id), isTrue, reason: 'Duplicate id: ${pack.id}');
        expect(pack.name.trim(), isNotEmpty);
        expect(pack.description.trim(), isNotEmpty);
        expect(pack.categories, isNotEmpty);
        expect(pack.icon.codePoint, isNonZero);

        final labels = <String>{};
        for (final item in pack.categories) {
          expect(
            labels.add(item.label),
            isTrue,
            reason: 'Duplicate category "${item.label}" in ${pack.name}',
          );
          expect(item.label.trim(), isNotEmpty);
          expect(item.icon.codePoint, isNonZero);
          expect(item.colorValue, isNonZero);
        }
      }
    });

    test('findById returns matching pack or null', () {
      expect(
        CategoryTemplatePacks.findById('student_pack')?.name,
        equals('Student Pack'),
      );
      expect(
        CategoryTemplatePacks.findById('minimalist')?.categories.length,
        equals(3),
      );
      expect(CategoryTemplatePacks.findById('non_existent'), isNull);
    });
  });
}
