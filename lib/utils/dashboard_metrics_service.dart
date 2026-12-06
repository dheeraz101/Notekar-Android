import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:notekar/models/history_timeline_models.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/services/universal_interval_ledger.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/life_audit_service.dart';

enum DashboardTimeframe {
  today,
  week,
  month,
  all;

  String get label => switch (this) {
    DashboardTimeframe.today => 'Today',
    DashboardTimeframe.week => 'Week',
    DashboardTimeframe.month => 'Month',
    DashboardTimeframe.all => 'All',
  };
}

/// Cognitive Work-to-Rest ratio and intentional recovery balance.
class RecoveryBalanceData {
  const RecoveryBalanceData({
    required this.workDuration,
    required this.restDuration,
    required this.ratio,
    required this.statusLabel,
    required this.isOptimal,
  });

  final Duration workDuration;
  final Duration restDuration;
  final double ratio;
  final String statusLabel;
  final bool isOptimal;
}

/// Flow State Quality Index: deep focus vs micro-burst fragmentation.
class FlowStateQualityData {
  const FlowStateQualityData({
    required this.deepFocusMinutes,
    required this.flowBlockMinutes,
    required this.fragmentedMinutes,
    required this.deepFocusPercentage,
  });

  final int deepFocusMinutes;
  final int flowBlockMinutes;
  final int fragmentedMinutes;
  final int deepFocusPercentage;
}

/// Rest Gap Recovery Rate: redeemed void vs unmonitored loss.
class RestGapRecoveryData {
  const RestGapRecoveryData({
    required this.totalVoidMinutes,
    required this.claimedRestMinutes,
    required this.recoveryPercentage,
  });

  final int totalVoidMinutes;
  final int claimedRestMinutes;
  final int recoveryPercentage;
}

/// Dynamic velocity comparing actual completion rate against elapsed days.
class DynamicPacingBurnDownData {
  const DynamicPacingBurnDownData({
    required this.velocityLabel,
    required this.isAhead,
    required this.dailyNeededMinutes,
    required this.paceDescription,
  });

  final String velocityLabel;
  final bool isAhead;
  final int dailyNeededMinutes;
  final String paceDescription;
}

class TimeSlotStat {
  const TimeSlotStat({
    required this.name,
    required this.rangeLabel,
    required this.count,
    required this.percentage,
    required this.isPeak,
  });

  final String name;
  final String rangeLabel;
  final int count;
  final int percentage;
  final bool isPeak;
}

class TimeSlotBiasData {
  const TimeSlotBiasData({
    required this.headline,
    required this.peakSlotName,
    required this.slots,
  });

  final String headline;
  final String peakSlotName;
  final List<TimeSlotStat> slots;
}

class DayRhythmStat {
  const DayRhythmStat({
    required this.dayLabel,
    required this.trackedDuration,
    required this.count,
    required this.isToday,
  });

  final String dayLabel;
  final Duration trackedDuration;
  final int count;
  final bool isToday;
}

class DailyRhythmData {
  const DailyRhythmData({required this.days, required this.comparisonText});

  final List<DayRhythmStat> days;
  final String comparisonText;
}

class FocusCategoryStat {
  const FocusCategoryStat({
    required this.name,
    required this.color,
    required this.duration,
    required this.percentage,
    required this.count,
  });

  final String name;
  final Color color;
  final Duration duration;
  final int percentage;
  final int count;
}

class FocusBreakdownData {
  const FocusBreakdownData({required this.categories});

  final List<FocusCategoryStat> categories;
}

class ActivityGridStats {
  const ActivityGridStats({
    required this.longestStreak,
    required this.currentStreak,
    this.habitStrength = 0,
    required this.activeDaysCount,
    required this.totalDaysCount,
    required this.dayIntensities,
  });

  final int longestStreak;
  final int currentStreak;
  final int habitStrength; // Exponential half-life decay percentage (0-100%)
  final int activeDaysCount;
  final int totalDaysCount;
  final Map<String, int> dayIntensities;
}

