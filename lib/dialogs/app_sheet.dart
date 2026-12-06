import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/services/nk_haptics.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/utils/nk_icons.dart';
import 'package:notekar/utils/scroll_state_preserver.dart';
import 'package:notekar/widgets/design_system/nk_scroll_edge_fade.dart';
import 'package:notekar/widgets/glass.dart';
import 'package:notekar/widgets/pressable_scale.dart';

class AppSheet extends StatefulWidget {
  const AppSheet({
    super.key,
    required this.p,
    required this.title,
    required this.child,
    this.docked = false,
    this.blur = false,
    this.controller,
    this.showLargeTitle = false,
    this.onBack,
    this.canPop,
    this.onPopInvokedWithResult,
    this.leadingAction,
    this.scrollLeadingAction,
    this.trailingAction,
    this.largeText = false,
    this.removeBottomPadding = false,
    this.fullBleedContent = false,
    this.onTitleTap,
    this.topFadeTopOffset = 0.0,
    this.pinnedSubHeader,
  });

  final Palette p;
  final String title;
  final Widget child;
  final bool docked;
  final bool blur;
  final ScrollController? controller;
  final bool showLargeTitle;
  final VoidCallback? onBack;
  final bool? canPop;
  final PopInvokedWithResultCallback<Object?>? onPopInvokedWithResult;
  final Widget? leadingAction;
  final Widget? scrollLeadingAction;
  final Widget? trailingAction;
  final bool largeText;
  final bool removeBottomPadding;
  final bool fullBleedContent;
  final VoidCallback? onTitleTap;
  final double topFadeTopOffset;
  final Widget? pinnedSubHeader;

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isScrollControlled = true,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      builder: builder,
    );
  }

  @override
  State<AppSheet> createState() => _AppSheetState();
}

