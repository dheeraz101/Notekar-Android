import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/l10n_utils.dart';

class CoachmarkTooltip extends StatefulWidget {
  const CoachmarkTooltip({
    super.key,
    required this.p,
    this.isFullColorCanvas = false,
    this.basePalette,
  });

  final Palette p;
  final bool isFullColorCanvas;
  final Palette? basePalette;

  @override
  State<CoachmarkTooltip> createState() => _CoachmarkTooltipState();
}

class _CoachmarkTooltipState extends State<CoachmarkTooltip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _bounceAnimation = Tween<double>(begin: 0.0, end: 6.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final base = widget.basePalette ?? p;
    final isFullColor = widget.isFullColorCanvas;

    final containerColor = isFullColor ? base.surface2 : p.accent;
    final arrowColor = isFullColor ? base.surface2 : p.accent;
    final textColor = isFullColor ? base.text : Colors.white;
    final iconColor = isFullColor ? base.text : Colors.white;
    final iconBgColor = isFullColor ? base.surface3 : Colors.white24;
    final border = isFullColor
        ? Border.all(color: base.border, width: 0.8)
        : null;
    final boxShadow = [
      BoxShadow(
        color: (isFullColor ? Colors.black : p.accent).withValues(
          alpha: isFullColor ? 0.25 : 0.35,
        ),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ];

    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -_bounceAnimation.value),
          child: child,
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: const Size(14, 8),
            painter: TooltipArrowPainter(color: arrowColor),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(999),
              border: border,
              boxShadow: boxShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    CupertinoIcons.hand_draw,
                    color: iconColor,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Tap anywhere to begin. Hold to add a note.'.localized(
                    context,
                  ),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TooltipArrowPainter extends CustomPainter {
  TooltipArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant TooltipArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}
