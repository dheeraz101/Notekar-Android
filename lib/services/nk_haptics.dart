import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Tactile feedback service backed by the native Android haptics channel
/// (`com.notekar.notekar/haptics`), with a 40ms debounce throttle and safe
/// fallback to Flutter's [HapticFeedback] on unsupported platforms or tests.
class NkHaptics {
  NkHaptics._();

  /// Native MethodChannel for hardware-calibrated Android haptics.
  static const MethodChannel channel = MethodChannel(
    'com.notekar.notekar/haptics',
  );

  /// Minimum interval between consecutive haptic triggers.
  static const Duration debounceWindow = Duration(milliseconds: 40);

  static DateTime? _lastTriggerTime;

  /// Clock provider used for debounce calculations; overridable in tests.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Resets the internal debounce timestamp for isolated unit tests.
  @visibleForTesting
  static void resetForTesting() {
    _lastTriggerTime = null;
    clock = DateTime.now;
  }

  /// Subtle micro-tap for standard button presses and list interactions.
  static Future<void> light({String style = 'standard'}) {
    return _trigger('light', HapticFeedback.lightImpact, style: style);
  }

  /// Crisp detent tick for pickers, tabs, and toggle selections.
  static Future<void> selection({String style = 'standard'}) {
    return _trigger('selection', HapticFeedback.selectionClick, style: style);
  }

  /// Double-beat confirmation pulse for completed actions.
  static Future<void> success({String style = 'standard'}) {
    return _trigger('success', HapticFeedback.mediumImpact, style: style);
  }

  /// Grounded start-of-session tactile cue.
  static Future<void> sessionStart({String style = 'standard'}) {
    return _trigger('sessionStart', HapticFeedback.mediumImpact, style: style);
  }

  /// Gentle end-of-session tactile cue.
  static Future<void> sessionEnd({String style = 'standard'}) {
    return _trigger('sessionEnd', HapticFeedback.lightImpact, style: style);
  }

  /// Distinct alert pulse for destructive actions or warnings.
  static Future<void> warning({String style = 'standard'}) {
    return _trigger('warning', HapticFeedback.heavyImpact, style: style);
  }

  static bool _shouldThrottle() {
    final now = clock();
    final last = _lastTriggerTime;
    if (last != null && now.difference(last) < debounceWindow) {
      return true;
    }
    _lastTriggerTime = now;
    return false;
  }

  static Future<void> _trigger(
    String method,
    Future<void> Function() fallback, {
    required String style,
  }) async {
    if (style == 'off') return;
    if (_shouldThrottle()) return;
    try {
      await channel.invokeMethod<void>(method);
    } catch (_) {
      try {
        await fallback();
      } catch (_) {}
    }
  }
}
