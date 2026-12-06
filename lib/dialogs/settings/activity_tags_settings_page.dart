// ignore_for_file: non_const_argument_for_const_parameter
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/activity_tag.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/utils/tag_service.dart';
import 'package:notekar/widgets/common_elements.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:notekar/widgets/design_system/design_system.dart';

/// Standalone Settings Page for managing the 15 Researched Activity Quick Tags.
class ActivityTagsSettingsPage extends StatefulWidget {
  const ActivityTagsSettingsPage({
    super.key,
    required this.p,
    this.onTagsChanged,
  });

  final Palette p;
  final VoidCallback? onTagsChanged;

  @override
  State<ActivityTagsSettingsPage> createState() =>
      _ActivityTagsSettingsPageState();
}

class _ActivityTagsSettingsPageState extends State<ActivityTagsSettingsPage> {
  final TagService _tagService = TagService.instance;
  List<ActivityTag> _tags = [];
  bool _loading = true;

  static final List<int> _availableGlyphs = [
    CupertinoIcons.tag.codePoint,
    CupertinoIcons.compass.codePoint,
    CupertinoIcons.flame.codePoint,
    CupertinoIcons.book.codePoint,
    CupertinoIcons.desktopcomputer.codePoint,
    CupertinoIcons.drop.codePoint,
    CupertinoIcons.sparkles.codePoint,
    CupertinoIcons.doc_text.codePoint,
    CupertinoIcons.heart.codePoint,
    CupertinoIcons.car.codePoint,
    CupertinoIcons.trash.codePoint,
    CupertinoIcons.gamecontroller.codePoint,
    CupertinoIcons.person_2.codePoint,
    CupertinoIcons.tree.codePoint,
    CupertinoIcons.moon.codePoint,
    CupertinoIcons.sparkles.codePoint,
  ];

