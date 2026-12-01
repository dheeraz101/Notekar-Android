import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/services/nk_haptics.dart';
import 'package:notekar/theme/app_tokens.dart';

/// A single action entry displayed inside [NkAnchoredContextMenu].
class NkMenuItem {
  const NkMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
    this.isEnabled = true,
  });

  /// Display label for the menu action.
  final String label;

  /// Leading icon for the menu action (typically from `NkIcons`).
  final IconData icon;

  /// Callback invoked after haptic feedback when the item is tapped.
  final VoidCallback onTap;

  /// Whether this action is destructive (renders in destructive red).
  final bool isDestructive;

  /// Whether this action is interactive.
  final bool isEnabled;
}

/// An Apple HIG-styled anchored context menu with frosted glass surface,
/// continuous squircle geometry, haptic feedback, and scale/fade entry.
class NkAnchoredContextMenu extends StatefulWidget {
  const NkAnchoredContextMenu({
    super.key,
    required this.items,
    this.palette,
    this.width = 220,
    this.animationDuration = const Duration(milliseconds: 180),
  });

  /// Ordered list of menu items to render.
  final List<NkMenuItem> items;

  /// Optional NoteKar [Palette]; falls back to [Theme.of(context)] brightness.
  final Palette? palette;

  /// Fixed width of the context menu card.
  final double width;

  /// Duration of the scale + fade entry animation.
  final Duration animationDuration;

  @override
  State<NkAnchoredContextMenu> createState() => _NkAnchoredContextMenuState();
}

class _NkAnchoredContextMenuState extends State<NkAnchoredContextMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(curved);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        widget.palette?.isDark ??
        Theme.of(context).brightness == Brightness.dark;
    final surfaceBase = widget.palette != null
        ? (isDark ? widget.palette!.surface : const Color(0xFFFFFFFF))
        : (isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF));
    final surfaceColor = surfaceBase.withValues(alpha: isDark ? 0.78 : 0.86);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : const Color(0xFFD1D1D6).withValues(alpha: 0.9);
    final textColor =
        widget.palette?.text ??
        (isDark ? const Color(0xFFF5F5F7) : const Color(0xFF1C1C1E));
    final destructiveColor = isDark
        ? const Color(0xFFFF453A)
        : const Color(0xFFFF3B30);
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    final squircleShape = const NkRadii().squircleCardBorder(
      side: BorderSide(color: borderColor, width: isDark ? 0.5 : 0.8),
      radius: 20,
    );

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        alignment: Alignment.topRight,
        child: SizedBox(
          width: widget.width,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: squircleShape,
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.14),
                  blurRadius: 24,
                  spreadRadius: -2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: squircleShape),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Material(
                  color: surfaceColor,
                  shape: squircleShape,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < widget.items.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              thickness: 0.5,
                              color: dividerColor,
                            ),
                          _NkMenuItemTile(
                            item: widget.items[i],
                            textColor: textColor,
                            destructiveColor: destructiveColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NkMenuItemTile extends StatelessWidget {
  const _NkMenuItemTile({
    required this.item,
    required this.textColor,
    required this.destructiveColor,
  });

  final NkMenuItem item;
  final Color textColor;
  final Color destructiveColor;

  @override
  Widget build(BuildContext context) {
    final baseColor = item.isDestructive ? destructiveColor : textColor;
    final effectiveColor = item.isEnabled
        ? baseColor
        : baseColor.withValues(alpha: 0.38);

    return InkWell(
      onTap: item.isEnabled
          ? () {
              NkHaptics.light();
              item.onTap();
            }
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: const NkTouchTarget().minInteractive,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(item.icon, size: 18, color: effectiveColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: item.isDestructive
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: effectiveColor,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
