import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/services/nk_anomaly_detector.dart';

void main() {
  const detector = NkAnomalyDetector.instance;

  group('NkAnomalyDetector.detectWeeklyAnomalies', () {
    test('detects surge when z > 2.0 and drop when z < -2.0', () {
      final insights = detector.detectWeeklyAnomalies({
        // Baseline: [10, 12, 10, 8] -> mean=10, stdDev=sqrt(2)=1.4142
        // Current: 14 -> z = +2.828 > 2.0 (surge)
        'Deep Work': [10.0, 12.0, 10.0, 8.0, 14.0],
        // Baseline: [10, 12, 10, 8] -> mean=10, stdDev=1.4142
        // Current: 6 -> z = -2.828 < -2.0 (drop)
        'Exercise': [10.0, 12.0, 10.0, 8.0, 6.0],
        // Baseline: [10, 12, 10, 8] -> Current: 11 -> z = +0.707 (normal)
        'Reading': [10.0, 12.0, 10.0, 8.0, 11.0],
      });

      expect(insights, hasLength(2));
      expect(
        insights.map((i) => i.category),
        containsAll(['Deep Work', 'Exercise']),
      );

      final surge = insights.firstWhere((i) => i.category == 'Deep Work');
      expect(surge.type, AnomalyType.surge);
      expect(surge.zScore, greaterThan(2.0));
      expect(surge.baselineMeanHours, closeTo(10.0, 1e-6));

      final drop = insights.firstWhere((i) => i.category == 'Exercise');
      expect(drop.type, AnomalyType.drop);
      expect(drop.zScore, lessThan(-2.0));
    });

    test('skips categories with insufficient history or zero variance', () {
      final insights = detector.detectWeeklyAnomalies({
        'Too Short': [5.0, 6.0, 20.0],
        'Constant': [4.0, 4.0, 4.0, 4.0, 12.0],
      });

      expect(insights, isEmpty);
    });
  });

  group('NkAnomalyDetector.inferCircadianPeakWindow', () {
    test('infers contiguous peak window and wraps around midnight', () {
      final window = detector.inferCircadianPeakWindow({
        9: 1.0,
        14: 0.5,
        22: 2.0,
        23: 4.0,
        0: 3.0,
        1: 0.5,
      });

      expect(window, isNotNull);
      expect(window!.startHour, 22);
      expect(window.endHour, 1);
      expect(window.peakHour, 23);
      expect(window.windowDuration, closeTo(9.0, 1e-6));
      expect(window.totalDuration, closeTo(11.0, 1e-6));
      expect(window.shareOfTotal, closeTo(9.0 / 11.0, 1e-6));
    });

    test('returns null for empty or invalid input', () {
      expect(detector.inferCircadianPeakWindow({}), isNull);
      expect(detector.inferCircadianPeakWindow({10: 0.0}), isNull);
      expect(
        detector.inferCircadianPeakWindow({10: 2.0}, windowSizeHours: 0),
        isNull,
      );
    });
  });
}
