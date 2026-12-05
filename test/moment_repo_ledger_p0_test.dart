import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/services/universal_interval_ledger.dart';
import 'package:notekar/utils/moment_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MomentRepository P0 fixes', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      MomentRepository.disableIsarForTesting = true;
    });

    test('concurrent ensureInitialized() calls complete cleanly', () async {
      final repo = MomentRepository.instance;
      final prefs = await SharedPreferences.getInstance();

      await Future.wait([
        repo.ensureInitialized(preloadedPrefs: prefs),
        repo.ensureInitialized(preloadedPrefs: prefs),
        repo.ensureInitialized(preloadedPrefs: prefs),
      ]);

      expect(repo.isInitialized, isTrue);
    });

    test('clearAll and restoreAllTrash preserve fallback caches', () async {
      final repo = MomentRepository.instance;
      final prefs = await SharedPreferences.getInstance();
      await repo.ensureInitialized(preloadedPrefs: prefs);
      await repo.clearTrash();

      final m1 = Moment(
        id: repo.getNextId(),
        timestamp: 1700000000000,
        date: '2023-11-14',
        note: 'First',
        type: 'single',
      );
      final m2 = Moment(
        id: repo.getNextId(),
        timestamp: 1700000060000,
        date: '2023-11-14',
        note: 'Second',
        type: 'single',
      );

      expect(m1.id, isNot(equals(m2.id)));

      await repo.replaceAll([m1, m2]);
      expect(repo.getAllMoments().length, 2);

      await repo.clearAll();
      expect(repo.getAllMoments(), isEmpty);
      expect(repo.getTrashMoments().length, 2);

      await repo.restoreAllTrash();
      expect(repo.getAllMoments().length, 2);
      expect(repo.getTrashMoments(), isEmpty);
    });
  });

  group('UniversalIntervalLedger P0 fixes', () {
    test(
      'reconcileOverlappingSessions preserves longer session on equal startMs',
      () {
        const start = 1700000000000;
        final longer = CanonicalInterval(
          id: 'longer',
          startMs: start,
          endMs: start + 60 * 60 * 1000,
          dateKey: '2023-11-14',
          category: 'Focus',
          isSession: true,
        );
        final shorter = CanonicalInterval(
          id: 'shorter',
          startMs: start,
          endMs: start + 10 * 60 * 1000,
          dateKey: '2023-11-14',
          category: 'Focus',
          isSession: true,
        );

        final healed = UniversalIntervalLedger.reconcileOverlappingSessions([
          longer,
          shorter,
        ]);

        expect(healed.length, 1);
        expect(healed.first.id, 'longer');
        expect(healed.first.durationMs, 60 * 60 * 1000);
      },
    );

    test('overnight active IN session is not cut off at 23:59:59.999', () {
      final inDt = DateTime(2026, 4, 10, 23, 30);
      final nowDt = DateTime(2026, 4, 11, 0, 30);
      final inMoment = Moment(
        id: 101,
        timestamp: inDt.millisecondsSinceEpoch,
        date: '2026-04-10',
        note: 'Overnight focus',
        category: 'Focus',
        type: 'in',
      );

      final ledger = UniversalIntervalLedger.reconstructAndSlice([
        inMoment,
      ], referenceNow: nowDt);

      final totalMs = ledger.fold<int>(0, (sum, i) => sum + i.durationMs);
      expect(totalMs, const Duration(minutes: 60).inMilliseconds);
    });
  });
}
