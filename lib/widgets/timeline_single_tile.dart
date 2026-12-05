import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/dialogs/note_preview_sheet.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/category_service.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/utils/tag_service.dart';
import 'package:notekar/widgets/expandable_timeline_note.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:notekar/widgets/swipeable_card_bed.dart';
import 'package:notekar/widgets/timeline_media_attachment_card.dart';
import 'package:notekar/widgets/timeline_voice_player_pill.dart';

class TimelineSingleTile extends StatelessWidget {
  const TimelineSingleTile({
    super.key,
    required this.p,
    required this.moment,
    required this.onEditNote,
    required this.onDelete,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.singleNumber,
    this.isFirst = false,
    this.isLast = false,
    this.compact = false,
    this.rainbowCards = false,
    this.isImageCollapsed = false,
    this.onToggleImageCollapse,
    this.isVoiceCollapsed = false,
    this.onToggleVoiceCollapse,
    this.previewItems,
    this.initialPreviewIndex,
  });

  final Palette p;
  final Moment moment;
  final VoidCallback onEditNote;
  final VoidCallback onDelete;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final String? singleNumber;
  final bool isFirst;
  final bool isLast;
  final bool compact;
  final bool rainbowCards;
  final bool isImageCollapsed;
  final VoidCallback? onToggleImageCollapse;
  final bool isVoiceCollapsed;
  final VoidCallback? onToggleVoiceCollapse;
  final List<NotePreviewItem>? previewItems;
  final int? initialPreviewIndex;

