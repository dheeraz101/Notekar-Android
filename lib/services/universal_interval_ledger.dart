import 'dart:math' as math;

import 'package:notekar/models/moment.dart';
import 'package:notekar/utils/app_utils.dart';

/// A mathematically bounded continuous time segment in NoteKar.
class CanonicalInterval {
  const CanonicalInterval({
    required this.id,
    required this.startMs,
    required this.endMs,
    required this.dateKey,
    required this.category,
    this.goalId,
    required this.isSession,
    this.note = '',
    this.tags = const [],
    this.inMomentId,
    this.outMomentId,
    this.isOngoing = false,
    this.isAutoRecovered = false,
  });

  final String id;
  final int startMs;
  final int endMs;
  final String dateKey;
  final String category;
  final String? goalId;
  final bool isSession;
  final String note;
  final List<String> tags;
  final int? inMomentId;
  final int? outMomentId;
  final bool isOngoing;
  final bool isAutoRecovered;

  int get durationMs => math.max(0, endMs - startMs);
  Duration get duration => Duration(milliseconds: durationMs);

  CanonicalInterval copyWith({
    String? id,
    int? startMs,
    int? endMs,
    String? dateKey,
    String? category,
    String? goalId,
    bool? isSession,
    String? note,
    List<String>? tags,
    int? inMomentId,
    int? outMomentId,
    bool? isOngoing,
    bool? isAutoRecovered,
  }) {
    return CanonicalInterval(
      id: id ?? this.id,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      dateKey: dateKey ?? this.dateKey,
      category: category ?? this.category,
      goalId: goalId ?? this.goalId,
      isSession: isSession ?? this.isSession,
      note: note ?? this.note,
      tags: tags ?? this.tags,
      inMomentId: inMomentId ?? this.inMomentId,
      outMomentId: outMomentId ?? this.outMomentId,
      isOngoing: isOngoing ?? this.isOngoing,
      isAutoRecovered: isAutoRecovered ?? this.isAutoRecovered,
    );
  }

  /// Slices this interval across day boundaries so no interval crosses midnight.
  List<CanonicalInterval> sliceAtMidnights() {
    if (endMs <= startMs) return [];

    final slices = <CanonicalInterval>[];
    var currentStart = startMs;

    while (currentStart < endMs) {
      final startDt = DateTime.fromMillisecondsSinceEpoch(currentStart);
      final nextMidnight = DateTime(
        startDt.year,
        startDt.month,
        startDt.day + 1,
      ).millisecondsSinceEpoch;

      final sliceEnd = math.min(endMs, nextMidnight);
      final sliceDateKey =
          '${startDt.year.toString().padLeft(4, '0')}-${startDt.month.toString().padLeft(2, '0')}-${startDt.day.toString().padLeft(2, '0')}';

      slices.add(
        CanonicalInterval(
          id: '${id}_${slices.length}',
          startMs: currentStart,
          endMs: sliceEnd,
          dateKey: sliceDateKey,
          category: category,
          goalId: goalId,
          isSession: isSession,
          note: note,
          tags: tags,
          inMomentId: inMomentId,
          outMomentId: outMomentId,
          isOngoing: isOngoing && sliceEnd == endMs,
          isAutoRecovered: isAutoRecovered,
        ),
      );

      currentStart = sliceEnd;
    }

    return slices;
  }
}

/// The Universal Interval Ledger (UIL) Engine.
/// Reconstructs continuous session intervals globally, performs midnight slicing,
/// and handles multi-track category/goal reconciliation without orphaned endpoints.
class UniversalIntervalLedger {
  const UniversalIntervalLedger._();
  static const UniversalIntervalLedger instance = UniversalIntervalLedger._();

  List<CanonicalInterval> computeIntervals(
    List<Moment> rawMoments, {
    DateTime? referenceNow,
    bool reconcileCollisions = false,
  }) {
    final intervals = reconstructAndSlice(
      rawMoments,
      referenceNow: referenceNow,
    );
    if (reconcileCollisions) {
      return reconcileOverlappingSessions(intervals);
    }
    return intervals;
  }

