import 'package:shared_preferences/shared_preferences.dart';

/// Central gate for all outbound network requests.
///
/// NoteKar is strictly offline-first and air-gapped by default.
/// Outbound HTTP requests are blocked unless the user has explicitly
/// opted in via [optInKey] or triggered an explicit [userInitiated] action.
class NetworkGate {
  static const String optInKey = 'notekar_network_opt_in';

  /// Returns `true` if outbound network access is permitted.
  static Future<bool> isAllowed({bool userInitiated = false}) async {
    if (userInitiated) return true;
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(optInKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Persists the user's network opt-in preference.
  static Future<void> setOptIn(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(optInKey, enabled);
    } catch (_) {}
  }
}
