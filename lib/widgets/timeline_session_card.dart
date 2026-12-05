import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/dialogs/note_preview_sheet.dart';
import 'package:notekar/models/goal.dart';
import 'package:notekar/models/history_timeline_models.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/category_service.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/utils/tag_service.dart';
import 'package:notekar/widgets/expandable_timeline_note.dart';
import 'package:notekar/widgets/nk_anchored_context_menu.dart';
import 'package:notekar/widgets/nk_peek_sheet.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:notekar/widgets/swipeable_card_bed.dart';
import 'package:notekar/widgets/timeline_media_attachment_card.dart';
import 'package:notekar/widgets/timeline_voice_player_pill.dart';

class TimelineSessionCard extends StatelessWidget {
  const TimelineSessionCard({
    super.key,
    required this.p,
    required this.session,
    required this.onEditNote,
    required this.onDeleteSession,
    this.onEndSession,
    this.onTapCard,
    this.onLongPressCard,
    this.selected = false,
    this.compact = false,
    this.rainbowCards = false,
    this.isOngoing,
    this.goals,
    this.isImageCollapsed = false,
    this.onToggleImageCollapse,
    this.isVoiceCollapsed = false,
    this.onToggleVoiceCollapse,
    this.previewItems,
    this.initialPreviewIndex,
  });

  final Palette p;
  final TimelineSessionItem session;
  final VoidCallback onEditNote;
  final VoidCallback onDeleteSession;
  final VoidCallback? onEndSession;
  final VoidCallback? onTapCard;
  final VoidCallback? onLongPressCard;
  final bool selected;
  final bool compact;
  final bool rainbowCards;
  final bool? isOngoing;
  final List<Goal>? goals;
  final bool isImageCollapsed;
  final VoidCallback? onToggleImageCollapse;
  final bool isVoiceCollapsed;
  final VoidCallback? onToggleVoiceCollapse;
  final List<NotePreviewItem>? previewItems;
  final int? initialPreviewIndex;

  Goal? _findMatchingGoal() {
    final gList = goals;
    if (gList == null || gList.isEmpty) return null;
    final gId = session.goalId;
    if (gId != null && gId.isNotEmpty) {
      final direct = gList
          .where((g) => !g.isArchived && g.id == gId)
          .firstOrNull;
      if (direct != null) return direct;
    }
    final cat = session.category;
    if (cat != null && cat.trim().isNotEmpty) {
      return gList
          .where(
            (g) =>
                !g.isArchived &&
                g.category != null &&
                g.category!.toLowerCase() == cat.toLowerCase(),
          )
          .firstOrNull;
    }
    return gList
        .where(
          (g) =>
              !g.isArchived &&
              (g.category == null || g.category!.trim().isEmpty),
        )
        .firstOrNull;
  }

