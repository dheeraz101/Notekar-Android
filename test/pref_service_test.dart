import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/constants/pref_keys.dart';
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
}