  static final Map<int, String> _glyphLabels = {
    CupertinoIcons.tag.codePoint: 'Tag',
    CupertinoIcons.compass.codePoint: 'Explore',
    CupertinoIcons.flame.codePoint: 'Energy',
    CupertinoIcons.book.codePoint: 'Reading',
    CupertinoIcons.desktopcomputer.codePoint: 'Work',
    CupertinoIcons.drop.codePoint: 'Water',
    CupertinoIcons.sparkles.codePoint: 'Creative',
    CupertinoIcons.doc_text.codePoint: 'Writing',
    CupertinoIcons.heart.codePoint: 'Health',
    CupertinoIcons.car.codePoint: 'Travel',
    CupertinoIcons.trash.codePoint: 'Chores',
    CupertinoIcons.gamecontroller.codePoint: 'Games',
    CupertinoIcons.person_2.codePoint: 'Social',
    CupertinoIcons.tree.codePoint: 'Outdoors',
    CupertinoIcons.moon.codePoint: 'Rest',
    CupertinoIcons.sparkles.codePoint: 'Mindfulness',
  };

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    await _tagService.load();
    if (mounted) {
      setState(() {
        _tags = List.from(_tagService.activityTags);
        _loading = false;
      });
    }
  }

  Future<void> _promptAddOrEditTag([ActivityTag? existing]) async {
    HapticFeedback.lightImpact();
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    int selectedGlyph = existing == null
        ? _availableGlyphs[0]
        : ActivityTag.iconForCodePoint(existing.iconCodePoint).codePoint;
    if (!_availableGlyphs.contains(selectedGlyph)) {
      selectedGlyph = _availableGlyphs[0];
    }

    final saved = await showNkDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => NkAlertDialog(
          p: widget.p,
          title: existing == null
              ? 'New Activity Tag'.localized(context)
              : 'Edit Activity Tag'.localized(context),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoTextField(
                controller: labelCtrl,
                autofocus: true,
                placeholder: 'e.g. Journaling, Cycling'.localized(context),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: widget.p.surface3,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.p.border.withValues(alpha: 0.6),
                  ),
                ),
                style: TextStyle(color: widget.p.text, fontSize: 14),
              ),
              const SizedBox(height: 12),
              Text(
                'Select Glyph'.localized(context).toUpperCase(),
                style: TextStyle(
                  color: widget.p.text3,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _availableGlyphs.map((glyph) {
                  final isSelected = selectedGlyph == glyph;
                  final icon = ActivityTag.iconForCodePoint(glyph);
                  void selectGlyph() {
                    setDialogState(() => selectedGlyph = glyph);
                  }

                  return Semantics(
                    button: true,
                    selected: isSelected,
                    onTap: selectGlyph,
                    label: isSelected
                        ? 'Selected: ${_glyphLabels[glyph]!.localized(context)}'
                              .localized(context)
                        : _glyphLabels[glyph]!.localized(context),
                    child: ExcludeSemantics(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: selectGlyph,
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? widget.p.accent.withValues(alpha: 0.2)
                                    : widget.p.surface3,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? widget.p.accent
                                      : widget.p.border.withValues(alpha: 0.4),
                                  width: isSelected ? 1.8 : 0.8,
                                ),
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: isSelected
                                    ? widget.p.accent
                                    : widget.p.text2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            NkButton.secondary(
              p: widget.p,
              label: 'Cancel'.localized(context),
              isPill: true,
              onPressed: () => Navigator.pop(dialogCtx, false),
            ),
            NkButton.primary(
              p: widget.p,
              label: 'Save'.localized(context),
              isPill: true,
              onPressed: () {
                final text = labelCtrl.text.trim();
                if (text.isNotEmpty) {
                  Navigator.pop(dialogCtx, true);
                }
              },
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      final label = labelCtrl.text.trim();
      if (existing == null) {
        final newTag = ActivityTag(
          id: 'act_${DateTime.now().millisecondsSinceEpoch}',
          label: label,
          iconCodePoint: selectedGlyph,
        );
        await _tagService.addActivityTag(newTag);
      } else {
        final oldLabel = existing.label;
        final updated = existing.copyWith(
          label: label,
          iconCodePoint: selectedGlyph,
          iconFontFamily: 'MaterialIcons',
          clearIconFontPackage: true,
        );
        await _tagService.updateActivityTag(updated);
        if (oldLabel.toLowerCase() != label.toLowerCase()) {
          final updatedNotes = await _tagService.renameTagAcrossAllNotes(
            oldTag: oldLabel,
            newTag: label,
          );
          if (mounted && updatedNotes > 0) {
            showIosPillToast(
              context: context,
              p: widget.p,
              message: 'Updated $updatedNotes notes to #$label'.localized(
                context,
              ),
              icon: CupertinoIcons.checkmark_circle_fill,
            );
          }
        }
      }
      await _loadTags();
      widget.onTagsChanged?.call();
    }
  }

  Future<void> _confirmDeleteTag(ActivityTag tag) async {
    HapticFeedback.lightImpact();
    final action = await showNkActionSheet<String>(
      context: context,
      p: widget.p,
      title: 'Delete "${tag.label}"?'.localized(context),
      message:
          'Choose whether to remove this tag from your quick list or remove it from all historical notes.'
              .localized(context),
      items: [
        NkActionSheetItem(
          label: 'Remove from Quick List Only'.localized(context),
          onTap: () => Navigator.pop(context, 'quick_only'),
        ),
        NkActionSheetItem(
          label: 'Remove from All Existing Notes'.localized(context),
          isDestructive: true,
          onTap: () => Navigator.pop(context, 'all_notes'),
        ),
      ],
    );

    if (action != null && mounted) {
      await _tagService.removeActivityTag(tag.id);
      if (action == 'all_notes') {
        final count = await _tagService.removeTagFromAllNotes(tag: tag.label);
        if (mounted && count > 0) {
          showIosPillToast(
            context: context,
            p: widget.p,
            message: 'Removed from $count notes'.localized(context),
            icon: CupertinoIcons.trash,
          );
        }
      }
      await _loadTags();
      widget.onTagsChanged?.call();
    }
  }

  Future<void> _confirmResetDefaults() async {
    HapticFeedback.lightImpact();
    final ok = await showNkDialog<bool>(
      context: context,
      builder: (ctx) => NkAlertDialog(
        p: widget.p,
        title: 'Reset Quick Tags?'.localized(context),
        message: 'Restore the 15 standard research-backed activity tags?'
            .localized(context),
        actions: [
          NkButton.secondary(
            p: widget.p,
            label: 'Cancel'.localized(context),
            isPill: true,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          NkButton.destructive(
            p: widget.p,
            label: 'Reset'.localized(context),
            isPill: true,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      await _tagService.resetToDefaultTags();
      await _loadTags();
      widget.onTagsChanged?.call();
    }
  }

  Future<void> _cleanUnusedTags() async {
    HapticFeedback.lightImpact();
    final removed = await _tagService.pruneUnusedTagsFromRepo();
    if (!mounted) return;
    await _loadTags();
    widget.onTagsChanged?.call();
    if (!mounted) return;
    showIosPillToast(
      context: context,
      p: widget.p,
      message: removed > 0
          ? 'Cleaned $removed unused tags'.localized(context)
          : 'All tags are currently in use'.localized(context),
      icon: removed > 0
          ? CupertinoIcons.checkmark_circle_fill
          : CupertinoIcons.tag,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CupertinoActivityIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: spacing8),
        SettingsPageDescription(
          p: widget.p,
          text:
              'Activity tags empower instant 1-tap logging across note dialogs, notification motivation panel, and widget quick session popups.'
                  .localized(context),
        ),
        const SizedBox(height: 16),

        // Header Actions Row: Add Tag & Reset to Defaults
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PressableScale(
              onTap: () => _promptAddOrEditTag(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: widget.p.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: widget.p.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.add, size: 14, color: widget.p.accent),
                    const SizedBox(width: 6),
                    Text(
                      'Add Quick Tag'.localized(context),
                      style: TextStyle(
                        color: widget.p.accent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PressableScale(
              onTap: _confirmResetDefaults,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: widget.p.surface3,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: widget.p.border.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.arrow_counterclockwise,
                      size: 13,
                      color: widget.p.text2,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Reset (15)'.localized(context),
                      style: TextStyle(
                        color: widget.p.text2,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Reorderable Grouped List
        Container(
          decoration: BoxDecoration(
            color: widget.p.surface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.p.border.withValues(alpha: 0.6)),
          ),
          clipBehavior: Clip.antiAlias,
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _tags.length,
            // ignore: deprecated_member_use
            onReorder: (oldIdx, newIdx) async {
              setState(() {
                if (oldIdx < newIdx) newIdx -= 1;
                final tag = _tags.removeAt(oldIdx);
                _tags.insert(newIdx, tag);
              });
              await _tagService.reorderActivityTags(oldIdx, newIdx);
              widget.onTagsChanged?.call();
            },
            itemBuilder: (ctx, idx) {
              final tag = _tags[idx];
              return Container(
                key: ValueKey(tag.id),
                decoration: BoxDecoration(
                  border: idx < _tags.length - 1
                      ? Border(
                          bottom: BorderSide(
                            color: widget.p.border.withValues(alpha: 0.35),
                          ),
                        )
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      // Drag Handle Indicator
                      ReorderableDragStartListener(
                        index: idx,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Icon(
                            CupertinoIcons.bars,
                            size: 18,
                            color: widget.p.text3.withValues(alpha: 0.7),
                          ),
                        ),
                      ),

                      // Glyph icon badge & label (tap-to-edit)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            NotekarHaptics.selection('standard');
                            _promptAddOrEditTag(tag);
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: widget.p.surface3,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  tag.icon,
                                  size: 17,
                                  color: widget.p.accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tag.label,
                                      style: TextStyle(
                                        color: widget.p.text,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      tag.hashtag,
                                      style: TextStyle(
                                        color: widget.p.text3,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Edit button (Apple HIG pencil)
                      PressableScale(
                        onTap: () => _promptAddOrEditTag(tag),
                        child: Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: widget.p.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: widget.p.accent.withValues(alpha: 0.22),
                              width: 0.5,
                            ),
                          ),
                          child: Icon(
                            CupertinoIcons.pencil,
                            size: 15,
                            color: widget.p.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Delete button
                      PressableScale(
                        onTap: () => _confirmDeleteTag(tag),
                        child: Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: widget.p.red.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            CupertinoIcons.trash,
                            size: 14,
                            color: widget.p.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        SettingsGroup(
          p: widget.p,
          title: 'MAINTENANCE'.localized(context),
          footer:
              'Removes custom and recent tags that no longer appear in any saved moment. Built-in quick tags are always preserved.'
                  .localized(context),
          children: [
            SettingsRow(
              p: widget.p,
              icon: CupertinoIcons.sparkles,
              color: widget.p.accent,
              title: 'Clean Unused Tags'.localized(context),
              subtitle: 'Prune orphaned custom & recent tags'.localized(
                context,
              ),
              onTap: _cleanUnusedTags,
            ),
          ],
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }
}
