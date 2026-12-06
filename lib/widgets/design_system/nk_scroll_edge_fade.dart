import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/utils/adaptive_engine.dart';

/// Tiered iOS 27 scroll-edge fade and frosted header surface driven by [AdaptiveEngine].
///
/// - **High tier**: Live `BackdropFilter` blur + multi-stop vertical alpha gradient
///   fade so scrolled content dissolves softly behind floating pill controls & title.
/// - **Medium (`balanced`) tier**: Frosted pinned bar (`BackdropFilter` restricted
///   to bar height) with a crisp `0.5px` hairline bottom border.
/// - **Low tier / E-Ink / Matrix / Reduce Transparency**: Clean multi-stop alpha
///   scrim with zero live blur.
class NkScrollEdgeFade extends StatelessWidget {
  const NkScrollEdgeFade({
    super.key,
    required this.p,
    this.height = 84.0,
    this.maxSigma = 12.0,
    this.scrollProgress = 1.0,
    this.enableBlur = true,
    this.baseColor,
    this.showHairlineOnBalanced = true,
    this.child,
  });

  final Palette p;
  final double height;
  final double maxSigma;

  /// Normalized `0.0..1.0` scroll progress (e.g. `(offset / 24).clamp(0, 1)`).
  final double scrollProgress;
  final bool enableBlur;
  final Color? baseColor;
  final bool showHairlineOnBalanced;
  final Widget? child;

  static PerformanceTier effectiveTierOf(
    BuildContext context,
    Palette p, {
    bool enableBlur = true,
  }) {
    if (!enableBlur ||
        p.name == 'eink' ||
        p.name == 'matrix' ||
        MediaQuery.highContrastOf(context) ||
        MediaQuery.disableAnimationsOf(context)) {
      return PerformanceTier.low;
    }
    return AdaptiveEngine().tier;
  }

  @override
  Widget build(BuildContext context) {
    final progress = scrollProgress.clamp(0.0, 1.0);
    final tier = effectiveTierOf(context, p, enableBlur: enableBlur);
    final surface = baseColor ?? p.surface;
    final isLight = !p.isDark;

    if (tier == PerformanceTier.low) {
      final scrim = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              surface.withValues(
                alpha: 0.96 * progress + (1 - progress) * 0.85,
              ),
              surface.withValues(
                alpha: 0.82 * progress + (1 - progress) * 0.60,
              ),
              surface.withValues(alpha: 0.35 * progress),
              surface.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.45, 0.78, 1.0],
          ),
        ),
        child: child ?? const SizedBox.expand(),
      );
      return IgnorePointer(
        ignoring: child == null,
        child: SizedBox(height: child == null ? height : null, child: scrim),
      );
    }

    final effectiveSigma = math.min(maxSigma, 14.0) * (0.35 + 0.65 * progress);

    if (tier == PerformanceTier.balanced) {
      final bar = Container(
        height: child == null ? height : null,
        decoration: BoxDecoration(
          color: surface.withValues(alpha: isLight ? 0.82 : 0.76),
          border: showHairlineOnBalanced
              ? Border(
                  bottom: BorderSide(
                    color: p.border.withValues(alpha: 0.35 * progress),
                    width: NkTokens.borders.hairline,
                  ),
                )
              : null,
        ),
        child: child ?? const SizedBox.expand(),
      );
      return IgnorePointer(
        ignoring: child == null,
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: effectiveSigma,
              sigmaY: effectiveSigma,
            ),
            child: bar,
          ),
        ),
      );
    }

    // High tier: live BackdropFilter + multi-stop vertical alpha gradient fade
    final highFade = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            surface.withValues(alpha: isLight ? 0.78 : 0.72),
            surface.withValues(alpha: isLight ? 0.46 : 0.38),
            surface.withValues(alpha: isLight ? 0.14 : 0.10),
            surface.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.42, 0.78, 1.0],
        ),
      ),
      child: child ?? const SizedBox.expand(),
    );

    return IgnorePointer(
      ignoring: child == null,
      child: SizedBox(
        height: child == null ? height : null,
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: effectiveSigma,
              sigmaY: effectiveSigma,
            ),
            child: highFade,
          ),
        ),
      ),
    );
  }
}
