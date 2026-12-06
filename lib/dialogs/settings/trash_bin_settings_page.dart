import 'package:flutter/cupertino.dart';
import 'package:notekar/dialogs/reset_sheets.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/common_elements.dart';
import 'package:notekar/widgets/design_system/design_system.dart';
import 'package:notekar/widgets/ios_emoji_text.dart';

class TrashBinSettingsPage {
  static List<Widget> buildSlivers({
    required BuildContext context,
    required Palette p,
    required List<Moment> trash,
    required VoidCallback onRestoreAllTrash,
    required VoidCallback onClearTrash,
    required ValueChanged<int> onRestoreTrashMoment,
    required ValueChanged<int> onDeleteTrashPermanent,
  }) {
    return [
      if (trash.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
            child: Row(
              children: [
                Expanded(
                  child: NkButton.secondary(
                    p: p,
                    label: 'Restore All'.localized(context),
                    icon: CupertinoIcons.arrow_counterclockwise,
                    isPill: true,
                    onPressed: () async {
                      final confirmed = await showIosConfirmSheet(
                        context,
                        p: p,
                        title: 'Restore All Moments?',
                        message:
                            'This will return all items currently in the trash to your history.',
                        confirmLabel: 'Restore All',
                        icon: CupertinoIcons.arrow_counterclockwise,
                      );
                      if (confirmed) {
                        onRestoreAllTrash();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NkButton.destructive(
                    p: p,
                    label: 'Empty Trash'.localized(context),
                    icon: CupertinoIcons.trash_fill,
                    isPill: true,
                    onPressed: () async {
                      final confirmed = await showIosConfirmSheet(
                        context,
                        p: p,
                        title: 'Empty Trash?',
                        message:
                            'Permanently delete all trash? This cannot be undone.',
                        confirmLabel: 'Empty',
                        isDestructive: true,
                        icon: CupertinoIcons.trash_fill,
                      );
                      if (confirmed) {
                        onClearTrash();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ...() {
        if (trash.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: HIGEmptyState(
                p: p,
                icon: CupertinoIcons.trash,
                title: 'Trash is Empty',
                message: 'Deleted moments will appear here for 30 days.',
              ),
            ),
          ];
        }

        return [
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final moment = trash[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surface2,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.border.withValues(alpha: 0.6)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: momentColor(
                            p,
                            moment.type,
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Icon(
                          momentIcon(moment.type),
                          color: momentColor(p, moment.type),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  timeOnly(moment.timestamp),
                                  style: TextStyle(
                                    color: p.text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  moment.date,
                                  style: TextStyle(
                                    color: p.text3,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            if (moment.note.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              IosEmojiText(
                                moment.note,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.text2, fontSize: 13),
                              ),
                            ],
                          ],
                        ),
                      ),
                      NkIconButton(
                        p: p,
                        icon: CupertinoIcons.arrow_counterclockwise,
                        iconColor: p.text2,
                        iconSize: 20,
                        onPressed: () => onRestoreTrashMoment(moment.id),
                      ),
                      NkIconButton(
                        p: p,
                        icon: CupertinoIcons.trash_fill,
                        iconColor: p.text2,
                        iconSize: 20,
                        isDestructive: true,
                        onPressed: () async {
                          final confirmed = await showIosConfirmSheet(
                            context,
                            p: p,
                            title: 'Delete Permanently?',
                            message: 'This moment will be erased forever.',
                            confirmLabel: 'Delete',
                            isDestructive: true,
                            icon: CupertinoIcons.trash_fill,
                          );
                          if (confirmed) {
                            onDeleteTrashPermanent(moment.id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: trash.length),
          ),
        ];
      }(),
      const SliverPadding(padding: EdgeInsets.only(bottom: 48)),
    ];
  }
}
