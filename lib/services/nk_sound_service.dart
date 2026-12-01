import 'package:flutter/services.dart';

/// Semantic sound cues for NoteKar interactions and session lifecycle events.
enum NkSound {
  sessionStart,
  sessionEnd,
  tapLight,
  tapConfirm,
  habitCheck,
  milestone,
  destructive,
  error,
}

/// Offline-first auditory feedback service backed by native Android `SoundPool`
/// with a safe [SystemSound.play] fallback.
class NkSoundService {
  NkSoundService._();

  static const MethodChannel _channel = MethodChannel(
    'com.notekar.notekar/sound',
  );

  /// Whether sound feedback is currently enabled.
  static bool enabled = true;

  /// Convenience setter matching [AppSound.setEnabled].
  static void setEnabled(bool value) => enabled = value;

  /// Plays the given semantic [sound] if [enabled] is true.
  ///
  /// Invokes `com.notekar.notekar/sound` on supported platforms and falls back
  /// safely to [SystemSound.play] if the platform channel is unavailable.
  static Future<void> play(NkSound sound) async {
    if (!enabled) return;
    try {
      await _channel.invokeMethod<void>(sound.name);
    } catch (_) {
      await _playFallback(sound);
    }
  }

  static Future<void> _playFallback(NkSound sound) async {
    try {
      final fallbackType = sound == NkSound.error
          ? SystemSoundType.alert
          : SystemSoundType.click;
      await SystemSound.play(fallbackType);
    } catch (_) {
      // Safe no-op in headless/unsupported environments.
    }
  }
}
