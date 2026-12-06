import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';

/// Shared iOS 27 card shell for all History timeline cards.
///
/// - **Rainbow Cards OFF (default)**: Clean neutral [Palette.surface2] card with
///   `20pt` continuous superellipse squircle, `0.5px` subtle border, zero side
///   color strip, and zero colored background fill.
/// - **Rainbow Cards ON**: Zero heavy background fill; renders a flush
///   superellipse-clipped `4.5px` right-edge color band + subtle `0.28` tinted
///   border.
class TimelineCardShell extends StatelessWidget {
  const TimelineCardShell({
    super.key,
    required this.p,
    required this.accentColor,
    required this.child,
    this.rainbowCards = false,
    this.selected = false,
    this.isOngoing = false,
    this.radius,
    this.boxShadow,
  });

  final Palette p;
  final Color accentColor;
  final Widget child;
  final bool rainbowCards;
  final bool selected;
  final bool isOngoing;
  final double? radius;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = radius ?? NkTokens.radii.cardGroupedVal;
    final squircle = ContinuousSquircleBorder(
      borderRadius: BorderRadius.circular(effectiveRadius),
    );

    final Color borderColor;
    final double borderWidth;
    if (selected) {
      borderColor = p.accent.withValues(alpha: 0.5);
      borderWidth = 1.5;
    } else if (isOngoing) {
      borderColor = p.green.withValues(alpha: 0.4);
      borderWidth = 1.5;
    } else if (rainbowCards) {
      borderColor = accentColor.withValues(alpha: 0.28);
      borderWidth = 1.0;
    } else {
      borderColor = p.border.withValues(
        alpha: p.name == 'amoled' ? 0.45 : 0.35,
      );
      borderWidth = NkTokens.borders.hairline;
    }

    final bandColor = isOngoing ? p.green : accentColor;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: selected ? p.surface3 : p.surface2,
        shape: squircle.copyWith(
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
        shadows: boxShadow,
      ),
      child: ClipPath.shape(
        shape: squircle,
        child: Stack(
          children: [
            child,
            if (rainbowCards)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 4.5,
                child: ColoredBox(color: bandColor),
              ),
          ],
        ),
      ),
    );
  }
}
