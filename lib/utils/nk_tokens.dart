import 'package:flutter/material.dart';
import 'package:notekar/theme/app_tokens.dart';

export 'package:notekar/theme/app_tokens.dart';

/// Canonical typography helpers aligned with NoteKar's `DESIGN_SYSTEM.md`
/// and `NkTokens` (`lib/theme/app_tokens.dart`).
class NkTypo {
  NkTypo._();

  static const String _fontFamily = 'Inter';

  /// Chronometer display clock with mandatory OpenType tabular figures.
  static TextStyle displayClock([Color? color, double fontSize = 88.0]) =>
      TextStyle(
        fontFamily: _fontFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -2.5,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Screen & sheet hero display title (`34pt`, `w800`).
  static TextStyle displayLarge([Color? color]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 34.0,
    fontWeight: FontWeight.w800,
    height: 40.0 / 34.0,
    letterSpacing: -0.8,
    color: color,
  );

  /// Sheet navbar title / emphasized row header (`17pt`, `w600`).
  static TextStyle headline([Color? color]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 17.0,
    fontWeight: FontWeight.w600,
    height: 22.0 / 17.0,
    letterSpacing: -0.25,
    color: color,
  );

  /// Section title (`22pt`, `w700`).
  static TextStyle title([Color? color]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22.0,
    fontWeight: FontWeight.w700,
    height: 28.0 / 22.0,
    letterSpacing: -0.4,
    color: color,
  );

  /// Row subtitle / timeline metadata (`14pt`, `w400`).
  static TextStyle subhead([Color? color]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 19.0 / 14.0,
    letterSpacing: 0.0,
    color: color,
  );

  /// Default list row title / note body (`16pt`, `w400`).
  static TextStyle body([Color? color]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 22.0 / 16.0,
    letterSpacing: -0.15,
    color: color,
  );

  /// Caption / pill label (`12pt`, `w500`).
  static TextStyle caption([Color? color]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    height: 16.0 / 12.0,
    letterSpacing: 0.2,
    color: color,
  );

  /// Monospaced tabular numeric style for timestamps, counters, and metrics.
  static TextStyle mono([Color? color, double fontSize = 15.0]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: fontSize,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.0,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Uppercase section eyebrow label (`12pt`, `w700`, `+0.6` tracking).
  static TextStyle capsLabel([Color? color]) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w700,
    height: 16.0 / 12.0,
    letterSpacing: 0.6,
    color: color,
  );
}

/// Dual-track motion vocabulary aligned with `DESIGN_SYSTEM.md` §8.1
/// and `NkTokens.curves` / `NkTokens.durations`.
class NkMotion {
  NkMotion._();

  static const Curve surfaceEnter = Cubic(0.32, 0.72, 0.0, 1.0);
  static const Curve surfaceExit = Curves.easeInCubic;
  static const Curve capsuleSpring = Cubic(0.25, 0.9, 0.35, 1.0);
  static const Curve opacityCurve = Curves.easeOut;

  static const Duration surfaceDuration = Duration(milliseconds: 300);
  static const Duration surfaceExitDuration = Duration(milliseconds: 200);
  static const Duration capsuleDuration = Duration(milliseconds: 240);
  static const Duration pressDuration = Duration(milliseconds: 150);

  static Curve get appleSpring => NkTokens.curves.appleSpring;
  static Duration get springSnap => NkTokens.durations.springSnap;
}
