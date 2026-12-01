import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Haptic feedback cues supported by `com.notekar.notekar/haptics`.
enum NativeHapticType {
  light,
  selection,
  success,
  sessionStart,
  sessionEnd,
  warning,
}

/// Sound cues supported by `com.notekar.notekar/sound`.
enum NativeSoundType {
  sessionStart,
  sessionEnd,
  tapLight,
  tapConfirm,
  habitCheck,
  milestone,
  destructive,
  error,
}

/// Typed facade consolidating NoteKar's native Android [MethodChannel] calls
/// (`com.notekar.notekar/haptics`, `com.notekar.notekar/sound`, and
/// `notekar/native` widget/notification/bubble helpers) with safe
/// [PlatformException] and [MissingPluginException] handling.
class NativeBridge {
  NativeBridge._();

  /// Native MethodChannel for hardware-calibrated Android haptics.
  static const MethodChannel hapticsChannel = MethodChannel(
    'com.notekar.notekar/haptics',
  );

  /// Native MethodChannel for SoundPool audio cues.
  static const MethodChannel soundChannel = MethodChannel(
    'com.notekar.notekar/sound',
  );

  /// Native MethodChannel for widget, notification, and bubble helpers.
  static const MethodChannel nativeChannel = MethodChannel('notekar/native');

  /// Triggers a native haptic cue on `com.notekar.notekar/haptics`.
  ///
  /// Returns `true` if the platform call succeeded, or `false` if the channel
  /// is unavailable or threw a [PlatformException] / [MissingPluginException].
  static Future<bool> triggerHaptic(NativeHapticType type) async {
    return _invokeVoid(hapticsChannel, type.name);
  }

  /// Plays a native sound cue on `com.notekar.notekar/sound`.
  ///
  /// Returns `true` if the platform call succeeded, or `false` if the channel
  /// is unavailable or threw a [PlatformException] / [MissingPluginException].
  static Future<bool> playSound(NativeSoundType type) async {
    return _invokeVoid(soundChannel, type.name);
  }

  /// Requests a home-screen widget refresh via `notekar/native`.
  static Future<bool> updateWidget({Map<String, Object?>? payload}) {
    return _invokeVoid(nativeChannel, 'updateWidget', payload);
  }

  /// Displays or updates a native notification via `notekar/native`.
  static Future<bool> showNotification({
    required int id,
    required String title,
    required String body,
    String? channelId,
  }) {
    return _invokeVoid(nativeChannel, 'showNotification', <String, Object?>{
      'id': id,
      'title': title,
      'body': body,
      'channelId': ?channelId,
    });
  }

  /// Cancels a native notification by [id] via `notekar/native`.
  static Future<bool> cancelNotification(int id) {
    return _invokeVoid(nativeChannel, 'cancelNotification', <String, Object?>{
      'id': id,
    });
  }

  /// Shows or updates a floating bubble overlay via `notekar/native`.
  static Future<bool> showBubble({
    required String title,
    String? subtitle,
    bool isRunning = false,
  }) {
    return _invokeVoid(nativeChannel, 'showBubble', <String, Object?>{
      'title': title,
      'subtitle': ?subtitle,
      'isRunning': isRunning,
    });
  }

  /// Hides the floating bubble overlay via `notekar/native`.
  static Future<bool> hideBubble() {
    return _invokeVoid(nativeChannel, 'hideBubble');
  }

  /// Invokes an arbitrary typed method on `notekar/native`, returning `null`
  /// safely if [PlatformException] or [MissingPluginException] is thrown.
  static Future<T?> invokeNative<T>(String method, [Object? arguments]) async {
    try {
      return await nativeChannel.invokeMethod<T>(method, arguments);
    } on MissingPluginException catch (e) {
      debugPrint('NativeBridge($method) missing plugin: $e');
      return null;
    } on PlatformException catch (e) {
      debugPrint(
        'NativeBridge($method) platform error: ${e.code} ${e.message}',
      );
      return null;
    }
  }

  static Future<bool> _invokeVoid(
    MethodChannel channel,
    String method, [
    Object? arguments,
  ]) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
      return true;
    } on MissingPluginException catch (e) {
      debugPrint('NativeBridge(${channel.name}.$method) missing plugin: $e');
      return false;
    } on PlatformException catch (e) {
      debugPrint(
        'NativeBridge(${channel.name}.$method) platform error: ${e.code} ${e.message}',
      );
      return false;
    }
  }
}
