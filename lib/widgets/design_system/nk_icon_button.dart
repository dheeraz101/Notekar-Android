import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/widgets/pressable_scale.dart';

/// Standardized circular/capsule icon button with guaranteed >= 48dp touch target.
class NkIconButton extends StatelessWidget {
  const NkIconButton({
    super.key,
    required this.p,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.tooltip,
    this.iconSize = 20.0,
    this.size,
    this.backgroundColor,
    this.iconColor,
    this.isSelected = false,
    this.isDestructive = false,
    this.showBorder = false,
  });

  final Palette p;
  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? tooltip;
  final double iconSize;
  final double? size;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool isSelected;
  final bool isDestructive;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final minTarget = NkTokens.touchTarget.minInteractive;
    final resolvedSize = (size != null && size! >= minTarget)
        ? size!
        : minTarget;

    final resolvedBg =
        backgroundColor ??
        (isSelected
            ? p.accent.withValues(alpha: 0.16)
            : isDestructive
            ? p.red.withValues(alpha: 0.14)
            : p.surface2.withValues(alpha: 0.72));

    final resolvedIconColor =
        iconColor ??
        (onPressed == null
            ? p.text3
            : isDestructive
            ? p.red
            : isSelected
            ? p.accent
            : p.text);

    Widget button = PressableScale(
      onTap: onPressed == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onPressed!();
            },
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: semanticLabel ?? tooltip,
        child: Container(
          width: resolvedSize,
          height: resolvedSize,
          decoration: BoxDecoration(
            color: resolvedBg,
            shape: BoxShape.circle,
            border: showBorder
                ? Border.all(
                    color: p.border.withValues(alpha: NkTokens.borders.subtle),
                    width: NkTokens.borders.hairline,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: iconSize, color: resolvedIconColor),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      button = Tooltip(message: tooltip!, child: button);
    }

    return button;
  }
}
