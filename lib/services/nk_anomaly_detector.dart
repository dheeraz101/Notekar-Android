import 'dart:math' as math;

/// Classification of a weekly category-hour anomaly.
enum AnomalyType {
  /// Significant decrease compared to historical baseline (`z < -threshold`).
  drop,

  /// Significant increase compared to historical baseline (`z > threshold`).
  surge,
}

/// A detected Z-score anomaly for a single category's weekly hours.
class AnomalyInsight {
  const AnomalyInsight({
    required this.category,
    required this.type,
    required this.zScore,
    required this.currentWeekHours,
    required this.baselineMeanHours,
    required this.baselineStdDevHours,
  });

  final String category;
  final AnomalyType type;
  final double zScore;
  final double currentWeekHours;
  final double baselineMeanHours;
  final double baselineStdDevHours;

  @override
  String toString() =>
      'AnomalyInsight(category: $category, type: ${type.name}, '
      'z: ${zScore.toStringAsFixed(2)}, '
      'current: ${currentWeekHours.toStringAsFixed(1)}h, '
      'mean: ${baselineMeanHours.toStringAsFixed(1)}h)';
}

/// Inferred circadian peak-productivity or activity window.
class CircadianWindow {
  const CircadianWindow({
    required this.startHour,
    required this.endHour,
    required this.peakHour,
    required this.windowDuration,
    required this.totalDuration,
  });

  /// Inclusive start hour in `[0, 23]`.
  final int startHour;

  /// Exclusive end hour in `[0, 23]` (wraps modulo 24).
  final int endHour;

  /// Single hour in `[0, 23]` with the highest activity within the window.
  final int peakHour;

  /// Total activity duration inside this window.
  final double windowDuration;

  /// Total activity duration across all 24 hours.
  final double totalDuration;

  /// Fraction of total activity occurring within this window (`0.0` to `1.0`).
  double get shareOfTotal =>
      totalDuration > 0 ? windowDuration / totalDuration : 0.0;

  @override
  String toString() =>
      'CircadianWindow($startHour:00-$endHour:00, peak: $peakHour:00, '
      'share: ${(shareOfTotal * 100).toStringAsFixed(1)}%)';
}

/// 100% On-Device Anomaly Detector & Circadian Peak-Hour Inference Engine.
///
/// Computes Z-score anomalies over weekly category hours and infers
/// circadian peak-hour windows strictly locally with zero network telemetry.
class NkAnomalyDetector {
  const NkAnomalyDetector();

  static const NkAnomalyDetector instance = NkAnomalyDetector();

  /// Detects weekly category-hour anomalies using Z-scores.
  ///
  /// Each entry in [weeklyCategoryHours] maps a category name to an ordered
  /// list of weekly hour totals where the last element is the current week
  /// and preceding elements form the historical baseline.
  ///
  /// Categories with fewer than `minBaselineWeeks + 1` data points or zero
  /// baseline variance (`stdDev <= 1e-9`) are skipped.
  /// Results are sorted by `|zScore|` descending.
  List<AnomalyInsight> detectWeeklyAnomalies(
    Map<String, List<double>> weeklyCategoryHours, {
    double zThreshold = 2.0,
    int minBaselineWeeks = 3,
  }) {
    final insights = <AnomalyInsight>[];

    for (final entry in weeklyCategoryHours.entries) {
      final hours = entry.value;
      if (hours.length < minBaselineWeeks + 1) {
        continue;
      }

      final currentWeek = hours.last;
      final baseline = hours.sublist(0, hours.length - 1);
      final mean = baseline.reduce((a, b) => a + b) / baseline.length;

      var sumSquaredDiff = 0.0;
      for (final value in baseline) {
        final diff = value - mean;
        sumSquaredDiff += diff * diff;
      }
      final stdDev = math.sqrt(sumSquaredDiff / baseline.length);
      if (stdDev <= 1e-9) {
        continue;
      }

      final zScore = (currentWeek - mean) / stdDev;
      if (zScore < -zThreshold) {
        insights.add(
          AnomalyInsight(
            category: entry.key,
            type: AnomalyType.drop,
            zScore: zScore,
            currentWeekHours: currentWeek,
            baselineMeanHours: mean,
            baselineStdDevHours: stdDev,
          ),
        );
      } else if (zScore > zThreshold) {
        insights.add(
          AnomalyInsight(
            category: entry.key,
            type: AnomalyType.surge,
            zScore: zScore,
            currentWeekHours: currentWeek,
            baselineMeanHours: mean,
            baselineStdDevHours: stdDev,
          ),
        );
      }
    }

    insights.sort((a, b) => b.zScore.abs().compareTo(a.zScore.abs()));
    return insights;
  }

  /// Infers the contiguous circadian peak-hour window of length [windowSizeHours].
  ///
  /// [hourlyDurations] maps hour-of-day (`0..23`) to activity duration (hours
  /// or minutes). Wraps around midnight modulo 24. Returns `null` if
  /// [hourlyDurations] is empty, [windowSizeHours] is not in `1..24`, or total
  /// duration is `<= 0`.
  CircadianWindow? inferCircadianPeakWindow(
    Map<int, double> hourlyDurations, {
    int windowSizeHours = 3,
  }) {
    if (hourlyDurations.isEmpty ||
        windowSizeHours < 1 ||
        windowSizeHours > 24) {
      return null;
    }

    final buckets = List<double>.filled(24, 0.0);
    var totalDuration = 0.0;
    for (final entry in hourlyDurations.entries) {
      if (entry.key >= 0 && entry.key < 24 && entry.value > 0) {
        buckets[entry.key] += entry.value;
        totalDuration += entry.value;
      }
    }

    if (totalDuration <= 0.0) {
      return null;
    }

    var bestStart = 0;
    var bestSum = -1.0;

    for (var start = 0; start < 24; start++) {
      var windowSum = 0.0;
      for (var offset = 0; offset < windowSizeHours; offset++) {
        windowSum += buckets[(start + offset) % 24];
      }
      if (windowSum > bestSum) {
        bestSum = windowSum;
        bestStart = start;
      }
    }

    var peakHour = bestStart;
    var peakValue = -1.0;
    for (var offset = 0; offset < windowSizeHours; offset++) {
      final hour = (bestStart + offset) % 24;
      if (buckets[hour] > peakValue) {
        peakValue = buckets[hour];
        peakHour = hour;
      }
    }

    return CircadianWindow(
      startHour: bestStart,
      endHour: (bestStart + windowSizeHours) % 24,
      peakHour: peakHour,
      windowDuration: bestSum,
      totalDuration: totalDuration,
    );
  }
}
