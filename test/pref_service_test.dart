import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/constants/pref_keys.dart';
import 'package:notekar/services/pref_migrator.dart';
import 'package:notekar/services/pref_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    PrefService.resetForTesting();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  tearDown(() {
    PrefService.resetForTesting();
  });

  group('PrefService lifecycle', () {
    test('throws StateError when accessed before initialization', () {
      expect(PrefService.instance.isInitialized, isFalse);
      expect(() => PrefService.instance.raw, throwsStateError);
      expect(() => PrefService.instance.getString('any'), throwsStateError);
    });

    test('singleton identity is preserved', () {
      expect(identical(PrefService.instance, PrefService()), isTrue);
    });

    test('init() initializes once and is idempotent', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefKeys.theme: 'amoled',
      });

      final first = await PrefService.init();
      expect(first.isInitialized, isTrue);
      expect(first.getString(PrefKeys.theme), 'amoled');

      // Calling init() again returns the same initialized singleton.
      final second = await PrefService.init();
      expect(identical(first, second), isTrue);
      expect(second.getString(PrefKeys.theme), 'amoled');
    });

    test('setInstanceForTesting() binds provided SharedPreferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefKeys.mode: 'single',
      });
      final sp = await SharedPreferences.getInstance();

      PrefService.setInstanceForTesting(sp);

      expect(PrefService.instance.isInitialized, isTrue);
      expect(PrefService.instance.getString(PrefKeys.mode), 'single');

      PrefService.resetForTesting();
      expect(PrefService.instance.isInitialized, isFalse);
    });
  });

  group('PrefService typed getters and setters', () {
    late PrefService prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final sp = await SharedPreferences.getInstance();
      PrefService.setInstanceForTesting(sp);
      prefs = PrefService.instance;
    });

    test('reads and writes String values', () async {
      expect(prefs.getString('str_key'), isNull);
      expect(prefs.getStringOr('str_key', 'fallback'), 'fallback');

      await prefs.setString('str_key', 'notekar');
      expect(prefs.getString('str_key'), 'notekar');
      expect(prefs.getStringOr('str_key', 'fallback'), 'notekar');
    });

    test('reads and writes bool values', () async {
      expect(prefs.getBool('bool_key'), isNull);
      expect(prefs.getBoolOr('bool_key'), isFalse);
      expect(prefs.getBoolOr('bool_key', defaultValue: true), isTrue);

      await prefs.setBool('bool_key', true);
      expect(prefs.getBool('bool_key'), isTrue);
      expect(prefs.getBoolOr('bool_key'), isTrue);
    });

    test('reads and writes int values', () async {
      expect(prefs.getInt('int_key'), isNull);
      expect(prefs.getIntOr('int_key', defaultValue: 42), 42);

      await prefs.setInt('int_key', 108);
      expect(prefs.getInt('int_key'), 108);
      expect(prefs.getIntOr('int_key', defaultValue: 42), 108);
    });

    test('reads and writes double values', () async {
      expect(prefs.getDouble('dbl_key'), isNull);
      expect(prefs.getDoubleOr('dbl_key', defaultValue: 1.5), 1.5);

      await prefs.setDouble('dbl_key', 3.14);
      expect(prefs.getDouble('dbl_key'), 3.14);
      expect(prefs.getDoubleOr('dbl_key', defaultValue: 1.5), 3.14);
    });

    test('reads and writes List<String> values', () async {
      expect(prefs.getStringList('list_key'), isNull);
      expect(prefs.getStringListOr('list_key', <String>['a']), <String>['a']);

      await prefs.setStringList('list_key', <String>['focus', 'deep-work']);
      expect(prefs.getStringList('list_key'), <String>['focus', 'deep-work']);
      expect(prefs.getStringListOr('list_key', <String>['a']), <String>[
        'focus',
        'deep-work',
      ]);
    });

    test('containsKey, getKeys, remove, and clear work as expected', () async {
      await prefs.setString('k1', 'v1');
      await prefs.setInt('k2', 2);

      expect(prefs.containsKey('k1'), isTrue);
      expect(prefs.getKeys(), containsAll(<String>['k1', 'k2']));

      await prefs.remove('k1');
      expect(prefs.containsKey('k1'), isFalse);
      expect(prefs.containsKey('k2'), isTrue);

      await prefs.clear();
      expect(prefs.getKeys(), isEmpty);
    });
  });

  group('PrefMigrator', () {
    test('migrateDefaults copies legacy keys to canonical PrefKeys', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefKeys.legacyMode: 'countdown',
        PrefKeys.legacyAdaptiveColor: true,
        'theme': 'light',
        'accent_color': 'emerald',
      });
      final sp = await SharedPreferences.getInstance();
      PrefService.setInstanceForTesting(sp);
      final prefs = PrefService.instance;

      final result = await PrefMigrator.migrateDefaults(prefs);

      expect(result.alreadyCompleted, isFalse);
      expect(result.migratedCount, 4);
      expect(prefs.getString(PrefKeys.mode), 'countdown');
      expect(prefs.getBool(PrefKeys.adaptiveColor), isTrue);
      expect(prefs.getString(PrefKeys.theme), 'light');
      expect(prefs.getString(PrefKeys.accentColor), 'emerald');
      expect(prefs.getBool(PrefMigrator.defaultMigrationFlag), isTrue);
      // Legacy keys preserved by default.
      expect(prefs.containsKey(PrefKeys.legacyMode), isTrue);
    });

    test('migrateDefaults is idempotent on subsequent calls', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefKeys.legacyMode: 'stopwatch',
        'theme': 'dark',
      });
      final sp = await SharedPreferences.getInstance();
      PrefService.setInstanceForTesting(sp);
      final prefs = PrefService.instance;

      final first = await PrefMigrator.migrateDefaults(prefs);
      expect(first.migratedCount, 2);

      // User updates canonical key after migration.
      await prefs.setString(PrefKeys.theme, 'amoled');

      final second = await PrefMigrator.migrateDefaults(prefs);
      expect(second.alreadyCompleted, isTrue);
      expect(second.migratedCount, 0);
      expect(prefs.getString(PrefKeys.theme), 'amoled');

      // Even with force: true, existing canonical keys are never clobbered.
      final forced = await PrefMigrator.migrateDefaults(prefs, force: true);
      expect(forced.alreadyCompleted, isFalse);
      expect(forced.migratedCount, 0);
      expect(prefs.getString(PrefKeys.theme), 'amoled');
    });

    test(
      'migrateKeys preserves all supported SharedPreferences types',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'old_bool': true,
          'old_int': 99,
          'old_double': 2.718,
          'old_string': 'hello',
          'old_list': <String>['x', 'y'],
        });
        final sp = await SharedPreferences.getInstance();
        PrefService.setInstanceForTesting(sp);
        final prefs = PrefService.instance;

        final result =
            await PrefMigrator.migrateKeys(prefs, const <PrefMigrationRule>[
              PrefMigrationRule(legacyKey: 'old_bool', newKey: 'new_bool'),
              PrefMigrationRule(legacyKey: 'old_int', newKey: 'new_int'),
              PrefMigrationRule(legacyKey: 'old_double', newKey: 'new_double'),
              PrefMigrationRule(legacyKey: 'old_string', newKey: 'new_string'),
              PrefMigrationRule(legacyKey: 'old_list', newKey: 'new_list'),
            ]);

        expect(result.migratedCount, 5);
        expect(prefs.getBool('new_bool'), isTrue);
        expect(prefs.getInt('new_int'), 99);
        expect(prefs.getDouble('new_double'), 2.718);
        expect(prefs.getString('new_string'), 'hello');
        expect(prefs.getStringList('new_list'), <String>['x', 'y']);
      },
    );

    test(
      'migrateKeys respects removeLegacy and skips self/missing rules',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'legacy_a': 'val_a',
          'legacy_b': 'old_b',
          'new_b': 'existing_b',
          'same_key': 'keep_me',
        });
        final sp = await SharedPreferences.getInstance();
        PrefService.setInstanceForTesting(sp);
        final prefs = PrefService.instance;

        final result =
            await PrefMigrator.migrateKeys(prefs, const <PrefMigrationRule>[
              PrefMigrationRule(
                legacyKey: 'legacy_a',
                newKey: 'new_a',
                removeLegacy: true,
              ),
              PrefMigrationRule(
                legacyKey: 'legacy_b',
                newKey: 'new_b',
                removeLegacy: true,
              ),
              PrefMigrationRule(
                legacyKey: 'missing_legacy',
                newKey: 'new_missing',
              ),
              PrefMigrationRule(
                legacyKey: 'same_key',
                newKey: 'same_key',
                removeLegacy: true,
              ),
            ]);

        expect(result.migratedKeys, <String>['new_a']);
        expect(prefs.getString('new_a'), 'val_a');
        expect(prefs.containsKey('legacy_a'), isFalse);

        // new_b kept its existing value; legacy_b removed due to removeLegacy.
        expect(prefs.getString('new_b'), 'existing_b');
        expect(prefs.containsKey('legacy_b'), isFalse);

        // Self-mapping is a safe no-op.
        expect(prefs.getString('same_key'), 'keep_me');
        expect(prefs.containsKey('new_missing'), isFalse);
      },
    );
  });
}