  /// and midnight boundary slicing.
  static List<CanonicalInterval> reconstructAndSlice(
    List<Moment> rawMoments, {
    DateTime? referenceNow,
  }) {
    if (rawMoments.isEmpty) return const [];
    final nowMs = (referenceNow ?? DateTime.now()).millisecondsSinceEpoch;

    // 1. Sort all moments chronologically ascending
    // When timestamps match, OUT precedes IN so a closing session closes
    // before a new session on the same track begins.
    final sorted = List<Moment>.from(rawMoments)
      ..sort((a, b) {
        final cmp = a.timestamp.compareTo(b.timestamp);
        if (cmp != 0) return cmp;
        if (a.type == 'out' && b.type != 'out') return -1;
        if (b.type == 'out' && a.type != 'out') return 1;
        return a.id.compareTo(b.id);
      });

    final rawIntervals = <CanonicalInterval>[];
    final Map<String, Moment> activeInTracks = {};

    String canonicalCategory(Moment m) {
      final cat = m.category?.trim().toLowerCase() ?? '';
      if (cat == 'rest' ||
          cat == 'recovery' ||
          cat == 'rest & recovery' ||
          cat.contains('rest & recovery')) {
        return 'rest';
      }
      if (m.tags.any((t) {
        final lower = t.toLowerCase();
        return lower == 'rest' || lower == '#rest' || lower == 'recovery';
      })) {
        return 'rest';
      }
      final note = m.note.trim().toLowerCase();
      if (note.contains('rest & recovery') ||
          note == 'rest' ||
          note == '#rest') {
        return 'rest';
      }
      if (cat.isNotEmpty) return cat;
      final tagCat = extractHashtagCategory(m.note);
      if (tagCat != null) return tagCat.trim().toLowerCase();
      return '';
    }

    String trackKey(Moment m) {
      final cat = canonicalCategory(m);
      final safeCat = cat.isEmpty ? 'general' : cat;
      return '$safeCat|${m.effectiveGoalId ?? ''}';
    }

    for (final m in sorted) {
      if (m.type == 'single') {
        rawIntervals.add(
          CanonicalInterval(
            id: 'single_${m.id}',
            startMs: m.timestamp,
            endMs: m.timestamp,
            dateKey: m.date,
            category: m.category ?? 'General',
            goalId: m.effectiveGoalId,
            isSession: false,
            note: m.note,
            tags: m.tags,
            inMomentId: m.id,
          ),
        );
      } else if (m.type == 'in') {
        final exactKey = trackKey(m);
        if (activeInTracks.containsKey(exactKey)) {
          // Auto-close preceding session on the same track at start of new IN
          final prevIn = activeInTracks.remove(exactKey)!;
          final endTs = m.timestamp > prevIn.timestamp
              ? m.timestamp
              : prevIn.timestamp + 1000;
          rawIntervals.add(
            CanonicalInterval(
              id: 'sess_${prevIn.id}_${m.id}',
              startMs: prevIn.timestamp,
              endMs: endTs,
              dateKey: prevIn.date,
              category: prevIn.category ?? 'General',
              goalId: prevIn.effectiveGoalId,
              isSession: true,
              note: prevIn.note,
              tags: prevIn.tags,
              inMomentId: prevIn.id,
              outMomentId: m.id,
              isOngoing: false,
            ),
          );
        }
        activeInTracks[exactKey] = m;
      } else if (m.type == 'out') {
        // Multi-track pairing: exact match -> category match -> oldest open track
        final exactKey = trackKey(m);
        String? matchedKey;

        if (activeInTracks.containsKey(exactKey)) {
          matchedKey = exactKey;
        } else {
          final cat = canonicalCategory(m);
          final matchingCatKey = activeInTracks.keys
              .where(
                (k) =>
                    k.startsWith('$cat|') ||
                    (cat.isNotEmpty && k.split('|').first == cat),
              )
              .firstOrNull;
          if (matchingCatKey != null) {
            matchedKey = matchingCatKey;
          } else if (activeInTracks.isNotEmpty) {
            matchedKey = activeInTracks.keys.first;
          }
        }

        if (matchedKey != null) {
          final activeIn = activeInTracks.remove(matchedKey)!;
          final endTs = m.timestamp > activeIn.timestamp
              ? m.timestamp
              : activeIn.timestamp + 1000;
          rawIntervals.add(
            CanonicalInterval(
              id: 'sess_${activeIn.id}_${m.id}',
              startMs: activeIn.timestamp,
              endMs: endTs,
              dateKey: activeIn.date,
              category: activeIn.category ?? m.category ?? 'General',
              goalId: activeIn.effectiveGoalId ?? m.effectiveGoalId,
              isSession: true,
              note: activeIn.note.isNotEmpty ? activeIn.note : m.note,
              tags: activeIn.tags.isNotEmpty ? activeIn.tags : m.tags,
              inMomentId: activeIn.id,
              outMomentId: m.id,
              isOngoing: false,
            ),
          );
        } else {
          // Standalone OUT without preceding IN: emit 0-duration reference
          rawIntervals.add(
            CanonicalInterval(
              id: 'orphan_out_${m.id}',
              startMs: m.timestamp,
              endMs: m.timestamp,
              dateKey: m.date,
              category: m.category ?? 'General',
              goalId: m.effectiveGoalId,
              isSession: false,
              note: m.note,
              tags: m.tags,
              outMomentId: m.id,
            ),
          );
        }
      }
    }

    // Process unclosed IN moments
    for (final activeIn in activeInTracks.values) {
      final inDateKey = activeIn.date;
      final nowDateKey = dateKey(DateTime.fromMillisecondsSinceEpoch(nowMs));
      final isToday = inDateKey == nowDateKey;
      final endTs = isToday
          ? math.max(activeIn.timestamp + 1000, nowMs)
          : math.max(
              activeIn.timestamp + 1000,
              math.min(
                nowMs,
                activeIn.timestamp + const Duration(hours: 2).inMilliseconds,
              ),
            );
      rawIntervals.add(
        CanonicalInterval(
          id: 'ongoing_${activeIn.id}',
          startMs: activeIn.timestamp,
          endMs: endTs,
          dateKey: activeIn.date,
          category: activeIn.category ?? 'General',
          goalId: activeIn.effectiveGoalId,
          isSession: true,
          note: activeIn.note,
          tags: activeIn.tags,
          inMomentId: activeIn.id,
          isOngoing: isToday,
          isAutoRecovered: !isToday,
        ),
      );
    }

    // 3. Slice all intervals crossing midnight boundaries
    final sliced = <CanonicalInterval>[];
    for (final interval in rawIntervals) {
      if (interval.isSession && interval.durationMs > 0) {
        sliced.addAll(interval.sliceAtMidnights());
      } else {
        sliced.add(interval);
      }
    }

    // Sort chronologically ascending
    sliced.sort((a, b) => a.startMs.compareTo(b.startMs));
    return sliced;
  }

