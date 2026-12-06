import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/widgets/design_system/nk_scroll_edge_fade.dart';

/// An Apple HIG-grade progressive gradient frosted top bar blur.
///
/// Delegates to [NkScrollEdgeFade] so High, Balanced, and Low/E-Ink/Matrix
/// tiers render consistently across Home and Sheet surfaces.
class TopFadeBlur extends StatelessWidget {
  const TopFadeBlur({
    super.key,
    required this.p,
    this.fadeHeight = 84.0,
    this.blurSigma = 12.0,
    this.enabled = true,
    this.scrollProgress = 1.0,
  });

  final Palette p;
  final double fadeHeight;
  final double blurSigma;
  final bool enabled;
  final double scrollProgress;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();

    final statusBarHeight = MediaQuery.paddingOf(context).top;
    return NkScrollEdgeFade(
      p: p,
      height: statusBarHeight + fadeHeight,
      maxSigma: blurSigma,
      scrollProgress: scrollProgress,
      baseColor: p.bg,
    );
  }
}
