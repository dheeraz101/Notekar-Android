import 'package:notekar/services/universal_interval_ledger.dart';

/// A suggested merge between two adjacent [CanonicalInterval]s.
class MergeSuggestion {
  const MergeSuggestion({
    required this.first,
    required this.second,
    required this.gapMs,
  });

  final CanonicalInterval first;
  final CanonicalInterval second;
  final int gapMs;

  Duration get gap => Duration(milliseconds: gapMs);
}

/// Advises when adjacent [CanonicalInterval]s can be merged.
class SessionMergeAdvisor {
  const SessionMergeAdvisor();

  /// Default maximum gap between intervals (15 minutes).
  static const int defaultMaxGapMs = 15 * 60 * 1000;

  /// Finds adjacent same-category [CanonicalInterval] pairs with a non-negative
  /// gap of at most [maxGapMs] and empty notes on both intervals.
  List<MergeSuggestion> findSuggestions(
    List<CanonicalInterval> intervals, {
    int maxGapMs = defaultMaxGapMs,
  }) {
    if (intervals.length < 2) return const [];

    final sorted = List<CanonicalInterval>.from(intervals)
      ..sort((a, b) {
        final startCmp = a.startMs.compareTo(b.startMs);
        return startCmp != 0 ? startCmp : a.endMs.compareTo(b.endMs);
      });

    final suggestions = <MergeSuggestion>[];
    for (var i = 0; i < sorted.length - 1; i++) {
      final first = sorted[i];
      final second = sorted[i + 1];

      if (first.category != second.category) continue;
      if (first.note.trim().isNotEmpty || second.note.trim().isNotEmpty) {
        continue;
      }

      final gapMs = second.startMs - first.endMs;
      if (gapMs < 0 || gapMs > maxGapMs) continue;

      suggestions.add(
        MergeSuggestion(first: first, second: second, gapMs: gapMs),
      );
    }

    return suggestions;
  }
}