  /// Surgical boundary reconciliation for overlapping session intervals (MAJ-02).
  ///
  /// Detects collision ($Start_B < End_A$) between session intervals, healing boundary overlap
  /// by clamping $End_A = \min(End_A, Start_B)$ so sessions remain contiguous and non-overlapping
  /// without mutating raw underlying moments.
  static List<CanonicalInterval> reconcileOverlappingSessions(
    List<CanonicalInterval> intervals, {
    bool sameCategoryOnly = false,
  }) {
    if (intervals.length <= 1) return intervals;

    final sorted = List<CanonicalInterval>.from(intervals)
      ..sort((a, b) {
        final cmp = a.startMs.compareTo(b.startMs);
        if (cmp != 0) return cmp;
        return a.durationMs.compareTo(b.durationMs);
      });

    final healed = <CanonicalInterval>[];

    for (int i = 0; i < sorted.length; i++) {
      var current = sorted[i];

      if (current.isSession && i + 1 < sorted.length) {
        for (int j = i + 1; j < sorted.length; j++) {
          final next = sorted[j];
          if (!next.isSession) continue;
          if (next.startMs >= current.endMs) break;
          if (!sameCategoryOnly ||
              current.category.toLowerCase() == next.category.toLowerCase()) {
            final clampedEnd = math.max(current.startMs, next.startMs);
            current = current.copyWith(endMs: clampedEnd);
            break;
          }
        }
      }

      if (!current.isSession || current.durationMs > 0) {
        healed.add(current);
      }
    }

    return healed;
  }

