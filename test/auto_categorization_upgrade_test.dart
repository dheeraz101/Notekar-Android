import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/services/auto_categorization_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

Moment _makeMoment({
  required int id,
  required String note,
  required String category,
  required DateTime time,
}) {
  return Moment(
    id: id,
    timestamp: time.millisecondsSinceEpoch,
    type: 'moment',
    date:
        '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}',
    note: note,
    category: category,
  );
}

void main() {
  late AutoCategorizationEngine engine;

  setUp(() {
    engine = AutoCategorizationEngine.instance;
    engine.clear();
  });

  group('AutoCategorizationEngine Upgrade Tests', () {
    test('sessionTime time-of-day prior weights ambiguous notes', () {
      final morning = DateTime(2026, 12, 1, 8, 30);
      final evening = DateTime(2026, 12, 1, 20, 30);

      engine.train([
        _makeMoment(
          id: 1,
          note: 'daily planning session',
          category: 'Work',
          time: morning,
        ),
        _makeMoment(
          id: 2,
          note: 'daily planning session',
          category: 'Work',
          time: morning,
        ),
        _makeMoment(
          id: 3,
          note: 'daily planning session',
          category: 'Personal',
          time: evening,
        ),
        _makeMoment(
          id: 4,
          note: 'daily planning session',
          category: 'Personal',
          time: evening,
        ),
      ]);

      final morningPred = engine.predict(
        'daily planning session',
        sessionTime: DateTime(2026, 12, 2, 9, 0),
      );
      expect(morningPred.category, equals('Work'));

      final eveningPred = engine.predict(
        'daily planning session',
        sessionTime: DateTime(2026, 12, 2, 21, 0),
      );
      expect(eveningPred.category, equals('Personal'));
    });

    test('predict without sessionTime remains backward compatible', () {
      final morning = DateTime(2026, 12, 1, 9, 0);
      engine.train([
        _makeMoment(
          id: 1,
          note: 'quarterly roadmap review',
          category: 'Work',
          time: morning,
        ),
        _makeMoment(
          id: 2,
          note: 'grocery shopping list',
          category: 'Personal',
          time: morning,
        ),
      ]);

      final pred = engine.predict('quarterly roadmap');
      expect(pred.category, equals('Work'));
      expect(pred.confidence, greaterThan(0.5));
    });

    test('rejectPrediction reduces confidence and can flip prediction', () {
      final noon = DateTime(2026, 12, 1, 12, 0);
      engine.train([
        _makeMoment(
          id: 1,
          note: 'sprint review meeting',
          category: 'Work',
          time: noon,
        ),
        _makeMoment(
          id: 2,
          note: 'sprint review meeting',
          category: 'Work',
          time: noon,
        ),
        _makeMoment(
          id: 3,
          note: 'sprint review notes',
          category: 'Study',
          time: noon,
        ),
      ]);

      final before = engine.predict('sprint review');
      expect(before.category, equals('Work'));

      engine.rejectPrediction('Work', 'sprint review');
      engine.rejectPrediction('Work', 'sprint review');

      final after = engine.predict('sprint review');
      expect(after.category, equals('Study'));
    });

    test('rejectPrediction is a safe no-op on untrained or unknown inputs', () {
      engine.rejectPrediction('Work', 'sprint review');
      expect(engine.isTrained, isFalse);

      engine.train([
        _makeMoment(
          id: 1,
          note: 'morning run',
          category: 'Health',
          time: DateTime(2026, 12, 1, 7, 0),
        ),
      ]);

      // Unknown category and empty note should not throw
      engine.rejectPrediction('NonExistent', 'morning run');
      engine.rejectPrediction('Health', '');
      expect(engine.predict('morning run').category, equals('Health'));
    });

    test('SharedPreferences roundtrip preserves time-of-day priors', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final morning = DateTime(2026, 12, 1, 8, 0);
      final evening = DateTime(2026, 12, 1, 20, 0);

      engine.train([
        _makeMoment(id: 1, note: 'daily sync', category: 'Work', time: morning),
        _makeMoment(
          id: 2,
          note: 'daily sync',
          category: 'Personal',
          time: evening,
        ),
      ]);

      await engine.saveToPrefs(prefs: prefs);
      engine.clear();
      expect(engine.isTrained, isFalse);

      final loaded = await engine.loadFromPrefs(prefs: prefs);
      expect(loaded, isTrue);

      final morningPred = engine.predict(
        'daily sync',
        sessionTime: DateTime(2026, 12, 2, 9, 0),
      );
      expect(morningPred.category, equals('Work'));

      final eveningPred = engine.predict(
        'daily sync',
        sessionTime: DateTime(2026, 12, 2, 21, 0),
      );
      expect(eveningPred.category, equals('Personal'));
    });
  });
}