  String _formatDuration(Duration d) {
    final totalMinutes = d.inMinutes;
    if (totalMinutes <= 0) return '< 1m';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0 && mins > 0) {
      return '${hours}h ${mins}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${mins}m';
    }
  }

  void _showDefaultPeekSheet(
    BuildContext context,
    String category,
    String durationStr,
  ) {
    showNkPeekSheet<void>(
      context: context,
      backgroundColor: p.surface2,
      builder: (sheetContext, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    category,
                    style: TextStyle(
                      color: p.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                Text(
                  durationStr,
                  style: TextStyle(
                    color: p.text2,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            if (session.note.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                session.note,
                style: TextStyle(color: p.text, fontSize: 15, height: 1.45),
              ),
            ],
          ],
        );
      },
    );
  }

  void _showDefaultContextMenu(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black26,
      builder: (dialogContext) {
        return Center(
          child: NkAnchoredContextMenu(
            palette: p,
            items: [
              NkMenuItem(
                label: 'Edit',
                icon: CupertinoIcons.pencil,
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  onEditNote();
                },
              ),
              NkMenuItem(
                label: 'Delete',
                icon: CupertinoIcons.trash,
                isDestructive: true,
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  onDeleteSession();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOngoing = this.isOngoing ?? session.isOngoing;
    final matchingGoal = _findMatchingGoal();
    final durationStr = _formatDuration(session.duration);
    final noteMoment = session.noteMoment;
    final hasMedia =
        noteMoment.imagePath != null || noteMoment.voicePath != null;
    final hasNote = session.note.isNotEmpty;
    final cardRadius = BorderRadius.circular(compact ? 16 : 24);
    final cat = session.category ?? 'Session';
    final meta = getCategoryMeta(cat, p);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 2.5 : 4),
      child: SwipeableCardBed(
        key: ValueKey(
          'session-${session.inMoment.id}-${session.outMoment?.id ?? 'live'}',
        ),
        borderRadius: cardRadius,
        deleteColor: p.red,
        editColor: p.accent,
        deleteLabel: 'Delete',
        editLabel: 'Note',
        actionIconSize: compact ? 20 : 22,
        actionFontSize: compact ? 12 : 13,
        onDelete: onDeleteSession,
        onEdit: onEditNote,
        child: PressableScale(
          onTap:
              onTapCard ??
              () => _showDefaultPeekSheet(context, cat, durationStr),
          onLongPress:
              onLongPressCard ?? () => _showDefaultContextMenu(context),
          child: ClipRRect(
            borderRadius: cardRadius,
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
                borderRadius: cardRadius,
                border: Border.all(
                  color: selected
                      ? p.accent.withValues(alpha: 0.5)
                      : isOngoing
                      ? p.green.withValues(alpha: 0.4)
                      : (rainbowCards
                            ? ((cat.toLowerCase() == 'rest' ||
                                      cat.toLowerCase() == 'recovery')
                                  ? p.border.withValues(alpha: 0.6)
                                  : meta.color.withValues(alpha: 0.35))
                            : p.border.withValues(alpha: 0.6)),
                  width: isOngoing || selected ? 1.5 : 1.0,
                ),
                boxShadow: [
                  if (isOngoing)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: compact
                        ? const EdgeInsets.fromLTRB(14.5, 8, 11, 8)
                        : const EdgeInsets.fromLTRB(17.5, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Interval Row: Start ── Duration ── End
                        Row(
                          children: [
                            // Start node (Emerald)
                            Container(
                              width: compact ? 6 : 8,
                              height: compact ? 6 : 8,
                              decoration: BoxDecoration(
                                color: p.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: compact ? 4 : 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                timeOnly(session.startTimestamp),
                                style: TextStyle(
                                  color: p.text,
                                  fontSize: compact ? 12.5 : 14.0,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),

                            // Duration Connector or Live Activity Pill
                            if (isOngoing) ...[
                              SizedBox(width: compact ? 6 : 8),
                              Expanded(
                                child: Container(
                                  height: 1,
                                  color: p.border.withValues(alpha: 0.6),
                                ),
                              ),
                              SizedBox(width: compact ? 6 : 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 6 : 9,
                                  vertical: compact ? 2 : 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: p.green.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: p.green.withValues(alpha: 0.4),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: compact ? 5 : 6,
                                      height: compact ? 5 : 6,
                                      decoration: BoxDecoration(
                                        color: p.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: compact ? 4 : 5),
                                    Text(
                                      'LIVE $durationStr',
                                      style: TextStyle(
                                        color: p.green,
                                        fontSize: compact ? 11.5 : 12.5,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (onEndSession != null) ...[
                                SizedBox(width: compact ? 4 : 6),
                                PressableScale(
                                  onTap: onEndSession,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    child: Center(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: compact ? 6 : 8,
                                          vertical: compact ? 2 : 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: p.red.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: p.red.withValues(alpha: 0.4),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.stop_circle_rounded,
                                              size: compact ? 11 : 12,
                                              color: p.red,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'End'.localized(context),
                                              style: TextStyle(
                                                color: p.red,
                                                fontSize: compact ? 9.5 : 10.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ] else ...[
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: compact ? 4 : 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Container(
                                          height: 1,
                                          color: p.border.withValues(
                                            alpha: 0.6,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        margin: EdgeInsets.symmetric(
                                          horizontal: compact ? 3 : 5,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: compact ? 5 : 7,
                                          vertical: compact ? 1.5 : 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: p.surface3,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: p.border.withValues(
                                              alpha: 0.6,
                                            ),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Text(
                                          durationStr,
                                          style: TextStyle(
                                            color: p.text2,
                                            fontSize: compact ? 9.5 : 10.5,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                        child: Container(
                                          height: 1,
                                          color: p.border.withValues(
                                            alpha: 0.6,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  timeOnly(
                                    session.endTimestamp ??
                                        DateTime.now().millisecondsSinceEpoch,
                                  ),
                                  style: TextStyle(
                                    color: p.text,
                                    fontSize: compact ? 12.5 : 14.0,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: compact ? 4 : 6),
                              Container(
                                width: compact ? 6 : 8,
                                height: compact ? 6 : 8,
                                decoration: BoxDecoration(
                                  color: p.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Note Content / Mode & Note area
                        if (hasNote ||
                            hasMedia ||
                            !compact ||
                            (session.category != null &&
                                session.category!.trim().isNotEmpty)) ...[
                          SizedBox(height: compact ? 6 : 10),
                          GestureDetector(
                            onTap: () {
                              if (hasNote || hasMedia) {
                                final defaultTitle = session.note.isNotEmpty
                                    ? 'Session Note'
                                    : (session.voicePaths.isNotEmpty
                                          ? 'Voice Session'
                                          : 'Photo Session');
                                NotePreviewSheet.show(
                                  context,
                                  p: p,
                                  note: session.note,
                                  title: session.category ?? defaultTitle,
                                  category: session.category,
                                  dateStr: datePretty(session.startTimestamp),
                                  imagePath: session.imagePath,
                                  voicePath: session.voicePath,
                                  voiceDurationMs: session.voiceDurationMs,
                                  voicePaths: session.voicePaths,
                                  items: previewItems,
                                  initialIndex: initialPreviewIndex ?? 0,
                                  onEdit: onEditNote,
                                );
                              } else {
                                onEditNote();
                              }
                            },
                            onLongPress: onEditNote,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 8 : 10,
                                vertical: compact ? 4 : 7,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface3.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(
                                  compact ? 6 : 8,
                                ),
                                border: Border.all(
                                  color: p.border.withValues(alpha: 0.3),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if ((session.category != null &&
                                          session.category!
                                              .trim()
                                              .isNotEmpty) ||
                                      matchingGoal != null) ...[
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (session.category != null &&
                                            session.category!.trim().isNotEmpty)
                                          _SessionCategoryBadge(
                                            p: p,
                                            category: session.category!,
                                            compact: compact,
                                          ),
                                        if (matchingGoal != null) ...[
                                          if (session.category != null &&
                                              session.category!
                                                  .trim()
                                                  .isNotEmpty)
                                            SizedBox(height: compact ? 2.5 : 4),
                                          _SessionGoalBadge(
                                            p: p,
                                            goalTitle: matchingGoal.title,
                                            compact: compact,
                                            colorHex: matchingGoal.colorHex,
                                            hasMilestones:
                                                matchingGoal.hasMilestones,
                                          ),
                                        ],
                                      ],
                                    ),
                                    SizedBox(width: compact ? 6 : 8),
                                  ] else ...[
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Icon(
                                        (hasNote || hasMedia)
                                            ? Icons.notes_rounded
                                            : Icons.add_comment_outlined,
                                        size: compact ? 12 : 14,
                                        color: (hasNote || hasMedia)
                                            ? p.accent
                                            : p.text3,
                                      ),
                                    ),
                                    SizedBox(width: compact ? 6 : 8),
                                  ],
                                  Expanded(
                                    child: (hasNote || hasMedia)
                                        ? Builder(
                                            builder: (ctx) {
                                              final rawTags =
                                                  NoteTagExtractor.extractHashtags(
                                                    session.note,
                                                  );
                                              final sessionCat =
                                                  (session.category ?? '')
                                                      .toLowerCase()
                                                      .trim();
                                              final tags = rawTags
                                                  .where((t) {
                                                    final cleanT = t
                                                        .toLowerCase()
                                                        .replaceAll('#', '')
                                                        .trim();
                                                    return cleanT != sessionCat;
                                                  })
                                                  .toSet()
                                                  .toList();
                                              final clean =
                                                  NoteTagExtractor.cleanBodyText(
                                                    session.note,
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
                                                          ? 1
                                                          : 3,
                                                      style: TextStyle(
                                                        color: p.text,
                                                        fontSize: compact
                                                            ? 13.5
                                                            : 15.5,
                                                        height: 1.42,
                                                      ),
                                                    ),
                                                  if (tags.isNotEmpty) ...[
                                                    if (clean.isNotEmpty)
                                                      const SizedBox(
                                                        height: 3.5,
                                                      ),
                                                    Wrap(
                                                      spacing: 4,
                                                      runSpacing: 4,
                                                      children: tags.map((t) {
                                                        final actTag = TagService
                                                            .instance
                                                            .findActivityTag(t);
                                                        return Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 6,
                                                                vertical: 2,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: p.surface3,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  6,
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
                                                                    Icons
                                                                        .label_rounded,
                                                                size: 9.5,
                                                                color: p.accent,
                                                              ),
                                                              const SizedBox(
                                                                width: 3,
                                                              ),
                                                              Text(
                                                                actTag?.label ??
                                                                    TagService.stripHash(
                                                                      t,
                                                                    ),
                                                                style: TextStyle(
                                                                  color:
                                                                      p.text2,
                                                                  fontSize: 10,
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
                                          )
                                        : Text(
                                            'Tap to add session note...'
                                                .localized(context),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: p.text3,
                                              fontSize: 12,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 1),
                                    child: Icon(
                                      Icons.chevron_right_rounded,
                                      size: compact ? 13 : 15,
                                      color: p.text3.withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        // Combined collapsed voice & photo pills on same line
                        if (isVoiceCollapsed &&
                            isImageCollapsed &&
                            noteMoment.voicePaths.isNotEmpty &&
                            noteMoment.imagePath != null &&
                            noteMoment.imagePath!.trim().isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: compact ? 5.0 : 7.0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                TimelineVoicePlayerPill.buildCollapsedPill(
                                  p: p,
                                  count: noteMoment.voicePaths.length,
                                  onToggleCollapse: onToggleVoiceCollapse,
                                  compact: compact,
                                ),
                                TimelineMediaAttachmentCard.buildCollapsedPill(
                                  p: p,
                                  imagePath: noteMoment.imagePath,
                                  onToggleCollapse: onToggleImageCollapse,
                                  compact: compact,
                                ),
                              ],
                            ),
                          )
                        else ...[
                          // Dedicated Full-Width Voice Notes Player
                          if (isVoiceCollapsed &&
                              noteMoment.voicePaths.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(
                                top: compact ? 5.0 : 7.0,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child:
                                    TimelineVoicePlayerPill.buildCollapsedPill(
                                      p: p,
                                      count: noteMoment.voicePaths.length,
                                      onToggleCollapse: onToggleVoiceCollapse,
                                      compact: compact,
                                    ),
                              ),
                            )
                          else if (noteMoment.voicePaths.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (onToggleVoiceCollapse != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 6.0,
                                      bottom: 2.0,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: PressableScale(
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          onToggleVoiceCollapse?.call();
                                        },
                                        child: Container(
                                          height: compact ? 26 : 28,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                          ),
                                          decoration: BoxDecoration(
                                            color: p.surface3.withValues(
                                              alpha: 0.55,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              compact ? 8 : 9,
                                            ),
                                            border: Border.all(
                                              color: p.border.withValues(
                                                alpha: 0.45,
                                              ),
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                CupertinoIcons.mic_fill,
                                                size: compact ? 12 : 13,
                                                color: p.accent,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                '${noteMoment.voicePaths.length} Voice Memo${noteMoment.voicePaths.length > 1 ? "s" : ""}',
                                                style: TextStyle(
                                                  color: p.text2,
                                                  fontSize: compact
                                                      ? 10.5
                                                      : 11.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                CupertinoIcons.chevron_up,
                                                size: compact ? 10 : 11,
                                                color: p.text3,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                for (final vp in noteMoment.voicePaths) ...[
                                  SizedBox(height: compact ? 4 : 6),
                                  TimelineVoicePlayerPill(
                                    p: p,
                                    voicePath: vp,
                                    durationMs: noteMoment.voiceDurationMs ?? 0,
                                    compact: compact,
                                  ),
                                ],
                              ],
                            ),

                          // Dedicated Full-Width Photo Attachment Card
                          if (noteMoment.imagePath != null) ...[
                            SizedBox(height: compact ? 5 : 7),
                            TimelineMediaAttachmentCard(
                              p: p,
                              imagePath: noteMoment.imagePath!,
                              isCollapsed: isImageCollapsed,
                              onToggleCollapse: onToggleImageCollapse,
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
                    child: Container(color: isOngoing ? p.green : meta.color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionCategoryBadge extends StatelessWidget {
  const _SessionCategoryBadge({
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
      constraints: BoxConstraints(maxWidth: compact ? 90 : 120),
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
          Icon(meta.icon, size: compact ? 11.0 : 13.0, color: meta.color),
          const SizedBox(width: 4.5),
          Flexible(
            child: Text(
              category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: meta.color,
                fontSize: compact ? 11.5 : 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionGoalBadge extends StatelessWidget {
  const _SessionGoalBadge({
    required this.p,
    required this.goalTitle,
    required this.compact,
    this.colorHex,
    this.hasMilestones = false,
  });

  final Palette p;
  final String goalTitle;
  final bool compact;
  final String? colorHex;
  final bool hasMilestones;

  @override
  Widget build(BuildContext context) {
    Color badgeColor = p.accent;
    if (colorHex != null && colorHex!.isNotEmpty) {
      try {
        badgeColor = Color(int.parse(colorHex!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    return Container(
      constraints: BoxConstraints(maxWidth: compact ? 120 : 160),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8.0,
        vertical: compact ? 2.5 : 3.5,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasMilestones ? Icons.rocket_launch_rounded : Icons.flag_rounded,
            size: compact ? 11.0 : 12.5,
            color: badgeColor,
          ),
          const SizedBox(width: 4.5),
          Flexible(
            child: Text(
              goalTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: badgeColor,
                fontSize: compact ? 11.0 : 12.0,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