class ExecutiveDashboardData {
  const ExecutiveDashboardData({
    required this.timeframe,
    required this.totalTracked,
    required this.totalMoments,
    required this.paceText,
    required this.paceIsPositive,
    required this.activityRingRatio,
    required this.timeSlotBias,
    required this.dailyRhythm,
    required this.focusBreakdown,
    required this.gridStats,
    this.recoveryBalance,
    this.flowStateQuality,
    this.restGapRecovery,
    this.dynamicPacing,
    this.productivityScore = 0,
  });

  final DashboardTimeframe timeframe;
  final Duration totalTracked;
  final int totalMoments;
  final String paceText;
  final bool paceIsPositive;
  final double activityRingRatio;
  final TimeSlotBiasData timeSlotBias;
  final DailyRhythmData dailyRhythm;
  final FocusBreakdownData focusBreakdown;
  final ActivityGridStats gridStats;
  final RecoveryBalanceData? recoveryBalance;
  final FlowStateQualityData? flowStateQuality;
  final RestGapRecoveryData? restGapRecovery;
  final DynamicPacingBurnDownData? dynamicPacing;
  final int productivityScore; // Focus Quality Score (0-100) (MAJ-08)

  int get focusQualityScore => productivityScore;

  RestGapRecoveryData? get restRecovery => restGapRecovery;
  FlowStateQualityData? get flowQuality => flowStateQuality;

  String get formattedTotalTracked {
    final totalMinutes = totalTracked.inMinutes;
    if (totalMinutes <= 0) return '0m';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0 && mins > 0) {
      return '${hours}h ${mins}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${mins}m';
    }
  }

  Duration get untrackedDuration {
    final days = switch (timeframe) {
      DashboardTimeframe.today => 1,
      DashboardTimeframe.week => 7,
      DashboardTimeframe.month => 30,
      DashboardTimeframe.all => math.max(30, gridStats.totalDaysCount),
    };
    final conscious = Duration(hours: days * 10);
    final diff = conscious - totalTracked;
    return diff.isNegative ? Duration.zero : diff;
  }
}

class DashboardMetricsService {
  /// Computes Executive Dashboard metrics asynchronously in a background isolate for smooth 120fps UI.
  static Future<ExecutiveDashboardData> calculateAsync({
    required List<Moment> entries,
    required DashboardTimeframe timeframe,
    required Palette p,
  }) {
    if (entries.length < 50) {
      return Future.value(
        calculate(entries: entries, timeframe: timeframe, p: p),
      );
    }
    return Isolate.run(
      () => calculate(entries: entries, timeframe: timeframe, p: p),
    );
  }

