import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/services/universal_interval_ledger.dart';
import 'package:notekar/utils/nk_community_touches.dart';

void main() {
  group('NkCommunityTouches.buildAsciiDayTimeline', () {
    test('returns 24 empty slots when intervals list is empty', () {
      final result = NkCommunityTouches.buildAsciiDayTimeline(const []);
      expect(result.length, 24);
      expect(result, '░' * 24);
    });

    test('marks exact hourly slots without bleeding into end boundary', () {
      final start = DateTime(2026, 12, 1, 9, 0);
      final end = DateTime(2026, 12, 1, 11, 0);
      final interval = CanonicalInterval(
        id: '1',
        startMs: start.millisecondsSinceEpoch,
        endMs: end.millisecondsSinceEpoch,
        dateKey: '2026-12-01',
        category: 'Deep Work',
        isSession: true,
      );

      final result = NkCommunityTouches.buildAsciiDayTimeline([interval]);
      expect(result.length, 24);
      expect(result[8], '░');
      expect(result[9], '█');
      expect(result[10], '█');
      expect(result[11], '░');
    });

    test('ignores zero-duration or inverted intervals', () {
      final t = DateTime(2026, 12, 1, 14, 30).millisecondsSinceEpoch;
      final zero = CanonicalInterval(
        id: 'z',
        startMs: t,
        endMs: t,
        dateKey: '2026-12-01',
        category: 'Focus',
        isSession: false,
      );

      expect(NkCommunityTouches.buildAsciiDayTimeline([zero]), '░' * 24);
    });
  });

  group('NkCommunityTouches.streakMilestoneMessage', () {
    test('formats milestone tiers with days, category, and hours', () {
      expect(
        NkCommunityTouches.streakMilestoneMessage(0, 'Coding', 2),
        contains('Start your streak today'),
      );
      expect(
        NkCommunityTouches.streakMilestoneMessage(3, 'Reading', 5),
        contains('3-day streak underway'),
      );
      expect(
        NkCommunityTouches.streakMilestoneMessage(7, 'Deep Work', 18),
        contains('7-day streak! 18 hrs in Deep Work'),
      );
      expect(
        NkCommunityTouches.streakMilestoneMessage(30, 'Writing', 60),
        contains('A full month of Writing'),
      );
      expect(
        NkCommunityTouches.streakMilestoneMessage(100, 'Coding', 250),
        contains('Century club in Coding'),
      );
      expect(
        NkCommunityTouches.streakMilestoneMessage(365, 'Study', 800),
        contains('A full year of Study'),
      );
    });
  });

  group('NkCommunityTouches.isMidnightOil', () {
    test('returns true between 00:00 and 03:59, false otherwise', () {
      expect(
        NkCommunityTouches.isMidnightOil(DateTime(2026, 12, 1, 0, 0)),
        isTrue,
      );
      expect(
        NkCommunityTouches.isMidnightOil(DateTime(2026, 12, 1, 3, 59)),
        isTrue,
      );
      expect(
        NkCommunityTouches.isMidnightOil(DateTime(2026, 12, 1, 4, 0)),
        isFalse,
      );
      expect(
        NkCommunityTouches.isMidnightOil(DateTime(2026, 12, 1, 23, 59)),
        isFalse,
      );
    });
  });
}
