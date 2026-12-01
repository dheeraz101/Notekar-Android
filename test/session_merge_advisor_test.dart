import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/services/session_merge_advisor.dart';
import 'package:notekar/services/universal_interval_ledger.dart';

void main() {
  const advisor = SessionMergeAdvisor();

  CanonicalInterval makeInterval({
    required String id,
    required int startMin,
    required int endMin,
    String category = 'Deep Work',
    String note = '',
  }) {
    const baseMs = 1700000000000;
    return CanonicalInterval(
      id: id,
      startMs: baseMs + startMin * 60 * 1000,
      endMs: baseMs + endMin * 60 * 1000,
      dateKey: '2026-12-01',
      category: category,
      isSession: true,
      note: note,
    );
  }

  group('SessionMergeAdvisor', () {
    test('returns empty for empty or single interval', () {
      expect(advisor.findSuggestions(const []), isEmpty);
      expect(
        advisor.findSuggestions([
          makeInterval(id: '1', startMin: 0, endMin: 30),
        ]),
        isEmpty,
      );
    });

    test(
      'suggests merge for adjacent same-category with gap <= 15m and empty notes',
      () {
        final a = makeInterval(id: 'a', startMin: 0, endMin: 30);
        final b = makeInterval(id: 'b', startMin: 45, endMin: 75); // 15m gap
        final c = makeInterval(id: 'c', startMin: 75, endMin: 90); // 0m gap

        final suggestions = advisor.findSuggestions([a, b, c]);

        expect(suggestions, hasLength(2));
        expect(suggestions[0].first.id, 'a');
        expect(suggestions[0].second.id, 'b');
        expect(suggestions[0].gap, const Duration(minutes: 15));

        expect(suggestions[1].first.id, 'b');
        expect(suggestions[1].second.id, 'c');
        expect(suggestions[1].gap, Duration.zero);
      },
    );

    test('excludes pairs with gap > 15 minutes', () {
      final a = makeInterval(id: 'a', startMin: 0, endMin: 30);
      final b = makeInterval(id: 'b', startMin: 46, endMin: 75); // 16m gap

      expect(advisor.findSuggestions([a, b]), isEmpty);
    });

    test('excludes overlapping intervals', () {
      final a = makeInterval(id: 'a', startMin: 0, endMin: 30);
      final b = makeInterval(id: 'b', startMin: 25, endMin: 50);

      expect(advisor.findSuggestions([a, b]), isEmpty);
    });

    test('excludes pairs with different categories', () {
      final a = makeInterval(
        id: 'a',
        startMin: 0,
        endMin: 30,
        category: 'Work',
      );
      final b = makeInterval(
        id: 'b',
        startMin: 35,
        endMin: 60,
        category: 'Study',
      );

      expect(advisor.findSuggestions([a, b]), isEmpty);
    });

    test(
      'excludes pairs when either note is non-empty, allows whitespace-only',
      () {
        final a = makeInterval(id: 'a', startMin: 0, endMin: 30, note: '   ');
        final b = makeInterval(id: 'b', startMin: 35, endMin: 60, note: '');
        final c = makeInterval(id: 'c', startMin: 65, endMin: 90, note: 'Done');

        final suggestions = advisor.findSuggestions([a, b, c]);

        expect(suggestions, hasLength(1));
        expect(suggestions.first.first.id, 'a');
        expect(suggestions.first.second.id, 'b');
      },
    );

    test('sorts unsorted intervals before finding adjacent pairs', () {
      final b = makeInterval(id: 'b', startMin: 40, endMin: 60);
      final a = makeInterval(id: 'a', startMin: 0, endMin: 30);

      final suggestions = advisor.findSuggestions([b, a]);

      expect(suggestions, hasLength(1));
      expect(suggestions.first.first.id, 'a');
      expect(suggestions.first.second.id, 'b');
      expect(suggestions.first.gap, const Duration(minutes: 10));
    });
  });
}