  @override
  Widget build(BuildContext context) {
    final isGodMode =
        moment.note.trim() == 'Access granted' ||
        moment.note.contains('God Mode Unlocked') ||
        moment.note.contains('#godmode') ||
        moment.note.toLowerCase().contains('sovereign access granted');
    final hasNote = moment.note.trim().isNotEmpty;
    final hasMedia =
        moment.voicePaths.isNotEmpty ||
        (moment.imagePath != null && moment.imagePath!.trim().isNotEmpty);
    final color = momentColor(p, moment.type);
    final cat = moment.category ?? 'Moment';
    final meta = getCategoryMeta(cat, p);

    final tileRadius = BorderRadius.circular(compact ? 12 : 20);

    void openSinglePreview() {
      final defaultTitle = moment.note.isNotEmpty
          ? 'Moment Note'
          : (moment.voicePaths.isNotEmpty ? 'Voice Memo' : 'Photo Note');
      NotePreviewSheet.show(
        context,
        p: p,
        note: moment.note,
        title: moment.category ?? defaultTitle,
        category: moment.category,
        dateStr: formatMomentDateTime(moment.timestamp),
        imagePath: moment.imagePath,
        voicePath: moment.voicePath,
        voiceDurationMs: moment.voiceDurationMs,
        voicePaths: moment.voicePaths,
        items: previewItems,
        initialIndex: initialPreviewIndex ?? 0,
        onEdit: onEditNote,
      );
    }

    final nodeSize = isGodMode
        ? (compact ? 18.0 : 22.0)
        : (moment.type == 'single' && singleNumber != null
              ? (compact ? 18.0 : 22.0)
              : (compact ? 9.0 : 12.0));
    final topHeaderCenter = compact ? 14.5 : 20.0;
    final topRailHeight = (topHeaderCenter - (nodeSize / 2)).clamp(0.0, 50.0);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Vertical Timeline Rail & Node (Continuous unbroken line)
          SizedBox(
            width: compact ? 20 : 28,
            child: Column(
              children: [
                // Top rail segment (connects flush to top edge, fixed height to align node with card header)
                SizedBox(
                  height: topRailHeight,
                  child: isFirst
                      ? const SizedBox()
                      : Center(
                          child: Container(
                            width: 1.5,
                            color: p.border.withValues(alpha: 0.5),
                          ),
                        ),
                ),
                // Timeline Node (Solid opaque background, completely isolating from line)
                Container(
                  width: nodeSize,
                  height: nodeSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isGodMode ? const Color(0xFFFFD700) : p.surface2,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isGodMode ? const Color(0xFFFFC107) : color,
                      width: compact ? 1.2 : 1.5,
                    ),
                  ),
                  child: isGodMode
                      ? Text(
                          'D',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: compact ? 10.5 : 12.0,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : (moment.type == 'single' && singleNumber != null
                            ? Text(
                                singleNumber!.localizedDigits(context),
                                style: TextStyle(
                                  color: color,
                                  fontSize: compact ? 10.0 : 11.5,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              )
                            : Container(
                                width: compact ? 3.5 : 5,
                                height: compact ? 3.5 : 5,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              )),
                ),
                // Bottom rail segment (starts below node and stretches to bottom of card)
                Expanded(
                  child: isLast
                      ? const SizedBox()
                      : Center(
                          child: Container(
                            width: 1.5,
                            color: p.border.withValues(alpha: 0.5),
                          ),
                        ),
                ),
              ],
            ),
          ),

          SizedBox(width: compact ? 6 : 8),

          // Content Bubble
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: compact ? 1.5 : 3),
              child: SwipeableCardBed(
                key: ValueKey('single-${moment.id}'),
                borderRadius: tileRadius,
                deleteColor: p.red,
                editColor: p.accent,
                deleteLabel: 'Delete',
                editLabel: 'Note',
                actionIconSize: compact ? 19 : 21,
                actionFontSize: compact ? 11.5 : 12.5,
                enabled: !isGodMode,
                onDelete: onDelete,
                onEdit: onEditNote,
                child: PressableScale(
                  onTap:
                      onTap ??
                      ((hasNote || hasMedia) ? openSinglePreview : onEditNote),
                  onLongPress: onLongPress,
                  child: ClipRRect(
                    borderRadius: tileRadius,
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? p.surface3
                            : (rainbowCards
                                  ? Color.alphaBlend(
                                      meta.color.withValues(alpha: 0.12),
                                      p.surface2,
                                    )
                                  : p.surface2),
                        borderRadius: tileRadius,
                        border: Border.all(
                          color: selected
                              ? p.accent.withValues(alpha: 0.4)
                              : (rainbowCards
                                    ? meta.color.withValues(alpha: 0.35)
                                    : p.border.withValues(alpha: 0.55)),
                        ),
                      ),
                      child: Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              compact ? 12.5 : 15.5,
                              compact ? 5 : 8,
                              compact ? 9 : 12,
                              compact ? 5 : 8,
                            ),
                            child: isGodMode
                                ? Row(
                                    children: [
                                      Text(
                                        datePretty(moment.timestamp),
                                        style: TextStyle(
                                          color: p.text,
                                          fontSize: compact ? 11.5 : 12.5,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: compact ? 6 : 8),
                                      Text(
                                        '•',
                                        style: TextStyle(
                                          color: p.text3,
                                          fontSize: compact ? 10 : 12,
                                        ),
                                      ),
                                      SizedBox(width: compact ? 6 : 8),
                                      Expanded(
                                        child: Text(
                                          'Access granted',
                                          style: TextStyle(
                                            color: p.text,
                                            fontSize: compact ? 11.5 : 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Top Row: Time, Bullet, Category Badge, Spacer, Action Button
                                      Row(
                                        children: [
                                          Text(
                                            timeOnly(moment.timestamp),
                                            style: TextStyle(
                                              color: p.text,
                                              fontSize: compact ? 12.0 : 13.5,
                                              fontWeight: FontWeight.w700,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: compact ? 6 : 8),
                                          Text(
                                            '•',
                                            style: TextStyle(
                                              color: p.text3,
                                              fontSize: compact ? 11 : 13,
                                            ),
                                          ),
                                          SizedBox(width: compact ? 6 : 8),
                                          if (moment.category != null &&
                                              moment.category!
                                                  .trim()
                                                  .isNotEmpty) ...[
                                            _SingleCategoryBadge(
                                              p: p,
                                              category: moment.category!,
                                              compact: compact,
                                            ),
                                            SizedBox(width: compact ? 5 : 7),
                                          ],
                                          const Spacer(),
                                          PressableScale(
                                            onTap: onEditNote,
                                            child: SizedBox(
                                              width: NkTokens
                                                  .touchTarget
                                                  .minInteractive,
                                              height: NkTokens
                                                  .touchTarget
                                                  .minInteractive,
                                              child: Center(
                                                child: Icon(
                                                  hasNote
                                                      ? Icons.edit_rounded
                                                      : Icons.add_rounded,
                                                  size: compact ? 14 : 16,
                                                  color: p.text3,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Text Note & Tags below top row
                                      if (hasNote) ...[
                                        const SizedBox(height: 5),
                                        GestureDetector(
                                          onTap: openSinglePreview,
                                          behavior: HitTestBehavior.opaque,
                                          child: Builder(
                                            builder: (ctx) {
                                              final rawTags =
                                                  NoteTagExtractor.extractHashtags(
                                                    moment.note,
                                                  );
                                              final momentCat =
                                                  (moment.category ?? '')
                                                      .toLowerCase()
                                                      .trim();
                                              final tags = rawTags
                                                  .where((t) {
                                                    final cleanT = t
                                                        .toLowerCase()
                                                        .replaceAll('#', '')
                                                        .trim();
                                                    return cleanT != momentCat;
                                                  })
                                                  .toSet()
                                                  .toList();
                                              final clean =
                                                  NoteTagExtractor.cleanBodyText(
                                                    moment.note,
                                                  );
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (clean.isNotEmpty)
                                                    ExpandableTimelineNote(
                                                      text: clean,
                                                      p: p,
                                                      compact: compact,
                                                      collapsedMaxLines: compact
                                                          ? 2
                                                          : 4,
                                                      style: TextStyle(
                                                        color: p.text2,
                                                        fontSize: compact
                                                            ? 13.5
                                                            : 15.5,
                                                        height: 1.42,
                                                        letterSpacing: -0.18,
                                                      ),
                                                    ),
                                                  if (tags.isNotEmpty) ...[
                                                    if (clean.isNotEmpty)
                                                      const SizedBox(height: 5),
                                                    Wrap(
                                                      spacing: 5,
                                                      runSpacing: 4,
                                                      children: tags.map((t) {
                                                        final actTag = TagService
                                                            .instance
                                                            .findActivityTag(t);
                                                        return Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 7.0,
                                                                vertical: 2.5,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: p.surface3,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  7,
                                                                ),
                                                            border: Border.all(
                                                              color: p.border
                                                                  .withValues(
                                                                    alpha: 0.5,
                                                                  ),
                                                              width: 0.7,
                                                            ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Icon(
                                                                actTag?.icon ??
                                                                    CupertinoIcons
                                                                        .tag_fill,
                                                                size: 11.5,
                                                                color: p.accent,
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Text(
                                                                actTag?.label ??
                                                                    TagService.stripHash(
                                                                      t,
                                                                    ),
                                                                style: TextStyle(
                                                                  color:
                                                                      p.text2,
                                                                  fontSize:
                                                                      11.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      }).toList(),
                                                    ),
                                                  ],
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                      ],

                                      // Combined collapsed voice & photo pills on same line
                                      if (isVoiceCollapsed &&
                                          isImageCollapsed &&
                                          moment.voicePaths.isNotEmpty &&
                                          moment.imagePath != null &&
                                          moment.imagePath!.trim().isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 6.0,
                                          ),
                                          child: Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              TimelineVoicePlayerPill.buildCollapsedPill(
                                                p: p,
                                                count: moment.voicePaths.length,
                                                onToggleCollapse:
                                                    onToggleVoiceCollapse,
                                                compact: compact,
                                              ),
                                              TimelineMediaAttachmentCard.buildCollapsedPill(
                                                p: p,
                                                imagePath: moment.imagePath,
                                                onToggleCollapse:
                                                    onToggleImageCollapse,
                                                compact: compact,
                                              ),
                                            ],
                                          ),
                                        )
                                      else ...[
                                        // Voice Notes below text
                                        if (isVoiceCollapsed &&
                                            moment.voicePaths.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 6.0,
                                            ),
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child:
                                                  TimelineVoicePlayerPill.buildCollapsedPill(
                                                    p: p,
                                                    count: moment
                                                        .voicePaths
                                                        .length,
                                                    onToggleCollapse:
                                                        onToggleVoiceCollapse,
                                                    compact: compact,
                                                  ),
                                            ),
                                          )
                                        else if (moment.voicePaths.isNotEmpty)
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (onToggleVoiceCollapse != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 6.0,
                                                        bottom: 2.0,
                                                      ),
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: PressableScale(
                                                      onTap: () {
                                                        HapticFeedback.selectionClick();
                                                        onToggleVoiceCollapse
                                                            ?.call();
                                                      },
                                                      child: Container(
                                                        height: compact
                                                            ? 26
                                                            : 28,
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 9,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: p.surface3
                                                              .withValues(
                                                                alpha: 0.55,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                compact ? 8 : 9,
                                                              ),
                                                          border: Border.all(
                                                            color: p.border
                                                                .withValues(
                                                                  alpha: 0.45,
                                                                ),
                                                            width: 0.8,
                                                          ),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Icon(
                                                              CupertinoIcons
                                                                  .mic_fill,
                                                              size: compact
                                                                  ? 12
                                                                  : 13,
                                                              color: p.accent,
                                                            ),
                                                            const SizedBox(
                                                              width: 5,
                                                            ),
                                                            Text(
                                                              '${moment.voicePaths.length} Voice Memo${moment.voicePaths.length > 1 ? "s" : ""}',
                                                              style: TextStyle(
                                                                color: p.text2,
                                                                fontSize:
                                                                    compact
                                                                    ? 10.5
                                                                    : 11.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 4,
                                                            ),
                                                            Icon(
                                                              CupertinoIcons
                                                                  .chevron_up,
                                                              size: compact
                                                                  ? 10
                                                                  : 11,
                                                              color: p.text3,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              for (final vp
                                                  in moment.voicePaths) ...[
                                                const SizedBox(height: 5),
                                                TimelineVoicePlayerPill(
                                                  p: p,
                                                  voicePath: vp,
                                                  durationMs:
                                                      moment.voiceDurationMs ??
                                                      0,
                                                  compact: compact,
                                                ),
                                              ],
                                            ],
                                          ),

                                        // Photo below voice note
                                        if (moment.imagePath != null) ...[
                                          const SizedBox(height: 6),
                                          TimelineMediaAttachmentCard(
                                            p: p,
                                            imagePath: moment.imagePath!,
                                            isCollapsed: isImageCollapsed,
                                            onToggleCollapse:
                                                onToggleImageCollapse,
                                            compact: compact,
                                          ),
                                        ],
                                      ],
                                    ],
                                  ),
                          ),
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            width: 3.5,
                            child: Container(
                              color: isGodMode
                                  ? const Color(0xFFFFC107)
                                  : meta.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SingleCategoryBadge extends StatelessWidget {
  const _SingleCategoryBadge({
    required this.p,
    required this.category,
    required this.compact,
  });

  final Palette p;
  final String category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final meta = getCategoryMeta(category, p);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5 : 7,
        vertical: compact ? 1.5 : 2.5,
      ),
      decoration: BoxDecoration(
        color: meta.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: meta.color.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: compact ? 11.5 : 13.0, color: meta.color),
          const SizedBox(width: 4.5),
          Text(
            category,
            style: TextStyle(
              color: meta.color,
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
