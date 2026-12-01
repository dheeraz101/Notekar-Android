import 'package:flutter/material.dart';
import 'package:notekar/theme/app_tokens.dart';

/// Displays an Apple HIG-styled modal peek sheet backed by [NkPeekSheet].
///
/// The sheet starts at [initialChildSize] (default `0.4`), can be dragged
/// down to [minChildSize] (`0.15`) or expanded to [maxChildSize] (`0.95`),
/// and snaps to detents when [snap] is `true`.
Future<T?> showNkPeekSheet<T>({
  required BuildContext context,
  required Widget Function(
    BuildContext context,
    ScrollController scrollController,
  )
  builder,
  double initialChildSize = 0.4,
  double minChildSize = 0.15,
  double maxChildSize = 0.95,
  bool snap = true,
  List<double>? snapSizes,
  Color? backgroundColor,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useRootNavigator: useRootNavigator,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => NkPeekSheet(
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      snap: snap,
      snapSizes: snapSizes,
      backgroundColor: backgroundColor,
      builder: builder,
    ),
  );
}

/// A draggable, snappable modal peek sheet with a continuous squircle top
/// border and a centered drag handle.
class NkPeekSheet extends StatelessWidget {
  const NkPeekSheet({
    super.key,
    required this.builder,
    this.initialChildSize = 0.4,
    this.minChildSize = 0.15,
    this.maxChildSize = 0.95,
    this.snap = true,
    this.snapSizes,
    this.backgroundColor,
  });

  final Widget Function(BuildContext context, ScrollController scrollController)
  builder;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;
  final bool snap;
  final List<double>? snapSizes;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sheetColor = backgroundColor ?? colorScheme.surface;

    return DraggableScrollableSheet(
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      snap: snap,
      snapSizes: snapSizes,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: sheetColor,
          shape: NkTokens.radii.squircleSheetBorder(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Semantics(
                label: 'Drag handle',
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: Container(
                      key: const ValueKey('nk_peek_sheet_drag_handle'),
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.35,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(child: builder(context, scrollController)),
            ],
          ),
        );
      },
    );
  }
}
