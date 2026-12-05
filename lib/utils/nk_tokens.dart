import 'package:flutter/material.dart';
import 'package:notekar/theme/app_tokens.dart';

export 'package:notekar/theme/app_tokens.dart';

/// Canonical typography helpers aligned with NoteKar's `DESIGN_SYSTEM.md`
/// and `NkTokens` (`lib/theme/app_tokens.dart`).
class NkTypo {
  NkTypo._();

  static const String _fontFamily = 'Inter';

  static TextStyle _fromToken(
    TextStyle tokenStyle,
    Color? color, {
    double? height,
    FontWeight? fontWeight,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: tokenStyle.fontFamily ?? _fontFamily,
    fontSize: tokenStyle.fontSize,
    fontWeight: fontWeight ?? tokenStyle.fontWeight,
    letterSpacing: letterSpacing ?? tokenStyle.letterSpacing,
    height: height ?? tokenStyle.height,
    fontFeatures: tokenStyle.fontFeatures,
    color: color,
  );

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

  /// Screen & sheet hero display title (`34pt`, `w800`, aligned with `NkTokens.typography.largeTitle`).
  static TextStyle displayLarge([Color? color]) => _fromToken(
    NkTokens.typography.largeTitle(Colors.transparent),
    color,
    height: 40.0 / 34.0,
  );

  /// Sheet navbar title / emphasized row header (`17pt`, `w600`, aligned with `NkTokens.typography.headline`).
  static TextStyle headline([Color? color]) => _fromToken(
    NkTokens.typography.headline(Colors.transparent),
    color,
    height: 22.0 / 17.0,
  );

  /// Section title (`22pt`, `w700`, aligned with `NkTokens.typography.title2`).
  static TextStyle title([Color? color]) => _fromToken(
    NkTokens.typography.title2(Colors.transparent),
    color,
    height: 28.0 / 22.0,
  );

  /// Row subtitle / timeline metadata (`15pt`, `w400`, aligned with `NkTokens.typography.subheadline`).
  static TextStyle subhead([Color? color]) => _fromToken(
    NkTokens.typography.subheadline(Colors.transparent),
    color,
    height: 20.0 / 15.0,
  );

  /// Default list row title / note body (`17pt`, `w400`, aligned with `NkTokens.typography.body`).
  static TextStyle body([Color? color]) => _fromToken(
    NkTokens.typography.body(Colors.transparent),
    color,
    height: 22.0 / 17.0,
  );

  /// Caption / pill label (`12pt`, `w500`, aligned with `NkTokens.typography.caption`).
  static TextStyle caption([Color? color]) => _fromToken(
    NkTokens.typography.caption(Colors.transparent),
    color,
    height: 16.0 / 12.0,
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
  static TextStyle capsLabel([Color? color]) => _fromToken(
    NkTokens.typography.caption(Colors.transparent),
    color,
    height: 16.0 / 12.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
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
