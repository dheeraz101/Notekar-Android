import 'package:notekar/constants/pref_keys.dart';
import 'package:notekar/services/pref_service.dart';

/// Describes a single legacy-to-current preference key migration.
class PrefMigrationRule {
  /// Creates a migration rule mapping [legacyKey] to [newKey].
  ///
  /// When [removeLegacy] is `true`, [legacyKey] is deleted after a successful
  /// migration (or when [newKey] already exists). Defaults to `false` so
  /// existing readers remain unaffected during gradual rollouts.
  const PrefMigrationRule({
    required this.legacyKey,
    required this.newKey,
    this.removeLegacy = false,
  });

  /// The old preference key to read from.
  final String legacyKey;

  /// The canonical preference key in [PrefKeys] to migrate into.
  final String newKey;

  /// Whether to remove [legacyKey] once [newKey] is populated.
  final bool removeLegacy;
}

/// Summary of a [PrefMigrator] execution.
class PrefMigrationResult {
  /// Creates a [PrefMigrationResult].
  const PrefMigrationResult({
    required this.migratedKeys,
    required this.skippedKeys,
    this.alreadyCompleted = false,
  });

  /// Canonical keys that received a value from a legacy key.
  final List<String> migratedKeys;

  /// Canonical keys that were skipped (either already populated or legacy absent).
  final List<String> skippedKeys;

  /// Whether the migration was short-circuited by a completion marker flag.
  final bool alreadyCompleted;

  /// Number of keys migrated in this run.
  int get migratedCount => migratedKeys.length;
}

/// Idempotent preference key migrator for NoteKar.
///
/// Copies values from legacy keys into canonical [PrefKeys] entries while
/// preserving runtime types (`bool`, `int`, `double`, `String`, `List<String>`)
/// and never overwriting an already-populated canonical key.
class PrefMigrator {
  PrefMigrator._();

  /// Marker key indicating that [defaultRules] have already been applied.
  static const String defaultMigrationFlag = 'notekar.pref_migrator_v1';

  /// Built-in NoteKar legacy-to-canonical key migrations.
  static const List<PrefMigrationRule> defaultRules = <PrefMigrationRule>[
    PrefMigrationRule(legacyKey: PrefKeys.legacyMode, newKey: PrefKeys.mode),
    PrefMigrationRule(
      legacyKey: PrefKeys.legacyAdaptiveColor,
      newKey: PrefKeys.adaptiveColor,
    ),
    PrefMigrationRule(legacyKey: 'theme', newKey: PrefKeys.theme),
    PrefMigrationRule(legacyKey: 'accent_color', newKey: PrefKeys.accentColor),
  ];

  /// Runs [defaultRules] idempotently using [prefs].
  ///
  /// Checks [defaultMigrationFlag] first so repeated launches are a no-op
  /// unless [force] is `true`.
  static Future<PrefMigrationResult> migrateDefaults(
    PrefService prefs, {
    bool force = false,
  }) async {
    if (!force && prefs.getBool(defaultMigrationFlag) == true) {
      return const PrefMigrationResult(
        migratedKeys: <String>[],
        skippedKeys: <String>[],
        alreadyCompleted: true,
      );
    }

    final result = await migrateKeys(prefs, defaultRules);
    await prefs.setBool(defaultMigrationFlag, true);
    return result;
  }

  /// Applies [rules] idempotently against [prefs].
  ///
  /// For each rule:
  /// - If [PrefMigrationRule.legacyKey] == [PrefMigrationRule.newKey], it is
  ///   skipped.
  /// - If `newKey` already exists in [prefs], it is never overwritten.
  /// - Otherwise, if `legacyKey` exists, its value is copied to `newKey` with
  ///   its exact runtime type preserved.
  static Future<PrefMigrationResult> migrateKeys(
    PrefService prefs,
    List<PrefMigrationRule> rules,
  ) async {
    final migrated = <String>[];
    final skipped = <String>[];

    for (final rule in rules) {
      if (rule.legacyKey == rule.newKey) {
        skipped.add(rule.newKey);
        continue;
      }

      final hasNew = prefs.containsKey(rule.newKey);
      final hasLegacy = prefs.containsKey(rule.legacyKey);

      if (hasNew) {
        if (rule.removeLegacy && hasLegacy) {
          await prefs.remove(rule.legacyKey);
        }
        skipped.add(rule.newKey);
        continue;
      }

      if (!hasLegacy) {
        skipped.add(rule.newKey);
        continue;
      }

      final copied = await _copyTypedValue(prefs, rule.legacyKey, rule.newKey);
      if (copied) {
        if (rule.removeLegacy) {
          await prefs.remove(rule.legacyKey);
        }
        migrated.add(rule.newKey);
      } else {
        skipped.add(rule.newKey);
      }
    }

    return PrefMigrationResult(
      migratedKeys: List<String>.unmodifiable(migrated),
      skippedKeys: List<String>.unmodifiable(skipped),
    );
  }

  static Future<bool> _copyTypedValue(
    PrefService prefs,
    String fromKey,
    String toKey,
  ) async {
    final value = prefs.getValue(fromKey);
    if (value == null) return false;

    if (value is bool) {
      return prefs.setBool(toKey, value);
    }
    if (value is int) {
      return prefs.setInt(toKey, value);
    }
    if (value is double) {
      return prefs.setDouble(toKey, value);
    }
    if (value is String) {
      return prefs.setString(toKey, value);
    }
    if (value is List) {
      final stringList = prefs.getStringList(fromKey);
      if (stringList != null) {
        return prefs.setStringList(toKey, stringList);
      }
      return prefs.setStringList(
        toKey,
        value.whereType<String>().toList(growable: false),
      );
    }

    return false;
  }
}
