import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/design_system/design_system.dart';

Future<bool> showFeatureConflictDialog(
  BuildContext context, {
  required Palette p,
  required String title,
  required String message,
  required String confirmLabel,
  IconData icon = CupertinoIcons.info,
  Color? iconColor,
}) async {
  HapticFeedback.lightImpact();
  final result = await showNkDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return NkAlertDialog(
        p: p,
        icon: Icon(icon, color: iconColor ?? p.accent, size: 28),
        title: title.localized(dialogContext),
        message: message.localized(dialogContext),
        actions: [
          NkButton.ghost(
            p: p,
            label: 'Cancel'.localized(dialogContext),
            isPill: true,
            onPressed: () {
              HapticFeedback.selectionClick();
              Navigator.of(dialogContext).pop(false);
            },
          ),
          NkButton.primary(
            p: p,
            label: confirmLabel.localized(dialogContext),
            isPill: true,
            onPressed: () {
              HapticFeedback.mediumImpact();
              Navigator.of(dialogContext).pop(true);
            },
          ),
        ],
      );
    },
  );
  return result ?? false;
}
