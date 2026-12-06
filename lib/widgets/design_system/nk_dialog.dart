import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/widgets/design_system/nk_button.dart';

/// Shows an [NkAlertDialog] with Apple HIG frosted 28pt squircle styling.
Future<T?> showNkDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: builder,
  );
}

/// Standardized 28pt ContinuousSquircleBorder frosted alert dialog with
/// [NkButton] (`isPill: true`) actions.
class NkAlertDialog extends StatelessWidget {
  const NkAlertDialog({
    super.key,
    required this.p,
    required this.title,
    this.message,
    this.content,
    this.icon,
    this.actions = const [],
  });

  final Palette p;
  final String title;
  final String? message;
  final Widget? content;
  final Widget? icon;
  final List<NkButton> actions;

  @override
  Widget build(BuildContext context) {
    final shape = ContinuousSquircleBorder(
      borderRadius: BorderRadius.circular(28.0),
      side: BorderSide(
        color: p.border.withValues(alpha: NkTokens.borders.standard),
        width: NkTokens.borders.hairline,
      ),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 24.0,
        vertical: 24.0,
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400.0),
            padding: NkTokens.spacing.dialogPadding,
            decoration: ShapeDecoration(
              color: p.surface.withValues(alpha: 0.92),
              shape: shape,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (icon != null) ...[
                  Center(child: icon!),
                  const SizedBox(height: 12.0),
                ],
                Text(
                  title,
                  style: NkTokens.typography
                      .title3(p.text)
                      .copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                if (message != null && message!.isNotEmpty) ...[
                  const SizedBox(height: 8.0),
                  Text(
                    message!,
                    style: NkTokens.typography.subheadline(p.text2),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (content != null) ...[
                  const SizedBox(height: 14.0),
                  content!,
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 20.0),
                  Row(
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10.0),
                        Expanded(child: actions[i]),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NkActionSheetItem {
  const NkActionSheetItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isDestructive;
}

/// Shows an [NkActionSheet] as a modal bottom sheet.
Future<T?> showNkActionSheet<T>({
  required BuildContext context,
  required Palette p,
  String? title,
  String? message,
  required List<NkActionSheetItem> items,
  String cancelLabel = 'Cancel',
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => NkActionSheet(
      p: p,
      title: title,
      message: message,
      items: items,
      cancelLabel: cancelLabel,
    ),
  );
}

/// Apple HIG 28pt ContinuousSquircleBorder frosted action sheet.
class NkActionSheet extends StatelessWidget {
  const NkActionSheet({
    super.key,
    required this.p,
    this.title,
    this.message,
    required this.items,
    this.cancelLabel = 'Cancel',
  });

  final Palette p;
  final String? title;
  final String? message;
  final List<NkActionSheetItem> items;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    final shape = ContinuousSquircleBorder(
      borderRadius: BorderRadius.circular(28.0),
      side: BorderSide(
        color: p.border.withValues(alpha: NkTokens.borders.standard),
        width: NkTokens.borders.hairline,
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12.0, 0, 12.0, 12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipPath(
              clipper: ShapeBorderClipper(shape: shape),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  decoration: ShapeDecoration(
                    color: p.surface.withValues(alpha: 0.92),
                    shape: shape,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null || message != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16.0,
                            14.0,
                            16.0,
                            10.0,
                          ),
                          child: Column(
                            children: [
                              if (title != null)
                                Text(
                                  title!,
                                  style: NkTokens.typography
                                      .footnote(p.text2)
                                      .copyWith(fontWeight: FontWeight.w600),
                                  textAlign: TextAlign.center,
                                ),
                              if (message != null) ...[
                                const SizedBox(height: 4.0),
                                Text(
                                  message!,
                                  style: NkTokens.typography.caption(p.text3),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        ),
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0 || title != null || message != null)
                          Divider(
                            height: 0.5,
                            thickness: 0.5,
                            color: p.border.withValues(
                              alpha: NkTokens.borders.subtle,
                            ),
                          ),
                        InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).pop();
                            items[i].onTap();
                          },
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 52.0),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                              vertical: 12.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (items[i].icon != null) ...[
                                  Icon(
                                    items[i].icon,
                                    size: 20.0,
                                    color: items[i].isDestructive
                                        ? p.red
                                        : p.accent,
                                  ),
                                  const SizedBox(width: 10.0),
                                ],
                                Text(
                                  items[i].label,
                                  style: NkTokens.typography
                                      .body(
                                        items[i].isDestructive
                                            ? p.red
                                            : p.accent,
                                      )
                                      .copyWith(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            NkButton.secondary(
              p: p,
              label: cancelLabel,
              fullWidth: true,
              isPill: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standardized Apple HIG popup menu with ContinuousSquircleBorder.
class NkPopupMenu<T> extends StatelessWidget {
  const NkPopupMenu({
    super.key,
    required this.p,
    required this.itemBuilder,
    required this.onSelected,
    this.icon,
    this.tooltip,
    this.child,
  });

  final Palette p;
  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T> onSelected;
  final Widget? icon;
  final String? tooltip;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      itemBuilder: itemBuilder,
      onSelected: (value) {
        HapticFeedback.selectionClick();
        onSelected(value);
      },
      tooltip: tooltip,
      color: p.surface,
      elevation: 8,
      shape: ContinuousSquircleBorder(
        borderRadius: BorderRadius.circular(18.0),
        side: BorderSide(
          color: p.border.withValues(alpha: NkTokens.borders.standard),
          width: NkTokens.borders.hairline,
        ),
      ),
      icon: icon,
      child: child,
    );
  }
}
