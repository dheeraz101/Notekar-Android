import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:notekar/dialogs/app_sheet.dart';
import 'package:notekar/dialogs/reset_sheets.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/design_system/nk_button.dart';
import 'package:notekar/widgets/design_system/nk_empty_state.dart';
import 'package:notekar/widgets/ios_emoji_text.dart';

class RecentlyDeletedDialog extends StatefulWidget {
  const RecentlyDeletedDialog({
    super.key,
    required this.p,
    required this.trashEntries,
    required this.onRestoreMoment,
    required this.onRestoreAll,
    required this.onDeletePermanent,
    required this.onClearTrash,
    this.blur = false,
  });

  final Palette p;
  final List<Moment> trashEntries;
  final Future<void> Function(int id) onRestoreMoment;
  final Future<void> Function() onRestoreAll;
  final Future<void> Function(int id) onDeletePermanent;
  final Future<void> Function() onClearTrash;
  final bool blur;

  @override
  State<RecentlyDeletedDialog> createState() => _RecentlyDeletedDialogState();
}

class _RecentlyDeletedDialogState extends State<RecentlyDeletedDialog> {
  late List<Moment> _trash;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _trash = List.from(widget.trashEntries);
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _confirmRestoreAll() async {
    final confirmed = await showIosConfirmSheet(
      context,
      p: widget.p,
      title: 'Restore All Moments?'.localized(context),
      message:
          'This will return all items currently in the trash to your history.'
              .localized(context),
      confirmLabel: 'Restore All'.localized(context),
      icon: Icons.restore_rounded,
    );

    if (confirmed == true) {
      await widget.onRestoreAll();
      if (!mounted) return;
      setState(() => _trash.clear());
    }
  }

  Future<void> _confirmEmptyTrash() async {
    final confirmed = await showIosConfirmSheet(
      context,
      p: widget.p,
      title: 'Empty Trash?'.localized(context),
      message:
          'This will permanently delete all moments in the trash. This action cannot be undone.'
              .localized(context),
      confirmLabel: 'Empty Trash'.localized(context),
      isDestructive: true,
      icon: Icons.delete_forever_rounded,
    );

    if (confirmed == true) {
      AppHaptics.heavy();
      await widget.onClearTrash();
      if (!mounted) return;
      setState(() => _trash.clear());
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;

    return AppSheet(
      p: p,
      title: 'Trash Bin'.localized(context),
      blur: widget.blur,
      docked: true,
      onBack: () => Navigator.pop(context),
      controller: _scrollController,
      showLargeTitle: false,
      removeBottomPadding: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 410),
        height: math.min(MediaQuery.sizeOf(context).height * 0.75, 680),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (_trash.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16, top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: NkButton.secondary(
                          p: p,
                          label: 'Restore All'.localized(context),
                          icon: Icons.restore_rounded,
                          onPressed: _confirmRestoreAll,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: NkButton.destructive(
                          p: p,
                          label: 'Empty Trash'.localized(context),
                          icon: Icons.delete_forever_rounded,
                          onPressed: _confirmEmptyTrash,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (_trash.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: NkEmptyState(
                  p: p,
                  icon: Icons.delete_outline_rounded,
                  title: 'Trash is Empty'.localized(context),
                  description: 'Deleted moments will appear here for 30 days.'
                      .localized(context),
                  iconColor: p.text3,
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final moment = _trash[index];
                  final formattedTime = timeOnly(moment.timestamp);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.surface2,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: p.border.withValues(alpha: 0.6),
                        ),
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
                                      formattedTime,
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
                                    style: TextStyle(
                                      color: p.text2,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Restore'.localized(context),
                            icon: Icon(
                              Icons.restore_rounded,
                              color: p.text2,
                              size: 20,
                            ),
                            onPressed: () async {
                              await widget.onRestoreMoment(moment.id);
                              if (!mounted) return;
                              setState(() {
                                _trash.removeWhere((m) => m.id == moment.id);
                              });
                            },
                          ),
                          IconButton(
                            tooltip: 'Delete Permanently'.localized(context),
                            icon: Icon(
                              Icons.delete_forever_rounded,
                              color: p.text2,
                              size: 20,
                            ),
                            onPressed: () async {
                              final confirmed = await showIosConfirmSheet(
                                context,
                                p: widget.p,
                                title: 'Delete Permanently?'.localized(context),
                                message: 'This moment will be erased forever.'
                                    .localized(context),
                                confirmLabel: 'Delete'.localized(context),
                                isDestructive: true,
                                icon: Icons.delete_forever_rounded,
                              );
                              if (confirmed == true) {
                                await widget.onDeletePermanent(moment.id);
                                if (!mounted) return;
                                setState(() {
                                  _trash.removeWhere((m) => m.id == moment.id);
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }, childCount: _trash.length),
              ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
          ],
        ),
      ),
    );
  }
}
