import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/widgets/pressable_scale.dart';

enum NkToastTone { info, success, warning, error }

/// Top-floating Dynamic Island frosted pill toast with haptic feedback,
/// optional action pill (>=48dp), and swipe-up dismiss.
class NkToast {
  NkToast._();

  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  static void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }

  static void show(
    BuildContext context, {
    required Palette p,
    required String message,
    IconData? icon,
    NkToastTone tone = NkToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    dismiss();

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    switch (tone) {
      case NkToastTone.success:
        HapticFeedback.lightImpact();
      case NkToastTone.warning:
      case NkToastTone.error:
        HapticFeedback.mediumImpact();
      case NkToastTone.info:
        HapticFeedback.selectionClick();
    }

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _NkToastOverlay(
        p: p,
        message: message,
        icon: icon ?? _defaultIcon(tone),
        toneColor: _toneColor(p, tone),
        actionLabel: actionLabel,
        onAction: onAction,
        onDismiss: () {
          if (_activeEntry == entry) {
            dismiss();
          } else {
            entry.remove();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
    _dismissTimer = Timer(duration, dismiss);
  }

  static IconData _defaultIcon(NkToastTone tone) {
    return switch (tone) {
      NkToastTone.success => Icons.check_circle_rounded,
      NkToastTone.warning => Icons.warning_amber_rounded,
      NkToastTone.error => Icons.error_rounded,
      NkToastTone.info => Icons.info_rounded,
    };
  }

  static Color _toneColor(Palette p, NkToastTone tone) {
    return switch (tone) {
      NkToastTone.success => p.green,
      NkToastTone.warning => p.orange,
      NkToastTone.error => p.red,
      NkToastTone.info => p.accent,
    };
  }
}

class _NkToastOverlay extends StatefulWidget {
  const _NkToastOverlay({
    required this.p,
    required this.message,
    required this.icon,
    required this.toneColor,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
  });

  final Palette p;
  final String message;
  final IconData icon;
  final Color toneColor;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismiss;

  @override
  State<_NkToastOverlay> createState() => _NkToastOverlayState();
}

class _NkToastOverlayState extends State<_NkToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.6),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top + 12.0;

    return Positioned(
      top: topPadding,
      left: 16.0,
      right: 16.0,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: Dismissible(
                key: const ValueKey('nk_toast_pill'),
                direction: DismissDirection.up,
                onDismissed: (_) => widget.onDismiss(),
                child: Material(
                  color: Colors.transparent,
                  child: ClipRRect(
                    borderRadius: NkTokens.radii.pill,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: 48.0,
                          maxWidth: 460.0,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: widget.p.surface.withValues(alpha: 0.90),
                          borderRadius: NkTokens.radii.pill,
                          border: Border.all(
                            color: widget.p.border.withValues(
                              alpha: NkTokens.borders.standard,
                            ),
                            width: NkTokens.borders.hairline,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.icon,
                              size: 20.0,
                              color: widget.toneColor,
                            ),
                            const SizedBox(width: 10.0),
                            Flexible(
                              child: Text(
                                widget.message,
                                style: NkTokens.typography
                                    .subheadline(widget.p.text)
                                    .copyWith(fontWeight: FontWeight.w500),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (widget.actionLabel != null &&
                                widget.onAction != null) ...[
                              const SizedBox(width: 10.0),
                              PressableScale(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  widget.onAction!();
                                  widget.onDismiss();
                                },
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 48.0,
                                    minWidth: 48.0,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: widget.toneColor.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: NkTokens.radii.pill,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    widget.actionLabel!,
                                    style: NkTokens.typography
                                        .footnote(widget.toneColor)
                                        .copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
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
        ),
      ),
    );
  }
}

/// Inline frosted status banner for NoteKar.
class NkBanner extends StatelessWidget {
  const NkBanner({
    super.key,
    required this.p,
    required this.message,
    this.title,
    this.icon,
    this.tone = NkToastTone.info,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final Palette p;
  final String? title;
  final String message;
  final IconData? icon;
  final NkToastTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final toneColor = NkToast._toneColor(p, tone);
    final resolvedIcon = icon ?? NkToast._defaultIcon(tone);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: ShapeDecoration(
        color: toneColor.withValues(alpha: 0.10),
        shape: ContinuousSquircleBorder(
          borderRadius: NkTokens.radii.md,
          side: BorderSide(
            color: toneColor.withValues(alpha: 0.35),
            width: NkTokens.borders.hairline,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(resolvedIcon, size: 20.0, color: toneColor),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: NkTokens.typography
                        .subheadline(p.text)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2.0),
                ],
                Text(message, style: NkTokens.typography.footnote(p.text2)),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: 8.0),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(48.0, 48.0),
                foregroundColor: toneColor,
              ),
              child: Text(
                actionLabel!,
                style: NkTokens.typography
                    .footnote(toneColor)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              icon: Icon(Icons.close_rounded, size: 18.0, color: p.text2),
              constraints: const BoxConstraints(
                minWidth: 48.0,
                minHeight: 48.0,
              ),
              tooltip: 'Dismiss',
            ),
        ],
      ),
    );
  }
}
