import 'package:notekar/models/history_timeline_models.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/services/checkpoint_service.dart';
import 'package:notekar/services/search_index_service.dart';
import 'package:notekar/utils/app_utils.dart';

/// Predefined Natural Language Smart Filter types.
enum SmartFilterType { thisWeek, deepworkOver2h, moodFocused, checkpointsDone }

/// Metadata definition for each Apple HIG Natural Language Search Chip.
class SmartChipDefinition {
  final SmartFilterType type;
  final String label;
  final String queryRule;
  final String description;

  const SmartChipDefinition({
    required this.type,
    required this.label,
    required this.queryRule,
    required this.description,
  });
}

const List<SmartChipDefinition> kSmartSearchChips = [
  SmartChipDefinition(
    type: SmartFilterType.thisWeek,
    label: 'this week',
    queryRule: 'this week',
    description: 'Moments logged in the past 7 days',
  ),
  SmartChipDefinition(
    type: SmartFilterType.deepworkOver2h,
    label: '#deepwork >2h',
    queryRule: '#deepwork >2h',
    description: 'Deep work sessions lasting longer than 2 hours',
  ),
  SmartChipDefinition(
    type: SmartFilterType.moodFocused,
    label: 'mood:focused',
    queryRule: 'mood:focused',
    description: 'Notes tagged with focus state or flow mood',
  ),
  SmartChipDefinition(
    type: SmartFilterType.checkpointsDone,
    label: 'checkpoints:done',
    queryRule: 'checkpoints:done',
    description: 'Habit checkpoints completed and recorded',
  ),
];

/// Rule-based parser and filtering engine for Natural Language Search Chips.
class SmartSearchFilter {
  final Set<SmartFilterType> activeFilters;

  const SmartSearchFilter({this.activeFilters = const {}});

  bool get isEmpty => activeFilters.isEmpty;
  bool get isNotEmpty => activeFilters.isNotEmpty;

  bool isFilterActive(SmartFilterType type) => activeFilters.contains(type);

  SmartSearchFilter toggle(SmartFilterType type) {
    final updated = Set<SmartFilterType>.from(activeFilters);
    if (updated.contains(type)) {
      updated.remove(type);
    } else {
      updated.add(type);
    }
    return SmartSearchFilter(activeFilters: updated);
  }

  /// Parses a natural language search query string, extracting rule chips and returning
  /// clean remaining keywords.
  static ({SmartSearchFilter filter, String cleanQuery}) parseQuery(
    String rawQuery,
  ) {
    var text = rawQuery.trim();
    final filters = <SmartFilterType>{};

    // 1. "this week"
    final thisWeekRegex = RegExp(r'\bthis\s+week\b', caseSensitive: false);
    if (thisWeekRegex.hasMatch(text)) {
      filters.add(SmartFilterType.thisWeek);
      text = text.replaceAll(thisWeekRegex, '').trim();
    }

    // 2. "#deepwork >2h" or "#deepwork > 2h" or "#deepwork >2 hours"
    final deepworkRegex = RegExp(
      r'#?deepwork\s*>\s*2\s*h(ours)?\b',
      caseSensitive: false,
    );
    if (deepworkRegex.hasMatch(text)) {
      filters.add(SmartFilterType.deepworkOver2h);
      text = text.replaceAll(deepworkRegex, '').trim();
    }

    // 3. "mood:focused" or "mood: focused"
    final moodRegex = RegExp(r'\bmood:\s*focused\b', caseSensitive: false);
    if (moodRegex.hasMatch(text)) {
      filters.add(SmartFilterType.moodFocused);
      text = text.replaceAll(moodRegex, '').trim();
    }

    // 4. "checkpoints:done" or "checkpoint:done"
    final checkpointRegex = RegExp(
      r'\bcheckpoints?:\s*done\b',
      caseSensitive: false,
    );
    if (checkpointRegex.hasMatch(text)) {
      filters.add(SmartFilterType.checkpointsDone);
      text = text.replaceAll(checkpointRegex, '').trim();
    }

    // Clean multiple spaces
    text = text.replaceAll(RegExp(r'\s{2,}'), ' ').trim();

    return (
      filter: SmartSearchFilter(activeFilters: filters),
      cleanQuery: text,
    );
  }

