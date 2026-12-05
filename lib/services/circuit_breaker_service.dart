import 'dart:async';

import 'package:notekar/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Circuit breaker state for failure isolation.
enum CircuitState {
  closed, // Healthy, normal operation
  open, // Tripped after consecutive failures, calls bypassed
  halfOpen, // Tentative probe after reset/cooldown
}

/// Provides failure isolation for non-critical background services,
/// diagnostics, and telemetry routines. Prevents runaway exceptions
/// and crash loops from degrading the core logging and tracking experience.
class CircuitBreakerService {
  CircuitBreakerService._();

  static final CircuitBreakerService instance = CircuitBreakerService._();

  SharedPreferences? _prefs;
  static const int failureThreshold = 3;
  static const Duration defaultCooldown = Duration(minutes: 5);

  final Map<String, int> _inMemoryFailures = {};
  final Map<String, CircuitState> _inMemoryStates = {};
  final Map<String, int> _inMemoryOpenedAt = {};

  void init(SharedPreferences prefs) {
    _prefs = prefs;
  }

  String _failureKey(String serviceId) => 'cb_failures_$serviceId';

  String _stateKey(String serviceId) => 'cb_state_$serviceId';

  String _openedAtKey(String serviceId) => 'cb_opened_at_$serviceId';

  /// Returns whether the circuit is currently OPEN (tripped / disabled).
  /// Automatically transitions to [CircuitState.halfOpen] once [cooldown] elapses.
  bool isOpen(String serviceId, {Duration cooldown = defaultCooldown}) {
    var state = _inMemoryStates[serviceId];
    if (state == null) {
      final storedState = _prefs?.getString(_stateKey(serviceId));
      if (storedState == 'open') {
        state = CircuitState.open;
        _inMemoryStates[serviceId] = CircuitState.open;
      } else if (storedState == 'halfOpen') {
        state = CircuitState.halfOpen;
        _inMemoryStates[serviceId] = CircuitState.halfOpen;
      }
    }

    if (state != CircuitState.open) {
      return false;
    }

    final openedAtMs =
        _inMemoryOpenedAt[serviceId] ?? _prefs?.getInt(_openedAtKey(serviceId));
    if (openedAtMs != null) {
      final elapsedMs = DateTime.now().millisecondsSinceEpoch - openedAtMs;
      if (elapsedMs >= cooldown.inMilliseconds) {
        _inMemoryStates[serviceId] = CircuitState.halfOpen;
        _prefs?.setString(_stateKey(serviceId), 'halfOpen');
        AppLogger().info(
          'CircuitBreaker [$serviceId] cooldown elapsed; transitioning to HALF-OPEN.',
        );
        return false;
      }
    }

    return true;
  }

  /// Returns whether any registered circuit breaker is currently tripped (OPEN).
  bool hasAnyTripped() {
    if (_inMemoryStates.values.any((s) => s == CircuitState.open)) {
      return true;
    }
    final prefs = _prefs;
    if (prefs != null) {
      final keys = prefs.getKeys().where((k) => k.startsWith('cb_state_'));
      for (final key in keys) {
        if (prefs.getString(key) == 'open') return true;
      }
    }
    return false;
  }

  /// Returns the current consecutive failure count for [serviceId].
  int getFailureCount(String serviceId) {
    return _inMemoryFailures[serviceId] ??
        _prefs?.getInt(_failureKey(serviceId)) ??
        0;
  }

  /// Executes an operation within the protected circuit.
  /// If the circuit is open, execution is safely bypassed and [fallback] is returned.
  Future<T?> run<T>({
    required String serviceId,
    required Future<T> Function() action,
    T? fallback,
    void Function(Object error, StackTrace stackTrace)? onError,
  }) async {
    if (isOpen(serviceId)) {
      AppLogger().warn(
        'CircuitBreaker [$serviceId] is OPEN. Operation safely skipped to protect app stability.',
      );
      return fallback;
    }

    try {
      final result = await action();
      // On success, reset failures and close circuit if recovering from halfOpen
      if (getFailureCount(serviceId) > 0 ||
          _inMemoryStates[serviceId] == CircuitState.halfOpen) {
        await reset(serviceId);
      }
      return result;
    } catch (e, st) {
      final newFailures = getFailureCount(serviceId) + 1;
      _inMemoryFailures[serviceId] = newFailures;
      await _prefs?.setInt(_failureKey(serviceId), newFailures);

      AppLogger().error(
        'CircuitBreaker caught failure in [$serviceId] (failure $newFailures/$failureThreshold): $e',
        e,
        st,
      );

      onError?.call(e, st);

      if (newFailures >= failureThreshold) {
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        _inMemoryStates[serviceId] = CircuitState.open;
        _inMemoryOpenedAt[serviceId] = nowMs;
        await _prefs?.setString(_stateKey(serviceId), 'open');
        await _prefs?.setInt(_openedAtKey(serviceId), nowMs);
        AppLogger().warn(
          'CircuitBreaker tripped OPEN for [$serviceId] after $newFailures consecutive failures.',
        );
      }

      return fallback;
    }
  }

  /// Manually resets the circuit breaker for a specific service.
  Future<void> reset(String serviceId) async {
    _inMemoryFailures[serviceId] = 0;
    _inMemoryStates[serviceId] = CircuitState.closed;
    _inMemoryOpenedAt.remove(serviceId);
    await _prefs?.remove(_failureKey(serviceId));
    await _prefs?.remove(_stateKey(serviceId));
    await _prefs?.remove(_openedAtKey(serviceId));
    AppLogger().info('CircuitBreaker for [$serviceId] reset to CLOSED.');
  }

  /// Resets all registered circuit breakers (e.g., upon app update or in God Mode).
  Future<void> resetAll() async {
    _inMemoryFailures.clear();
    _inMemoryStates.clear();
    _inMemoryOpenedAt.clear();
    final prefs = _prefs;
    if (prefs != null) {
      final keysToRemove = prefs
          .getKeys()
          .where(
            (k) =>
                k.startsWith('cb_failures_') ||
                k.startsWith('cb_state_') ||
                k.startsWith('cb_opened_at_'),
          )
          .toList();
      for (final key in keysToRemove) {
        await prefs.remove(key);
      }
    }
    AppLogger().info('All CircuitBreakers reset to CLOSED.');
  }
}
