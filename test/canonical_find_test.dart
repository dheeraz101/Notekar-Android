import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/services/search_index_service.dart';
import 'package:notekar/services/smart_search_filter.dart';

Moment _m({
  required int id,
  required String note,
  String type = 'single',
  String date = '2026-12-06',
  int? timestamp,
  List<String>? tags,
}) {
  return Moment(
    id: id,
    note: note,
    type: type,
    date: date,
    timestamp: timestamp ?? DateTime(2026, 12, 6, 10, 0).millisecondsSinceEpoch,
    tags: tags ?? const [],
  );
}

void main() {
  setUp(() {
    SearchIndexService.instance.clear();
  });

  group('CanonicalFindEngine & CanonicalFindQuery', () {
    test('combines text, typeFilter, dateKey, and tag filters', () {
      final now = DateTime(2026, 12, 6, 12, 0);
      final moments = [
        _m(
          id: 1,
          note: 'Deep work #focus',
          type: 'in',
          date: '2026-12-06',
          tags: ['focus'],
        ),
        _m(
          id: 2,
          note: 'Deep work #focus',
          type: 'single',
          date: '2026-12-06',
          tags: ['focus'],
        ),
        _m(
          id: 3,
          note: 'Deep work #focus',
          type: 'in',
          date: '2026-12-05',
          tags: ['focus'],
        ),
      ];

      SearchIndexService.instance.buildIndex(moments);

      final results = CanonicalFindEngine.execute(
        allMoments: moments,
        referenceNow: now,
        query: const CanonicalFindQuery(
          rawQuery: 'deep',
          typeFilter: 'sessions',
          dateKey: '2026-12-06',
          tag: '#focus',
        ),
      );

      expect(results.map((m) => m.id).toList(), [1]);
    });
  });

  group('FindQueryHistory (opt-in, off by default)', () {
    test('is disabled by default and ignores record() until enabled', () {
      final history = FindQueryHistory();
      expect(history.enabled, isFalse);
      history.record('secret query');
      expect(history.entries, isEmpty);

      history.setEnabled(true);
      history.record('first');
      history.record('second');
      history.record('first'); // deduplicates, moves to front
      expect(history.entries, ['first', 'second']);

      history.clear();
      expect(history.entries, isEmpty);
    });
  });

  group('Unicode & diacritics parity', () {
    test('matches accented Latin text with ASCII queries and vice versa', () {
      final moments = [
        _m(id: 1, note: 'Meeting at Café René about résumé'),
        _m(id: 2, note: 'Naïve Bayes notes 🚀 日本語'),
      ];
      SearchIndexService.instance.buildIndex(moments);

      final cafeMatches = CanonicalFindEngine.execute(
        allMoments: moments,
        query: const CanonicalFindQuery(rawQuery: 'cafe resume'),
      );
      expect(cafeMatches.map((m) => m.id).toList(), [1]);

      final naiveMatches = CanonicalFindEngine.execute(
        allMoments: moments,
        query: const CanonicalFindQuery(rawQuery: 'naive'),
      );
      expect(naiveMatches.map((m) => m.id).toList(), [2]);

      final cjkMatches = CanonicalFindEngine.execute(
        allMoments: moments,
        query: const CanonicalFindQuery(rawQuery: '日本語'),
      );
      expect(cjkMatches.map((m) => m.id).toList(), [2]);
    });
  });

  group('Trash, restore, and import parity', () {
    test(
      'unindexMoment removes trashed item, indexMoment restores it, buildIndex syncs imports',
      () {
        final m1 = _m(id: 1, note: 'Alpha project');
        final m2 = _m(id: 2, note: 'Beta project');
        var active = [m1, m2];

        SearchIndexService.instance.buildIndex(active);
        expect(
          CanonicalFindEngine.execute(
            allMoments: active,
            query: const CanonicalFindQuery(rawQuery: 'Alpha'),
          ).map((m) => m.id),
          [1],
        );

        // Trash m1
        active = [m2];
        SearchIndexService.instance.unindexMoment(1);
        expect(
          CanonicalFindEngine.execute(
            allMoments: active,
            query: const CanonicalFindQuery(rawQuery: 'Alpha'),
          ),
          isEmpty,
        );

        // Restore m1
        active = [m1, m2];
        SearchIndexService.instance.indexMoment(m1);
        expect(
          CanonicalFindEngine.execute(
            allMoments: active,
            query: const CanonicalFindQuery(rawQuery: 'Alpha'),
          ).map((m) => m.id),
          [1],
        );

        // Import m3
        final m3 = _m(id: 3, note: 'Gamma imported note');
        active = [m1, m2, m3];
        SearchIndexService.instance.buildIndex(active);
        expect(
          CanonicalFindEngine.execute(
            allMoments: active,
            query: const CanonicalFindQuery(rawQuery: 'Gamma'),
          ).map((m) => m.id),
          [3],
        );
      },
    );
  });
}
