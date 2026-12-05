import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/nk_tokens.dart';

/// Semantic variants for [NkIllustratedEmptyState], each with its own line-art
/// illustration and human-voiced default copy.
enum NkEmptyStateKind {
  /// Empty state for the daily timeline / moments feed.
  timeline,

  /// Empty state for analytics and insights views.
  insights,

  /// Empty state for habits, streaks, or checkpoints.
  habits,
}

/// A calm, Apple HIG-aligned empty state widget with a lightweight
/// [CustomPainter] line-art illustration, human-voiced copy, and an optional
/// call-to-action button.
class NkIllustratedEmptyState extends StatelessWidget {
  const NkIllustratedEmptyState({
    super.key,
    required this.kind,
    required this.p,
    this.title,
    this.subtitle,
    this.ctaLabel,
    this.onCtaPressed,
    this.illustrationSize = 88.0,
  });

  /// Which empty-state illustration and default copy to display.
  final NkEmptyStateKind kind;

  /// Active NoteKar color palette.
  final Palette p;

  /// Optional custom headline; defaults to human-voiced copy for [kind].
  final String? title;

  /// Optional custom supporting copy; defaults to human-voiced copy for [kind].
  final String? subtitle;

  /// Optional label for the primary call-to-action button.
  final String? ctaLabel;

  /// Callback invoked when the CTA button is tapped.
  final VoidCallback? onCtaPressed;

  /// Square dimension of the line-art illustration in logical pixels.
  final double illustrationSize;

  String get _resolvedTitle {
    if (title != null && title!.isNotEmpty) return title!;
    switch (kind) {
      case NkEmptyStateKind.timeline:
        return 'Your timeline is quiet';
      case NkEmptyStateKind.insights:
        return 'No patterns to surface yet';
      case NkEmptyStateKind.habits:
        return 'No habits tracked yet';
    }
  }

  String get _resolvedSubtitle {
    if (subtitle != null && subtitle!.isNotEmpty) return subtitle!;
    switch (kind) {
      case NkEmptyStateKind.timeline:
        return 'Capture a quick moment whenever something notable happens.';
      case NkEmptyStateKind.insights:
        return 'Log a few days of moments and your rhythms will appear here.';
      case NkEmptyStateKind.habits:
        return 'Start a gentle daily checkpoint to build momentum over time.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final showCta =
        ctaLabel != null && ctaLabel!.isNotEmpty && onCtaPressed != null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                excludeSemantics: true,
                child: SizedBox(
                  width: illustrationSize,
                  height: illustrationSize,
                  child: CustomPaint(
                    painter: _NkIllustratedEmptyStatePainter(
                      kind: kind,
                      strokeColor: p.text3,
                      accentColor: p.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _resolvedTitle,
                textAlign: TextAlign.center,
                style: NkTypo.headline(p.text),
              ),
              const SizedBox(height: 6),
              Text(
                _resolvedSubtitle,
                textAlign: TextAlign.center,
                style: NkTypo.subhead(p.text2),
              ),
              if (showCta) ...[
                const SizedBox(height: 20),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  child: Material(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: onCtaPressed,
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Text(
                          ctaLabel!,
                          textAlign: TextAlign.center,
                          style: NkTypo.subhead(
                            p.bg,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NkIllustratedEmptyStatePainter extends CustomPainter {
  const _NkIllustratedEmptyStatePainter({
    required this.kind,
    required this.strokeColor,
    required this.accentColor,
  });

  final NkEmptyStateKind kind;
  final Color strokeColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = strokeColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case NkEmptyStateKind.timeline:
        _paintTimeline(canvas, size, basePaint, accentPaint);
      case NkEmptyStateKind.insights:
        _paintInsights(canvas, size, basePaint, accentPaint);
      case NkEmptyStateKind.habits:
        _paintHabits(canvas, size, basePaint, accentPaint);
    }
  }

  void _paintTimeline(Canvas canvas, Size size, Paint base, Paint accent) {
    final w = size.width;
    final h = size.height;
    final railX = w * 0.24;

    // Vertical timeline rail.
    canvas.drawLine(Offset(railX, h * 0.14), Offset(railX, h * 0.86), base);

    // Three nodes + horizontal placeholder bars.
    final ys = [h * 0.26, h * 0.50, h * 0.74];
    final widths = [w * 0.48, w * 0.36, w * 0.42];
    for (var i = 0; i < ys.length; i++) {
      final y = ys[i];
      final nodePaint = i == 0 ? accent : base;
      canvas.drawCircle(Offset(railX, y), 4.5, nodePaint);
      canvas.drawLine(
        Offset(railX + w * 0.12, y),
        Offset(railX + w * 0.12 + widths[i], y),
        i == 0 ? accent : base,
      );
    }
  }

  void _paintInsights(Canvas canvas, Size size, Paint base, Paint accent) {
    final w = size.width;
    final h = size.height;

    // Subtle baseline axis.
    canvas.drawLine(
      Offset(w * 0.14, h * 0.78),
      Offset(w * 0.86, h * 0.78),
      base,
    );

    // Rising sparkline.
    final path = Path()
      ..moveTo(w * 0.18, h * 0.66)
      ..lineTo(w * 0.38, h * 0.52)
      ..lineTo(w * 0.56, h * 0.58)
      ..lineTo(w * 0.80, h * 0.26);
    canvas.drawPath(path, accent);

    // Peak dot.
    canvas.drawCircle(Offset(w * 0.80, h * 0.26), 4.0, accent);
  }

  void _paintHabits(Canvas canvas, Size size, Paint base, Paint accent) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.34;

    // Outer quiet ring.
    canvas.drawCircle(center, radius, base);

    // Progress arc.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 1.15,
      false,
      accent,
    );

    // Centered checkmark.
    final check = Path()
      ..moveTo(center.dx - radius * 0.32, center.dy + radius * 0.04)
      ..lineTo(center.dx - radius * 0.06, center.dy + radius * 0.28)
      ..lineTo(center.dx + radius * 0.36, center.dy - radius * 0.24);
    canvas.drawPath(check, accent);
  }

  @override
  bool shouldRepaint(covariant _NkIllustratedEmptyStatePainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.accentColor != accentColor;
  }
}