  /// Computes interval duration-weighted time slot distribution across:
  /// - Morning: 6 AM – 12 PM (6 <= hour < 12)
  /// - Afternoon: 12 PM – 5 PM (12 <= hour < 17)
  /// - Evening: 5 PM – 10 PM (17 <= hour < 22)
  /// - Night: 10 PM – 6 AM (hour >= 22 or hour < 6)
  ///
  /// Multi-hour session intervals are partitioned with exact millisecond precision.
  /// Zero-duration moments are assigned to their instant time slot.
  static TimeSlotDistribution computeTimeSlotBias(
    List<CanonicalInterval> intervals,
  ) {
    if (intervals.isEmpty) {
      return const TimeSlotDistribution(
        morningMs: 0,
        afternoonMs: 0,
        eveningMs: 0,
        nightMs: 0,
        totalMs: 0,
        morningPct: 0,
        afternoonPct: 0,
        eveningPct: 0,
        nightPct: 0,
        peakSlot: 'None',
      );
    }

    int morningMs = 0;
    int afternoonMs = 0;
    int eveningMs = 0;
    int nightMs = 0;

    for (final interval in intervals) {
      if (interval.durationMs == 0) {
        final hour = DateTime.fromMillisecondsSinceEpoch(interval.startMs).hour;
        if (hour >= 6 && hour < 12) {
          morningMs += 60000;
        } else if (hour >= 12 && hour < 17) {
          afternoonMs += 60000;
        } else if (hour >= 17 && hour < 22) {
          eveningMs += 60000;
        } else {
          nightMs += 60000;
        }
        continue;
      }

      final slices = interval.sliceAtMidnights();
      for (final slice in slices) {
        final startDt = DateTime.fromMillisecondsSinceEpoch(slice.startMs);
        final y = startDt.year;
        final m = startDt.month;
        final d = startDt.day;

        final t0 = DateTime(y, m, d, 0).millisecondsSinceEpoch;
        final t6 = DateTime(y, m, d, 6).millisecondsSinceEpoch;
        final t12 = DateTime(y, m, d, 12).millisecondsSinceEpoch;
        final t17 = DateTime(y, m, d, 17).millisecondsSinceEpoch;
        final t22 = DateTime(y, m, d, 22).millisecondsSinceEpoch;
        final t24 = DateTime(y, m, d + 1, 0).millisecondsSinceEpoch;

        final s = slice.startMs;
        final e = slice.endMs;

        // Night: 0..6 and 22..24
        nightMs += math.max(0, math.min(e, t6) - math.max(s, t0));
        morningMs += math.max(0, math.min(e, t12) - math.max(s, t6));
        afternoonMs += math.max(0, math.min(e, t17) - math.max(s, t12));
        eveningMs += math.max(0, math.min(e, t22) - math.max(s, t17));
        nightMs += math.max(0, math.min(e, t24) - math.max(s, t22));
      }
    }

    final totalMs = morningMs + afternoonMs + eveningMs + nightMs;
    if (totalMs == 0) {
      return const TimeSlotDistribution(
        morningMs: 0,
        afternoonMs: 0,
        eveningMs: 0,
        nightMs: 0,
        totalMs: 0,
        morningPct: 0,
        afternoonPct: 0,
        eveningPct: 0,
        nightPct: 0,
        peakSlot: 'None',
      );
    }

    final mPct = (morningMs / totalMs * 100).round();
    final aPct = (afternoonMs / totalMs * 100).round();
    final ePct = (eveningMs / totalMs * 100).round();
    final nPct = (nightMs / totalMs * 100).round();

    int maxMs = morningMs;
    String peak = 'Morning';
    if (afternoonMs > maxMs) {
      maxMs = afternoonMs;
      peak = 'Afternoon';
    }
    if (eveningMs > maxMs) {
      maxMs = eveningMs;
      peak = 'Evening';
    }
    if (nightMs > maxMs) {
      maxMs = nightMs;
      peak = 'Night';
    }

    return TimeSlotDistribution(
      morningMs: morningMs,
      afternoonMs: afternoonMs,
      eveningMs: eveningMs,
      nightMs: nightMs,
      totalMs: totalMs,
      morningPct: mPct,
      afternoonPct: aPct,
      eveningPct: ePct,
      nightPct: nPct,
      peakSlot: peak,
    );
  }
}

/// Represents duration-weighted distribution across day parts.
class TimeSlotDistribution {
  const TimeSlotDistribution({
    required this.morningMs,
    required this.afternoonMs,
    required this.eveningMs,
    required this.nightMs,
    required this.totalMs,
    required this.morningPct,
    required this.afternoonPct,
    required this.eveningPct,
    required this.nightPct,
    required this.peakSlot,
  });

  final int morningMs;
  final int afternoonMs;
  final int eveningMs;
  final int nightMs;
  final int totalMs;
  final int morningPct;
  final int afternoonPct;
  final int eveningPct;
  final int nightPct;
  final String peakSlot;
}
