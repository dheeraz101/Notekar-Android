import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/widgets/design_system/nk_list_tile.dart';

/// Centralized Inset Grouped Card container for NoteKar.
///
/// Unifies and replaces previous split implementations (`SettingsGroup`,
/// `HigGroupedCard`, and ad-hoc containers).
///
/// Standardized on:
/// - Radius: [NkRadii.card] (28pt)
/// - Surface: [Palette.surface2]
/// - Border: [Palette.border] hairline
/// - Dividers: Inset hairline dividers aligned to content text
class NkCard extends StatelessWidget {
  const NkCard({
    super.key,
    required this.p,
    required this.children,
    this.title,
    this.description,
    this.actionText,
    this.onAction,
    this.showDividers = true,
    this.dividerIndent,
    this.margin = const EdgeInsets.symmetric(horizontal: 0.0, vertical: 6.0),
    this.padding,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
  }) : child = null;

  const NkCard.container({
    super.key,
    required this.p,
    required this.child,
    this.title,
    this.description,
    this.actionText,
    this.onAction,
    this.margin = const EdgeInsets.symmetric(horizontal: 0.0, vertical: 6.0),
    this.padding,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
  }) : children = const [],
       showDividers = false,
       dividerIndent = null;

  final Palette p;
  final List<Widget> children;
  final Widget? child;
  final String? title;
  final String? description;
  final String? actionText;
  final VoidCallback? onAction;
  final bool showDividers;
  final double? dividerIndent;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty &&
        child == null &&
        title == null &&
        description == null) {
      return const SizedBox.shrink();
    }

    final hasHeader = title != null || (actionText != null && onAction != null);

    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader)
            Padding(
              padding: const EdgeInsets.only(
                left: 4.0,
                right: 4.0,
                bottom: 8.0,
                top: 4.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (title != null)
                    Text(
                      title!.toUpperCase(),
                      style: NkTokens.typography
                          .caption(p.text3)
                          .copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                    ),
                  if (actionText != null && onAction != null)
                    GestureDetector(
                      onTap: onAction,
                      behavior: HitTestBehavior.opaque,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 8.0,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            actionText!,
                            style: NkTokens.typography
                                .footnote(p.accent)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (children.isNotEmpty || child != null)
            Container(
              clipBehavior: clipBehavior,
              padding: padding,
              decoration: BoxDecoration(
                color: p.surface2,
                borderRadius: borderRadius ?? NkTokens.radii.cardGrouped,
                border: Border.all(
                  color: p.border.withValues(
                    alpha: p.name == 'amoled'
                        ? 0.45
                        : (p.name == 'light' ? 0.35 : 0.40),
                  ),
                  width: NkTokens.borders.hairline,
                ),
                boxShadow: p.name == 'light'
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child:
                  child ??
                  Builder(
                    builder: (context) {
                      if (!showDividers || children.length <= 1) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: children,
                        );
                      }

                      final effectiveIndent =
                          dividerIndent ??
                          (children.any(
                                (c) =>
                                    c is NkListTile &&
                                    (c.icon != null || c.customIcon != null),
                              )
                              ? NkSpacing.defaultDividerIndent
                              : 16.0);
                      final dividedChildren = <Widget>[];
                      for (int i = 0; i < children.length; i++) {
                        dividedChildren.add(children[i]);
                        if (i < children.length - 1) {
                          dividedChildren.add(
                            Divider(
                              height: 0.5,
                              thickness: 0.5,
                              color: p.border.withValues(alpha: 0.4),
                              indent: effectiveIndent,
                            ),
                          );
                        }
                      }
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: dividedChildren,
                      );
                    },
                  ),
            ),
          if (description != null)
            Padding(
              padding: const EdgeInsets.only(left: 6.0, right: 6.0, top: 6.0),
              child: Text(
                description!,
                style: NkTokens.typography
                    .footnote(p.text3)
                    .copyWith(height: 1.35),
              ),
            ),
        ],
      ),
    );
  }
}
