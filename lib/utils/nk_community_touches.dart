import 'package:notekar/services/universal_interval_ledger.dart';

/// Subtle community-inspired touches and easter-egg utilities for NoteKar.
abstract final class NkCommunityTouches {
  /// Builds a 24-slot ASCII timeline bar representing hourly activity (00-23).
  ///
  /// Each slot corresponds to one hour of the day: `█` indicates at least one
  /// interval overlaps that hour, and `░` indicates no recorded activity.
  static String buildAsciiDayTimeline(List<CanonicalInterval> intervals) {
    final activeHours = List<bool>.filled(24, false);

    for (final interval in intervals) {
      if (interval.endMs <= interval.startMs) continue;

      final start = DateTime.fromMillisecondsSinceEpoch(interval.startMs);
      final dayStart = DateTime(start.year, start.month, start.day);

      for (var hour = 0; hour < 24; hour++) {
        if (activeHours[hour]) continue;
        final slotStartMs = dayStart
            .add(Duration(hours: hour))
            .millisecondsSinceEpoch;
        final slotEndMs = dayStart
            .add(Duration(hours: hour + 1))
            .millisecondsSinceEpoch;
        if (interval.startMs < slotEndMs && interval.endMs > slotStartMs) {
          activeHours[hour] = true;
        }
      }
    }

    return activeHours.map((active) => active ? '█' : '░').join();
  }

  /// Returns a milestone message celebrating a logging streak.
  static String streakMilestoneMessage(
    int days,
    String topCategory,
    int totalHours,
  ) {
    final category = topCategory.trim().isEmpty ? 'Focus' : topCategory.trim();
    if (days <= 0) {
      return 'Start your streak today — $totalHours hrs logged in $category.';
    }
    if (days >= 365) {
      return '$days-day streak! A full year of $category ($totalHours hrs).';
    }
    if (days >= 100) {
      return '$days-day streak! Century club in $category ($totalHours hrs).';
    }
    if (days >= 30) {
      return '$days-day streak! A full month of $category ($totalHours hrs).';
    }
    if (days >= 7) {
      return '$days-day streak! $totalHours hrs in $category and counting.';
    }
    return '$days-day streak underway — $totalHours hrs in $category.';
  }

  /// Returns `true` when [dt] falls in the late-night "midnight oil" window
  /// (00:00 through 03:59 local time).
  static bool isMidnightOil(DateTime dt) => dt.hour >= 0 && dt.hour < 4;
}
