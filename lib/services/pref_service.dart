import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized singleton wrapper around [SharedPreferences].
///
/// Ensures [SharedPreferences.getInstance] is only invoked once during app
/// initialization and provides a clean, testable API for typed preference
/// reads and writes across NoteKar.
class PrefService {
  PrefService._();

  /// The shared singleton instance of [PrefService].
  static final PrefService instance = PrefService._();

  /// Returns the singleton [PrefService] instance.
  factory PrefService() => instance;

  static SharedPreferences? _prefs;

  /// Whether the underlying [SharedPreferences] instance has been initialized.
  bool get isInitialized => _prefs != null;

  /// Initializes [PrefService] if it has not already been initialized.
  ///
  /// Passing [instance] allows callers with a preloaded [SharedPreferences]
  /// reference to bind it synchronously without a redundant platform call.
  static Future<PrefService> init({SharedPreferences? instance}) async {
    if (instance != null) {
      _prefs = instance;
      return PrefService.instance;
    }
    _prefs ??= await SharedPreferences.getInstance();
    return PrefService.instance;
  }

  /// Injects a mock or in-memory [SharedPreferences] instance for unit tests.
  @visibleForTesting
  static void setInstanceForTesting(SharedPreferences prefs) {
    _prefs = prefs;
  }

  /// Clears the cached [SharedPreferences] instance for test isolation.
  @visibleForTesting
  static void resetForTesting() {
    _prefs = null;
  }

  /// Returns the underlying [SharedPreferences] instance.
  ///
  /// Throws a [StateError] if [init] or [setInstanceForTesting] has not been
  /// called yet.
  SharedPreferences get raw {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError(
        'PrefService has not been initialized. '
        'Call PrefService.init() before accessing preferences.',
      );
    }
    return prefs;
  }

  // ---------------------------------------------------------------------------
  // Typed Getters
  // ---------------------------------------------------------------------------

  /// Reads a raw preference value of any supported [SharedPreferences] type.
  Object? getValue(String key) => raw.get(key);

  /// Reads a [String] value for [key], or `null` if absent.
  String? getString(String key) => raw.getString(key);

  /// Reads a [String] value for [key], returning [defaultValue] if absent.
  String getStringOr(String key, String defaultValue) =>
      raw.getString(key) ?? defaultValue;

  /// Reads a [bool] value for [key], or `null` if absent.
  bool? getBool(String key) => raw.getBool(key);

  /// Reads a [bool] value for [key], returning [defaultValue] if absent.
  bool getBoolOr(String key, {bool defaultValue = false}) =>
      raw.getBool(key) ?? defaultValue;

  /// Reads an [int] value for [key], or `null` if absent.
  int? getInt(String key) => raw.getInt(key);

  /// Reads an [int] value for [key], returning [defaultValue] if absent.
  int getIntOr(String key, {int defaultValue = 0}) =>
      raw.getInt(key) ?? defaultValue;

  /// Reads a [double] value for [key], or `null` if absent.
  double? getDouble(String key) => raw.getDouble(key);

  /// Reads a [double] value for [key], returning [defaultValue] if absent.
  double getDoubleOr(String key, {double defaultValue = 0.0}) =>
      raw.getDouble(key) ?? defaultValue;

  /// Reads a `List<String>` value for [key], or `null` if absent.
  List<String>? getStringList(String key) => raw.getStringList(key);

  /// Reads a `List<String>` value for [key], returning [defaultValue] if absent.
  List<String> getStringListOr(String key, List<String> defaultValue) =>
      raw.getStringList(key) ?? defaultValue;

  // ---------------------------------------------------------------------------
  // Typed Setters
  // ---------------------------------------------------------------------------

  /// Persists a [String] [value] under [key].
  Future<bool> setString(String key, String value) => raw.setString(key, value);

  /// Persists a [bool] [value] under [key].
  Future<bool> setBool(String key, bool value) => raw.setBool(key, value);

  /// Persists an [int] [value] under [key].
  Future<bool> setInt(String key, int value) => raw.setInt(key, value);

  /// Persists a [double] [value] under [key].
  Future<bool> setDouble(String key, double value) => raw.setDouble(key, value);

  /// Persists a `List<String>` [value] under [key].
  Future<bool> setStringList(String key, List<String> value) =>
      raw.setStringList(key, value);

  // ---------------------------------------------------------------------------
  // Key & Store Management
  // ---------------------------------------------------------------------------

  /// Returns `true` if [key] is present in persistent storage.
  bool containsKey(String key) => raw.containsKey(key);

  /// Returns all keys currently stored in [SharedPreferences].
  Set<String> getKeys() => raw.getKeys();

  /// Removes the entry for [key].
  Future<bool> remove(String key) => raw.remove(key);

  /// Removes all entries from [SharedPreferences].
  Future<bool> clear() => raw.clear();

  /// Reloads preferences from disk.
  Future<void> reload() => raw.reload();
}