  static ExecutiveDashboardData calculate({
    required List<Moment> entries,
    required DashboardTimeframe timeframe,
    required Palette p,
  }) {
    final now = DateTime.now();

    // 1. Reconstruct canonical intervals and perform midnight slicing globally FIRST
    final allSlices = UniversalIntervalLedger.reconstructAndSlice(
      entries,
      referenceNow: now,
    );

    // 2. Filter slices into current period using dateKey and timestamp
    final todayKey = dateKey(now);
    final weekStartDt = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final monthStartDt = DateTime(now.year, now.month, 1);

    final currentSlices = allSlices.where((s) {
      return switch (timeframe) {
        DashboardTimeframe.today => s.dateKey == todayKey,
        DashboardTimeframe.week =>
          s.startMs >= weekStartDt.millisecondsSinceEpoch,
        DashboardTimeframe.month =>
          s.startMs >= monthStartDt.millisecondsSinceEpoch,
        DashboardTimeframe.all => true,
      };
    }).toList();

    int currentTrackedMs = 0;
    for (final s in currentSlices) {
      if (s.isSession) {
        currentTrackedMs += s.durationMs;
      }
    }
    final totalTracked = Duration(milliseconds: currentTrackedMs);

    final (currentEntries, previousEntries, prevPeriodLabel) =
        _filterTimeframes(entries, timeframe, now);

    final totalMoments = currentEntries.length;
    final prevMoments = previousEntries.length;

    // 3. Compute Pace vs previous period
    final (paceText, paceIsPositive) = _computePace(
      currentCount: totalMoments,
      prevCount: prevMoments,
      periodLabel: prevPeriodLabel,
    );

    // 4. Compute Activity Ring Ratio (based on typical target for timeframe)
    final ringRatio = _computeRingRatio(
      timeframe: timeframe,
      trackedMinutes: totalTracked.inMinutes,
      momentCount: totalMoments,
    );

    // 5. Intelligent Time-Slot Bias
    final timeSlotBias = _computeTimeSlotBias(
      currentEntries.isNotEmpty ? currentEntries : entries,
    );

    // 6. 7-Day Consistency Rhythm (Mon - Sun)
    final dailyRhythm = _computeDailyRhythm(entries, now);

    // 7. Focus Category Breakdown
    final focusBreakdown = _computeFocusBreakdown(currentEntries, p);

    // 8. 90-Day Activity Grid & Streaks
    final gridStats = _computeGridStats(entries, now);

    // 9. Cognitive Work-to-Rest Ratio
    final workSlices = currentSlices.where(
      (s) => s.isSession && s.category.toLowerCase() != 'rest',
    );
    final restSlices = currentSlices.where(
      (s) => s.isSession && s.category.toLowerCase() == 'rest',
    );
    final workMs = workSlices.fold(0, (sum, s) => sum + s.durationMs);
    final restMs = restSlices.fold(0, (sum, s) => sum + s.durationMs);
    final workDuration = Duration(milliseconds: workMs);
    final restDuration = Duration(milliseconds: restMs);

    final double recRatio = restMs > 0
        ? (workMs / restMs)
        : (workMs > 0 ? 99.0 : 0.0);
    final String recLabel;
    final bool recOptimal;
    if (workMs == 0 && restMs == 0) {
      recLabel = 'No Activity Logged';
      recOptimal = true;
    } else if (restMs == 0 && workDuration.inHours >= 5) {
      recLabel = 'Rest Deficit (${workDuration.inHours}h focus, 0m rest)';
      recOptimal = false;
    } else if (restMs > 0 && recRatio <= 4.5) {
      recLabel = 'Balanced (1h rest per ${recRatio.toStringAsFixed(1)}h focus)';
      recOptimal = true;
    } else if (restMs > 0) {
      recLabel =
          'High Intensity (1h rest per ${recRatio.toStringAsFixed(1)}h focus)';
      recOptimal = false;
    } else {
      recLabel = 'Restorative Balance';
      recOptimal = true;
    }

    final recoveryBalance = RecoveryBalanceData(
      workDuration: workDuration,
      restDuration: restDuration,
      ratio: recRatio,
      statusLabel: recLabel,
      isOptimal: recOptimal,
    );

    // 10. Flow State Quality Index
    int deepFocusMs = 0;
    int flowBlockMs = 0;
    int fragmentedMs = 0;

    for (final s in currentSlices.where((s) => s.isSession)) {
      final mins = s.durationMs ~/ 60000;
      if (mins >= 45) {
        deepFocusMs += s.durationMs;
      } else if (mins >= 20) {
        flowBlockMs += s.durationMs;
      } else {
        fragmentedMs += s.durationMs;
      }
    }

    final deepPct = currentTrackedMs > 0
        ? ((deepFocusMs / currentTrackedMs) * 100).round()
        : 0;

    final flowStateQuality = FlowStateQualityData(
      deepFocusMinutes: deepFocusMs ~/ 60000,
      flowBlockMinutes: flowBlockMs ~/ 60000,
      fragmentedMinutes: fragmentedMs ~/ 60000,
      deepFocusPercentage: deepPct,
    );

    // 11. Rest Gap Recovery Rate
    final consciousDays = switch (timeframe) {
      DashboardTimeframe.today => 1,
      DashboardTimeframe.week => 7,
      DashboardTimeframe.month => 30,
      DashboardTimeframe.all => math.max(30, entries.isNotEmpty ? 30 : 1),
    };
    final totalConsciousMins =
        (consciousDays * LifeAuditService.defaultConsciousHoursPerDay * 60)
            .round();
    final trackedMins = currentTrackedMs ~/ 60000;
    final totalVoidMins = math.max(0, totalConsciousMins - trackedMins);
    final claimedRestMins = restMs ~/ 60000;
    final recPct = totalVoidMins > 0
        ? ((claimedRestMins / (claimedRestMins + totalVoidMins)) * 100)
              .round()
              .clamp(0, 100)
        : 100;

    final restGapRecovery = RestGapRecoveryData(
      totalVoidMinutes: totalVoidMins,
      claimedRestMinutes: claimedRestMins,
      recoveryPercentage: recPct,
    );

    // 12. Dynamic Pacing Burn-Down
    final int targetExpectedMins = switch (timeframe) {
      DashboardTimeframe.today => 360,
      DashboardTimeframe.week => 2400,
      DashboardTimeframe.month => 9600,
      DashboardTimeframe.all => 3000,
    };
    final double elapsedFraction = switch (timeframe) {
      DashboardTimeframe.today => (now.hour * 60 + now.minute) / (24 * 60),
      DashboardTimeframe.week => now.weekday / 7.0,
      DashboardTimeframe.month => now.day / 30.0,
      DashboardTimeframe.all => 1.0,
    };

    final double expectedMinsNow = targetExpectedMins * elapsedFraction;
    final double velocityDiff = trackedMins - expectedMinsNow;
    final bool isAhead = velocityDiff >= 0;
    final int pctDiff = expectedMinsNow > 0
        ? ((velocityDiff.abs() / expectedMinsNow) * 100).round()
        : 0;

    final String velLabel = isAhead
        ? (pctDiff > 0 ? '+$pctDiff% Ahead of Pace' : 'On Target Pace')
        : '-$pctDiff% Behind Expected Pace';

    final int daysRemaining = switch (timeframe) {
      DashboardTimeframe.today => 1,
      DashboardTimeframe.week => math.max(1, 7 - now.weekday + 1),
      DashboardTimeframe.month => math.max(1, 30 - now.day + 1),
      DashboardTimeframe.all => 30,
    };
    final int deficitMins = math.max(0, targetExpectedMins - trackedMins);
    final int dailyNeeded = (deficitMins / daysRemaining).ceil();

    final dynamicPacing = DynamicPacingBurnDownData(
      velocityLabel: velLabel,
      isAhead: isAhead,
      dailyNeededMinutes: dailyNeeded,
      paceDescription: isAhead
          ? 'Strong momentum across $prevPeriodLabel'
          : 'Need ${dailyNeeded ~/ 60}h ${dailyNeeded % 60}m/day to hit timeframe benchmark',
    );

    // 13. Focus Quality Score (Productivity Score: 0-100) (MAJ-08)
    // Formula: 0.4 * Continuity (deep focus %) + 0.3 * GoalProgress/Pacing + 0.3 * Rhythm Consistency
    final double continuityScore = flowStateQuality.deepFocusPercentage.isNaN
        ? 0.0
        : flowStateQuality.deepFocusPercentage.toDouble().clamp(0.0, 100.0);
    final double pacingScore = ringRatio.isNaN
        ? 0.0
        : (ringRatio * 100).clamp(0.0, 100.0);
    final double rhythmScore = gridStats.habitStrength.isNaN
        ? 0.0
        : gridStats.habitStrength.toDouble().clamp(0.0, 100.0);
    final double rawProductivity =
        (0.4 * continuityScore + 0.3 * pacingScore + 0.3 * rhythmScore);
    final int productivityScore = rawProductivity.isNaN
        ? 0
        : rawProductivity.round().clamp(0, 100);

    return ExecutiveDashboardData(
      timeframe: timeframe,
      totalTracked: totalTracked,
      totalMoments: totalMoments,
      paceText: paceText,
      paceIsPositive: paceIsPositive,
      activityRingRatio: ringRatio,
      timeSlotBias: timeSlotBias,
      dailyRhythm: dailyRhythm,
      focusBreakdown: focusBreakdown,
      gridStats: gridStats,
      recoveryBalance: recoveryBalance,
      flowStateQuality: flowStateQuality,
      restGapRecovery: restGapRecovery,
      dynamicPacing: dynamicPacing,
      productivityScore: productivityScore,
    );
  }