class _AppSheetState extends State<AppSheet> {
  double _titleOpacity = 0.0;
  double _leadingOpacity = 0.0;
  double _scrollFadeProgress = 0.0;
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null && widget.showLargeTitle) {
      widget.controller!.addListener(_onScroll);
      _onScroll();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onScroll();
    });
  }

  @override
  void didUpdateWidget(AppSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the controller or showLargeTitle changes (e.g. returning to root settings),
    // swap listeners and sync opacity immediately.
    if (widget.controller != oldWidget.controller ||
        widget.showLargeTitle != oldWidget.showLargeTitle) {
      oldWidget.controller?.removeListener(_onScroll);
      if (widget.controller != null && widget.showLargeTitle) {
        widget.controller!.addListener(_onScroll);
      }
      _onScroll();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onScroll();
      });
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) return;
    double offset = 0.0;
    if (widget.controller?.hasClients == true) {
      offset = widget.controller!.offset;
    } else {
      offset = AppScrollState.get('settings_root');
      if (offset == 0.0 && widget.controller != null) {
        offset = widget.controller!.initialScrollOffset;
      }
    }
    _updateWithOffset(offset);
  }

  void _updateWithOffset(double offset) {
    // Small title is invisible until we scroll past the large title area (~45px)
    // Then fades in rapidly over the next 20px.
    final newTitleOpacity = ((offset - 45) / 20).clamp(0.0, 1.0);
    // Profile circle fades in only once the main profile card has scrolled completely away (>190px).
    // When scrolled up and profile card is visible enough (offset <= 190), top circle is strictly 0.0 (hidden).
    final newLeadingOpacity = offset <= 190.0
        ? 0.0
        : ((offset - 190.0) / 30.0).clamp(0.0, 1.0);

    final newScrollFade = (offset / 28.0).clamp(0.0, 1.0);

    if (newTitleOpacity != _titleOpacity ||
        newLeadingOpacity != _leadingOpacity ||
        newScrollFade != _scrollFadeProgress) {
      setState(() {
        _titleOpacity = newTitleOpacity;
        _leadingOpacity = newLeadingOpacity;
        _scrollFadeProgress = newScrollFade;
      });
    }
  }

  void _handleTitleTap(BuildContext context) {
    if (widget.onTitleTap != null) {
      widget.onTitleTap!();
      return;
    }
    if (widget.controller?.hasClients == true) {
      widget.controller!.animateTo(
        0.0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      NkHaptics.selection();
      return;
    }
    final primary = PrimaryScrollController.maybeOf(context);
    if (primary?.hasClients == true) {
      primary!.animateTo(
        0.0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      NkHaptics.selection();
      return;
    }
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable?.position.hasContentDimensions == true) {
      scrollable!.position.animateTo(
        0.0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      NkHaptics.selection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;

    Widget content = GestureDetector(
      onVerticalDragStart: (_) => _dragOffset = 0.0,
      onVerticalDragUpdate: (details) {
        _dragOffset = (_dragOffset + (details.primaryDelta ?? 0.0)).clamp(
          0.0,
          800.0,
        );
      },
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0.0;
        final sheetHeight = context.size?.height ?? 400.0;
        if ((_dragOffset / sheetHeight > 0.35) || velocity > 350) {
          Navigator.maybePop(context);
        }
        _dragOffset = 0.0;
      },
      onVerticalDragCancel: () => _dragOffset = 0.0,
      child: Glass(
        p: p,
        blur: widget.blur,
        radius: NkTokens.radii.squircleSheetVal,
        borderRadius: widget.docked
            ? BorderRadius.vertical(
                top: Radius.circular(NkTokens.radii.squircleSheetVal),
              )
            : null,
        shape: widget.docked
            ? NkTokens.radii.squircleSheetBorder()
            : NkTokens.radii.squircleCardBorder(
                radius: NkTokens.radii.squircleSheetVal,
              ),
        padding: EdgeInsets.fromLTRB(
          widget.fullBleedContent ? 0.0 : 12.0,
          spacing8,
          widget.fullBleedContent ? 0.0 : 12.0,
          widget.removeBottomPadding
              ? MediaQuery.paddingOf(context).bottom
              : (widget.docked
                    ? MediaQuery.paddingOf(context).bottom + spacing16
                    : spacing16),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.docked ? 720 : 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The Drag Handle with Semantics
              Semantics(
                label: 'Dismiss sheet',
                button: true,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 36,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: spacing8),
                  decoration: BoxDecoration(
                    color: p.text3.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),

              // Header Area (Stack for absolute horizontal centering)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.fullBleedContent ? 12.0 : 0.0,
                ),
                child: () {
                  final leadingCount =
                      (widget.onBack != null ||
                          widget.leadingAction != null ||
                          widget.scrollLeadingAction != null)
                      ? 1
                      : 0;
                  final trailingCount = widget.trailingAction != null ? 2 : 1;
                  final maxButtonCount = leadingCount > trailingCount
                      ? leadingCount
                      : trailingCount;
                  final horizontalPadding =
                      (maxButtonCount * NkTokens.touchTarget.minInteractive) +
                      spacing4;

                  return SizedBox(
                    height: NkTokens.touchTarget.minInteractive,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (widget.onBack != null)
                          Positioned(
                            left: 0,
                            child: _HeaderCircleButton(
                              p: p,
                              icon: CupertinoIcons.chevron_left,
                              onTap: widget.onBack!,
                            ),
                          )
                        else if (widget.leadingAction != null)
                          Positioned(left: 0, child: widget.leadingAction!)
                        else if (widget.scrollLeadingAction != null)
                          Positioned(
                            left: 0,
                            child: IgnorePointer(
                              ignoring:
                                  widget.showLargeTitle &&
                                  _leadingOpacity <= 0.05,
                              child: Opacity(
                                opacity: widget.showLargeTitle
                                    ? _leadingOpacity
                                    : 1.0,
                                child: widget.scrollLeadingAction!,
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: Opacity(
                                opacity: widget.showLargeTitle
                                    ? _titleOpacity
                                    : 1.0,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  child: FittedBox(
                                    key: ValueKey<String>(widget.title),
                                    fit: BoxFit.scaleDown,
                                    child: PressableScale(
                                      onTap: () => _handleTitleTap(context),
                                      child: Text(
                                        widget.title.localized(context),
                                        maxLines: 1,
                                        softWrap: false,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: p.text,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.trailingAction != null) ...[
                                widget.trailingAction!,
                                const SizedBox(width: 8),
                              ],
                              _HeaderCircleButton(
                                p: p,
                                icon: NkIcons.close,
                                onTap: () => Navigator.of(context).maybePop(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }(),
              ),
              if (widget.pinnedSubHeader != null) ...[
                const SizedBox(height: spacing8),
                widget.pinnedSubHeader!,
                const SizedBox(height: spacing8),
              ] else
                const SizedBox(height: spacing20),
              Flexible(
                child: Stack(
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.axis == Axis.vertical) {
                          _updateWithOffset(notification.metrics.pixels);
                        }
                        return false;
                      },
                      child: widget.child,
                    ),
                    Positioned(
                      top: widget.topFadeTopOffset,
                      left: 0,
                      right: 0,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 140),
                        opacity: _scrollFadeProgress > 0.02 ? 1.0 : 0.0,
                        child: NkScrollEdgeFade(
                          p: p,
                          height: 20.0,
                          maxSigma: 10.0,
                          scrollProgress: _scrollFadeProgress,
                          enableBlur: widget.blur,
                          showHairlineOnBalanced: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    content = PopScope(
      canPop: widget.canPop ?? (widget.onBack == null),
      onPopInvokedWithResult:
          widget.onPopInvokedWithResult ??
          (didPop, result) {
            if (!didPop && widget.onBack != null) {
              widget.onBack!();
            }
          },
      child: content,
    );

    if (widget.largeText) {
      content = MediaQuery(data: largerTextQuery(context), child: content);
    }

    if (widget.docked) {
      final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
      return AnimatedPadding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top + 10,
          bottom: bottomInset,
        ),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: content,
      );
    }
    return AnimatedPadding(
      padding:
          MediaQuery.viewInsetsOf(context) + const EdgeInsets.all(spacing16),
      duration: const Duration(milliseconds: 100),
      curve: Curves.decelerate,
      child: Center(
        child: Material(type: MaterialType.transparency, child: content),
      ),
    );
  }
}

/// Reusable 48x48 minimum hit target wrapper around a 36x36 visual circle icon button.
class NkCircleIconButton extends StatelessWidget {
  const NkCircleIconButton({
    super.key,
    required this.p,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.semanticsLabel,
    this.iconColor,
    this.iconSize = 20,
    this.circleSize = 36,
    this.backgroundColor,
    this.borderColor,
  });

  final Palette p;
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final String? semanticsLabel;
  final Color? iconColor;
  final double iconSize;
  final double circleSize;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    Widget button = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: NkTokens.touchTarget.minInteractive,
        minHeight: NkTokens.touchTarget.minInteractive,
      ),
      child: Center(
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: Container(
          width: circleSize,
          height: circleSize,
          decoration: BoxDecoration(
            color: backgroundColor ?? p.surface3,
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor ?? p.border.withValues(alpha: 0.5),
              width: NkTokens.borders.hairline,
            ),
          ),
          child: Icon(icon, color: iconColor ?? p.text2, size: iconSize),
        ),
      ),
    );

    if (semanticsLabel != null) {
      button = Semantics(label: semanticsLabel, button: true, child: button);
    }

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }

    return PressableScale(
      onTap: () {
        AppHaptics.tap();
        onTap();
      },
      child: button,
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.p,
    required this.icon,
    required this.onTap,
  });

  final Palette p;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBack = icon == CupertinoIcons.chevron_left;
    final tooltipText = isBack
        ? 'Back'.localized(context)
        : 'Close'.localized(context);
    final semanticsText = isBack
        ? 'Back'.localized(context)
        : 'Close sheet'.localized(context);

    return NkCircleIconButton(
      p: p,
      icon: icon,
      onTap: onTap,
      tooltip: tooltipText,
      semanticsLabel: semanticsText,
    );
  }
}

class AppSheetLargeTitle extends StatelessWidget {
  const AppSheetLargeTitle({
    super.key,
    required this.p,
    required this.title,
    this.extra,
    this.scrollController,
    this.onTap,
  });

  final Palette p;
  final String title;
  final Widget? extra;
  final ScrollController? scrollController;
  final VoidCallback? onTap;

  void _handleTap(BuildContext context) {
    if (onTap != null) {
      onTap!();
      return;
    }
    if (scrollController?.hasClients == true) {
      scrollController!.animateTo(
        0.0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      NkHaptics.selection();
      return;
    }
    final primary = PrimaryScrollController.maybeOf(context);
    if (primary?.hasClients == true) {
      primary!.animateTo(
        0.0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      NkHaptics.selection();
      return;
    }
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable?.position.hasContentDimensions == true) {
      scrollable!.position.animateTo(
        0.0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      NkHaptics.selection();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget titleWidget(double opacity) => Opacity(
      opacity: opacity,
      child: Padding(
        padding: const EdgeInsets.only(bottom: spacing16),
        child: PressableScale(
          onTap: () => _handleTap(context),
          child: Text(
            title,
            style: TextStyle(
              color: p.text,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (scrollController != null)
          AnimatedBuilder(
            animation: scrollController!,
            builder: (context, _) {
              final offset = scrollController!.hasClients
                  ? scrollController!.offset
                  : AppScrollState.get('settings_root');
              final opacity = (1.0 - (offset / 40)).clamp(0.0, 1.0);
              return titleWidget(opacity);
            },
          )
        else
          titleWidget(1.0),
        if (extra != null) ...[extra!, const SizedBox(height: spacing16)],
      ],
    );
  }
}