  /// Applies active rule filters over a collection of moments.
  List<Moment> apply({
    required List<Moment> moments,
    Map<int, dynamic>? sessionLookup,
    DateTime? referenceNow,
  }) {
    if (activeFilters.isEmpty) return moments;

    final now = referenceNow ?? DateTime.now();
    final sevenDaysAgo = now
        .subtract(const Duration(days: 7))
        .millisecondsSinceEpoch;

    Map<int, dynamic>? effectiveSessionLookup = sessionLookup;
    if (effectiveSessionLookup == null &&
        (activeFilters.contains(SmartFilterType.deepworkOver2h) ||
            activeFilters.contains(SmartFilterType.checkpointsDone))) {
      final lookup = <int, dynamic>{};
      final daySections = buildTimelineDaySections(moments);
      for (final sec in daySections) {
        for (final item in sec.items) {
          if (item is TimelineSessionItem) {
            lookup[item.inMoment.id] = item;
            if (item.outMoment != null) {
              lookup[item.outMoment!.id] = item;
            }
          }
        }
      }
      effectiveSessionLookup = lookup;
    }

    return moments.where((m) {
      // 1. this week rule
      if (activeFilters.contains(SmartFilterType.thisWeek)) {
        if (m.timestamp < sevenDaysAgo) {
          return false;
        }
      }

      // 2. #deepwork >2h rule
      if (activeFilters.contains(SmartFilterType.deepworkOver2h)) {
        final lowerNote = m.note.toLowerCase();
        final lowerTags = m.tags.map((t) => t.toLowerCase()).toList();
        final hasDeepworkTag =
            lowerTags.contains('deepwork') ||
            lowerTags.contains('#deepwork') ||
            lowerNote.contains('#deepwork') ||
            lowerNote.contains('deepwork');
        if (!hasDeepworkTag) return false;

        // Check if duration exceeds 2 hours
        var durationMs = 0;
        if (effectiveSessionLookup != null &&
            effectiveSessionLookup.containsKey(m.id)) {
          final item = effectiveSessionLookup[m.id];
          if (item is TimelineSessionItem) {
            if (item.outMoment == null) {
              return false; // Unfinished / ongoing session without outMoment is not a completed deepwork >2h session
            }
            durationMs = item.outMoment!.timestamp - item.inMoment.timestamp;
          }
        }
        // Also support note annotations like (2h 15m), >2h, or manual duration in note
        final manual2hMatch =
            lowerNote.contains('>2h') ||
            lowerNote.contains('> 2h') ||
            lowerNote.contains('2h') ||
            lowerNote.contains('3h') ||
            lowerNote.contains('4h') ||
            lowerNote.contains('5h');

        final isOver2h =
            durationMs > (2 * 60 * 60 * 1000) ||
            (manual2hMatch && durationMs == 0);
        if (!isOver2h) return false;
      }

      // 3. mood:focused rule
      if (activeFilters.contains(SmartFilterType.moodFocused)) {
        final lowerNote = m.note.toLowerCase();
        final lowerTags = m.tags.map((t) => t.toLowerCase()).toList();
        final isFocused =
            lowerTags.contains('mood:focused') ||
            lowerTags.contains('focused') ||
            lowerNote.contains('mood:focused') ||
            lowerNote.contains('mood: focused') ||
            lowerNote.contains('#focused') ||
            lowerNote.contains('focused');
        if (!isFocused) return false;
      }

      // 4. checkpoints:done rule
      if (activeFilters.contains(SmartFilterType.checkpointsDone)) {
        final isCheckpoint =
            CheckpointService.instance.isCheckpointMoment(m) ||
            m.tags.any((t) => t.startsWith('checkpoint'));
        if (!isCheckpoint) return false;

        // Checkpoint completion: either single moment with checkpoint tag, or paired session
        // where out moment exists, or note marked done
        if (m.type == 'in') {
          // If effectiveSessionLookup exists, ensure outMoment is present
          if (effectiveSessionLookup != null &&
              effectiveSessionLookup.containsKey(m.id)) {
            final item = effectiveSessionLookup[m.id];
            if (item is TimelineSessionItem && item.outMoment == null) {
              return false; // Active ongoing session is not yet completed
            }
          }
        }
      }

      return true;
    }).toList();
  }
}