  static (List<Moment>, List<Moment>, String) _filterTimeframes(
    List<Moment> allEntries,
    DashboardTimeframe timeframe,
    DateTime now,
  ) {
    final todayStart = DateTime(now.year, now.month, now.day);
    final tomorrowStart = todayStart.add(const Duration(days: 1));
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));

    switch (timeframe) {
      case DashboardTimeframe.today:
        final todayKey = dateKey(now);
        final current = allEntries.where((e) {
          if (e.date == todayKey) return true;
          final dt = DateTime.fromMillisecondsSinceEpoch(e.timestamp);
          return !dt.isBefore(todayStart) && dt.isBefore(tomorrowStart);
        }).toList();
        final prev = allEntries.where((e) {
          final dt = DateTime.fromMillisecondsSinceEpoch(e.timestamp);
          return !dt.isBefore(yesterdayStart) && dt.isBefore(todayStart);
        }).toList();
        return (current, prev, 'yesterday');

      case DashboardTimeframe.week:
        // Calendar week aligned with tracked duration calculation
        final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
        final nextWeekStart = weekStart.add(const Duration(days: 7));
        final prevWeekStart = weekStart.subtract(const Duration(days: 7));
        final current = allEntries.where((e) {
          final dt = DateTime.fromMillisecondsSinceEpoch(e.timestamp);
          return !dt.isBefore(weekStart) && dt.isBefore(nextWeekStart);
        }).toList();
        final prev = allEntries.where((e) {
          final dt = DateTime.fromMillisecondsSinceEpoch(e.timestamp);
          return !dt.isBefore(prevWeekStart) && dt.isBefore(weekStart);
        }).toList();
        return (current, prev, 'last week');

      case DashboardTimeframe.month:
        // Calendar month aligned with tracked duration calculation
        final monthStart = DateTime(now.year, now.month, 1);
        final nextMonthStart = DateTime(now.year, now.month + 1, 1);
        final prevMonthStart = DateTime(now.year, now.month - 1, 1);
        final current = allEntries.where((e) {
          final dt = DateTime.fromMillisecondsSinceEpoch(e.timestamp);
          return !dt.isBefore(monthStart) && dt.isBefore(nextMonthStart);
        }).toList();
        final prev = allEntries.where((e) {
          final dt = DateTime.fromMillisecondsSinceEpoch(e.timestamp);
          return !dt.isBefore(prevMonthStart) && dt.isBefore(monthStart);
        }).toList();
        return (current, prev, 'last month');

      case DashboardTimeframe.all:
        // Exclude invalid future timestamps from all-time stats
        final validEntries = allEntries
            .where((e) => e.timestamp <= now.millisecondsSinceEpoch)
            .toList();
        return (validEntries, [], 'previous');
    }
  }

  static (String, bool) _computePace({
    required int currentCount,
    required int prevCount,
    required String periodLabel,
  }) {
    if (prevCount == 0) {
      if (currentCount > 0) {
        return ('Active tracking ($currentCount logs)', true);
      }
      return ('No activity yet', false);
    }
    final diff = currentCount - prevCount;
    final pct = ((diff / prevCount) * 100).round();
    if (pct > 0) {
      return ('+$pct% vs $periodLabel', true);
    } else if (pct < 0) {
      return ('$pct% vs $periodLabel', false);
    } else {
      return ('Same pace as $periodLabel', true);
    }
  }

  static double _computeRingRatio({
    required DashboardTimeframe timeframe,
    required int trackedMinutes,
    required int momentCount,
  }) {
    // Healthy expected target per timeframe
    final targetMinutes = switch (timeframe) {
      DashboardTimeframe.today => 240, // 4 hours
      DashboardTimeframe.week => 1200, // 20 hours
      DashboardTimeframe.month => 4800, // 80 hours
      DashboardTimeframe.all => 6000,
    };

    if (trackedMinutes > 0) {
      final ratio = trackedMinutes / targetMinutes;
      return ratio.clamp(0.05, 1.0);
    }
    // Fallback based on moment count
    final targetMoments = switch (timeframe) {
      DashboardTimeframe.today => 8,
      DashboardTimeframe.week => 40,
      DashboardTimeframe.month => 150,
      DashboardTimeframe.all => 200,
    };
    final countRatio = momentCount / targetMoments;
    return countRatio.clamp(0.0, 1.0);
  }

  static TimeSlotBiasData _computeTimeSlotBias(List<Moment> entries) {
    if (entries.isEmpty) {
      return const TimeSlotBiasData(
        headline: 'Log moments to reveal your productivity time slot rhythm.',
        peakSlotName: 'None',
        slots: [
          TimeSlotStat(
            name: 'Morning',
            rangeLabel: '6 AM – 12 PM',
            count: 0,
            percentage: 0,
            isPeak: false,
          ),
          TimeSlotStat(
            name: 'Afternoon',
            rangeLabel: '12 PM – 5 PM',
            count: 0,
            percentage: 0,
            isPeak: false,
          ),
          TimeSlotStat(
            name: 'Evening',
            rangeLabel: '5 PM – 10 PM',
            count: 0,
            percentage: 0,
            isPeak: false,
          ),
          TimeSlotStat(
            name: 'Night',
            rangeLabel: '10 PM – 6 AM',
            count: 0,
            percentage: 0,
            isPeak: false,
          ),
        ],
      );
    }

    int morning = 0;
    int afternoon = 0;
    int evening = 0;
    int night = 0;

    for (final e in entries) {
      final hour = DateTime.fromMillisecondsSinceEpoch(e.timestamp).hour;
      if (hour >= 6 && hour < 12) {
        morning++;
      } else if (hour >= 12 && hour < 17) {
        afternoon++;
      } else if (hour >= 17 && hour < 22) {
        evening++;
      } else {
        night++;
      }
    }

    final intervals = UniversalIntervalLedger.reconstructAndSlice(entries);
    final hasSessions = intervals.any((i) => i.isSession && i.durationMs > 0);
    final dist = UniversalIntervalLedger.computeTimeSlotBias(intervals);

    final total = entries.length;
    final mPct = hasSessions
        ? dist.morningPct
        : (morning / total * 100).round();
    final aPct = hasSessions
        ? dist.afternoonPct
        : (afternoon / total * 100).round();
    final ePct = hasSessions
        ? dist.eveningPct
        : (evening / total * 100).round();
    final nPct = hasSessions ? dist.nightPct : (night / total * 100).round();

    int maxCount = morning;
    String peak = 'Morning';
    if (afternoon > maxCount) {
      maxCount = afternoon;
      peak = 'Afternoon';
    }
    if (evening > maxCount) {
      maxCount = evening;
      peak = 'Evening';
    }
    if (night > maxCount) {
      maxCount = night;
      peak = 'Night';
    }

    if (hasSessions) {
      peak = dist.peakSlot;
    }

    final peakPct = hasSessions
        ? switch (peak) {
            'Morning' => dist.morningPct,
            'Afternoon' => dist.afternoonPct,
            'Evening' => dist.eveningPct,
            _ => dist.nightPct,
          }
        : (maxCount / total * 100).round();
    final peakRange = switch (peak) {
      'Morning' => '6 AM – 12 PM',
      'Afternoon' => '12 PM – 5 PM',
      'Evening' => '5 PM – 10 PM',
      _ => '10 PM – 6 AM',
    };

    final headline =
        'Peak Focus: $peak ($peakRange) accounts for $peakPct% of tracked activity';

    final slots = [
      TimeSlotStat(
        name: 'Morning',
        rangeLabel: '6 AM – 12 PM',
        count: morning,
        percentage: mPct,
        isPeak: peak == 'Morning',
      ),
      TimeSlotStat(
        name: 'Afternoon',
        rangeLabel: '12 PM – 5 PM',
        count: afternoon,
        percentage: aPct,
        isPeak: peak == 'Afternoon',
      ),
      TimeSlotStat(
        name: 'Evening',
        rangeLabel: '5 PM – 10 PM',
        count: evening,
        percentage: ePct,
        isPeak: peak == 'Evening',
      ),
      TimeSlotStat(
        name: 'Night',
        rangeLabel: '10 PM – 6 AM',
        count: night,
        percentage: nPct,
        isPeak: peak == 'Night',
      ),
    ];

    return TimeSlotBiasData(
      headline: headline,
      peakSlotName: peak,
      slots: slots,
    );
  }

  static DailyRhythmData _computeDailyRhythm(
    List<Moment> entries,
    DateTime now,
  ) {
    final Map<int, int> weekdayCount = {for (int i = 1; i <= 7; i++) i: 0};
    final Map<int, int> weekdayTrackedMs = {for (int i = 1; i <= 7; i++) i: 0};

    // Calculate over last 7 days
    for (int i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final k = dateKey(d);
      final dayEntries = entries.where((e) => e.date == k).toList();
      weekdayCount[d.weekday] = dayEntries.length;

      final sections = buildTimelineDaySections(dayEntries);
      int dayMs = 0;
      for (final s in sections) {
        dayMs += s.totalTrackedDuration.inMilliseconds;
      }
      weekdayTrackedMs[d.weekday] = dayMs;
    }

    final days = <DayRhythmStat>[];
    const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    for (int w = 1; w <= 7; w++) {
      days.add(
        DayRhythmStat(
          dayLabel: weekdayLabels[w - 1],
          trackedDuration: Duration(milliseconds: weekdayTrackedMs[w] ?? 0),
          count: weekdayCount[w] ?? 0,
          isToday: w == now.weekday,
        ),
      );
    }

    int weekdaysTotal = 0;
    for (int w = 1; w <= 5; w++) {
      weekdaysTotal += weekdayCount[w] ?? 0;
    }
    int weekendsTotal = (weekdayCount[6] ?? 0) + (weekdayCount[7] ?? 0);

    final double weekdayAvg = weekdaysTotal / 5.0;
    final double weekendAvg = weekendsTotal / 2.0;

    String compText = 'Balanced rhythm across weekdays and weekends.';
    if (weekdayAvg > weekendAvg && weekendAvg > 0) {
      final pct = (((weekdayAvg - weekendAvg) / weekendAvg) * 100).round();
      compText = 'Weekday vs Weekend: You log $pct% more on weekdays.';
    } else if (weekendAvg > weekdayAvg && weekdayAvg > 0) {
      final pct = (((weekendAvg - weekdayAvg) / weekdayAvg) * 100).round();
      compText = 'Weekday vs Weekend: You log $pct% more on weekends.';
    }

    return DailyRhythmData(days: days, comparisonText: compText);
  }

  static FocusBreakdownData _computeFocusBreakdown(
    List<Moment> entries,
    Palette p,
  ) {
    final Map<String, int> catMs = {};
    final Map<String, int> catCounts = {};

    final sections = buildTimelineDaySections(entries);

    // Group session durations by note tags
    for (final sec in sections) {
      for (final it in sec.items) {
        if (it is TimelineSessionItem) {
          final cat = _extractCategory(it.note);
          catMs[cat] = (catMs[cat] ?? 0) + it.duration.inMilliseconds;
          catCounts[cat] = (catCounts[cat] ?? 0) + 1;
        } else if (it is TimelineSingleItem) {
          final cat = _extractCategory(it.moment.note);
          catCounts[cat] = (catCounts[cat] ?? 0) + 1;
          // Standalone singles are instantaneous moments (0 tracked duration)
          catMs[cat] = catMs[cat] ?? 0;
        }
      }
    }

    if (catMs.isEmpty) {
      return const FocusBreakdownData(categories: []);
    }

    final totalMs = catMs.values.fold<int>(0, (a, b) => a + b);
    final totalCount = catCounts.values.fold<int>(0, (a, b) => a + b);
    final sortedKeys = catMs.keys.toList()
      ..sort((a, b) {
        if (totalMs > 0) {
          final cmp = (catMs[b] ?? 0).compareTo(catMs[a] ?? 0);
          if (cmp != 0) return cmp;
        }
        return (catCounts[b] ?? 0).compareTo(catCounts[a] ?? 0);
      });

    final colors = [
      p.accent,
      p.green,
      p.orange,
      const Color(0xFF00E5FF),
      p.red,
      const Color(0xFF9C27B0),
    ];

    final result = <FocusCategoryStat>[];
    for (int i = 0; i < sortedKeys.length; i++) {
      final cat = sortedKeys[i];
      final ms = catMs[cat] ?? 0;
      final cnt = catCounts[cat] ?? 0;
      final pct = totalMs > 0
          ? ((ms / totalMs) * 100).round()
          : (totalCount > 0 ? ((cnt / totalCount) * 100).round() : 0);
      result.add(
        FocusCategoryStat(
          name: cat,
          color: colors[i % colors.length],
          duration: Duration(milliseconds: ms),
          percentage: pct,
          count: cnt,
        ),
      );
    }

    return FocusBreakdownData(categories: result);
  }

  static String _extractCategory(String note) {
    final lower = note.toLowerCase().trim();
    if (lower.isEmpty) return 'Untagged Singles';

    final tagMatch = RegExp(r'#(\w+)').firstMatch(lower);
    if (tagMatch != null) {
      final tag = tagMatch.group(1)!;
      return '#$tag';
    }

    if (lower.contains('work') ||
        lower.contains('code') ||
        lower.contains('deploy') ||
        lower.contains('backend') ||
        lower.contains('frontend')) {
      return 'Deep Work';
    }
    if (lower.contains('study') ||
        lower.contains('read') ||
        lower.contains('book') ||
        lower.contains('chapter')) {
      return 'Study / Reading';
    }
    if (lower.contains('gym') ||
        lower.contains('run') ||
        lower.contains('water') ||
        lower.contains('health') ||
        lower.contains('walk')) {
      return 'Health / Exercise';
    }
    if (lower.contains('call') ||
        lower.contains('meet') ||
        lower.contains('client') ||
        lower.contains('sync')) {
      return 'Meetings / Calls';
    }

    return 'Quick Notes';
  }

  static ActivityGridStats _computeGridStats(
    List<Moment> entries,
    DateTime now,
  ) {
    final Map<String, int> intensities = {};
    for (final e in entries) {
      intensities[e.date] = (intensities[e.date] ?? 0) + 1;
    }

    int activeCount = 0;
    const totalDays = 90;
    for (int i = 0; i < totalDays; i++) {
      final d = now.subtract(Duration(days: i));
      final k = dateKey(d);
      if ((intensities[k] ?? 0) > 0) {
        activeCount++;
      }
    }

    // Streaks
    int longest = 0;
    int current = 0;
    int running = 0;

    // Check today or yesterday for current streak
    final todayKey = dateKey(now);
    final yesterdayKey = dateKey(now.subtract(const Duration(days: 1)));
    bool hasRecent =
        (intensities[todayKey] ?? 0) > 0 ||
        (intensities[yesterdayKey] ?? 0) > 0;

    // Check day by day backwards
    if (hasRecent) {
      int checkDay = (intensities[todayKey] ?? 0) > 0 ? 0 : 1;
      while (true) {
        final d = now.subtract(Duration(days: checkDay));
        final k = dateKey(d);
        if ((intensities[k] ?? 0) > 0) {
          current++;
          checkDay++;
        } else {
          break;
        }
      }
    }

    // Longest streak in past 90 days
    for (int i = totalDays - 1; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final k = dateKey(d);
      if ((intensities[k] ?? 0) > 0) {
        running++;
        if (running > longest) longest = running;
      } else {
        running = 0;
      }
    }

    // Exponential Half-life Habit Strength (12-day half-life decay model)
    double weightedActiveSum = 0.0;
    double totalWeightSum = 0.0;
    const double halfLifeDays = 12.0;

    for (int i = 0; i < totalDays; i++) {
      final d = now.subtract(Duration(days: i));
      final k = dateKey(d);
      final weight = math.pow(0.5, i / halfLifeDays).toDouble();
      totalWeightSum += weight;
      if ((intensities[k] ?? 0) > 0) {
        weightedActiveSum += weight;
      }
    }

    final int habitStrength = totalWeightSum > 0
        ? ((weightedActiveSum / totalWeightSum) * 100).round().clamp(0, 100)
        : 0;

    return ActivityGridStats(
      longestStreak: longest,
      currentStreak: current,
      habitStrength: habitStrength,
      activeDaysCount: activeCount,
      totalDaysCount: totalDays,
      dayIntensities: intensities,
    );
  }
}