/// Canonical Find query model unifying text, smart chips, type/mode, date,
/// category, and tag filters.
class CanonicalFindQuery {
  const CanonicalFindQuery({
    this.rawQuery = '',
    this.smartFilter = const SmartSearchFilter(),
    this.typeFilter = 'all',
    this.mode,
    this.dateKey,
    this.category,
    this.tag,
  });

  final String rawQuery;
  final SmartSearchFilter smartFilter;

  /// One of: 'all', 'today', 'week', 'date', 'sessions', 'single', 'notes', 'media'.
  final String typeFilter;

  /// Optional mode filter: 'single', 'two-way', or null.
  final String? mode;

  /// Optional yyyy-MM-dd date key when [typeFilter] == 'date' or explicit date filtering.
  final String? dateKey;

  /// Optional category filter.
  final String? category;

  /// Optional hashtag filter (with or without '#').
  final String? tag;
}

/// Canonical Find execution engine unifying [SearchIndexService] and [SmartSearchFilter].
class CanonicalFindEngine {
  const CanonicalFindEngine._();

  static List<Moment> execute({
    required List<Moment> allMoments,
    required CanonicalFindQuery query,
    Map<int, dynamic>? sessionLookup,
    DateTime? referenceNow,
  }) {
    final now = referenceNow ?? DateTime.now();
    final parsed = SmartSearchFilter.parseQuery(query.rawQuery);
    final combinedFilter = SmartSearchFilter(
      activeFilters: {
        ...query.smartFilter.activeFilters,
        ...parsed.filter.activeFilters,
      },
    );

    var list = SearchIndexService.instance.search(
      allMoments: allMoments,
      query: parsed.cleanQuery,
      mode: query.mode,
      category: query.category,
      hashtag: query.tag,
      sessionLookup: sessionLookup,
    );

    list = combinedFilter.apply(
      moments: list,
      sessionLookup: sessionLookup,
      referenceNow: now,
    );

    final effectiveDateKey = query.dateKey;
    if (query.typeFilter == 'today') {
      final today = dateKey(now);
      list = list.where((m) => m.date == today).toList();
    } else if (query.typeFilter == 'week') {
      final today = dateKey(now);
      final weekAgo = now.subtract(const Duration(days: 7));
      list = list.where((m) {
        return m.date == today ||
            DateTime.fromMillisecondsSinceEpoch(m.timestamp).isAfter(weekAgo);
      }).toList();
    } else if (query.typeFilter == 'date' && effectiveDateKey != null) {
      list = list.where((m) => m.date == effectiveDateKey).toList();
    } else if (query.typeFilter == 'sessions') {
      list = list.where((m) => m.type == 'in' || m.type == 'out').toList();
    } else if (query.typeFilter == 'single') {
      list = list.where((m) => m.type == 'single').toList();
    } else if (query.typeFilter == 'notes') {
      list = list.where((m) => m.note.trim().isNotEmpty).toList();
    } else if (query.typeFilter == 'media') {
      list = list.where((m) {
        final hasImg = m.imagePath != null && m.imagePath!.isNotEmpty;
        final hasVoice = m.voicePaths.isNotEmpty;
        return hasImg || hasVoice;
      }).toList();
    }

    if (effectiveDateKey != null) {
      list = list.where((m) => m.date == effectiveDateKey).toList();
    }

    return list;
  }
}

/// Opt-in query history for Canonical Find. Disabled (off) by default.
class FindQueryHistory {
  FindQueryHistory({this.maxEntries = 20});

  final int maxEntries;
  bool _enabled = false;
  final List<String> _entries = [];

  bool get enabled => _enabled;
  List<String> get entries => List.unmodifiable(_entries);

  void setEnabled(bool value) {
    _enabled = value;
  }

  void record(String query) {
    if (!_enabled) return;
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _entries.remove(trimmed);
    _entries.insert(0, trimmed);
    if (_entries.length > maxEntries) {
      _entries.removeRange(maxEntries, _entries.length);
    }
  }

  void clear() {
    _entries.clear();
  }
}
