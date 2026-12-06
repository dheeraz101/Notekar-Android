import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:notekar/dialogs/add_edit_habit_sheet.dart';
import 'package:notekar/models/checkpoint.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/services/checkpoint_service.dart';
import 'package:notekar/utils/category_service.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/apple_hig_action_sheet.dart';
import 'package:notekar/widgets/design_system/design_system.dart';
import 'package:notekar/widgets/ios_emoji_text.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fast-entry horizontal chip bar for habit checkpoints with collapsible state,
/// whisper-thin styling, and 2-way session configuration.
class CheckpointsQuickBar extends StatefulWidget {
  const CheckpointsQuickBar({
    super.key,
    required this.p,
    required this.moments,
    required this.onLogCheckpoint,
    this.onOpenDashboard,
    this.onHabitsChanged,
    this.onOpenSettings,
    this.onStopSession,
    this.isSessionActive = false,
    this.initialCollapsed = false,
    this.armedPresetId,
    this.onOpenSessionSheet,
  });

  final Palette p;
  final List<Moment> moments;
  final void Function(CheckpointPreset preset) onLogCheckpoint;
  final VoidCallback? onOpenDashboard;
  final VoidCallback? onHabitsChanged;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onStopSession;
  final bool isSessionActive;
  final bool initialCollapsed;
  final String? armedPresetId;
  final void Function(CheckpointPreset preset)? onOpenSessionSheet;

  @override
  State<CheckpointsQuickBar> createState() => _CheckpointsQuickBarState();
}

class _CheckpointsQuickBarState extends State<CheckpointsQuickBar> {
  static const String _prefCollapsedKey = 'notekar.checkpoints_bar_collapsed';
  bool _isCollapsed = false;

  @override
  void initState() {
    super.initState();
    _isCollapsed = widget.initialCollapsed;
    _loadCollapsedPref();
    CheckpointService.instance.addListener(_onServiceChanged);
  }

  @override
  void dispose() {
    CheckpointService.instance.removeListener(_onServiceChanged);
    super.dispose();
  }

  void _onServiceChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadCollapsedPref() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final val = sp.getBool(_prefCollapsedKey);
      if (val != null && mounted) {
        setState(() => _isCollapsed = val);
      }
    } catch (_) {}
  }

  Future<void> _toggleCollapsed() async {
    HapticFeedback.selectionClick();
    setState(() => _isCollapsed = !_isCollapsed);
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setBool(_prefCollapsedKey, _isCollapsed);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final presets = CheckpointService.instance.presets;
    int completedCount = 0;
    for (final pr in presets) {
      if (CheckpointService.instance.isCompletedToday(pr.id, widget.moments)) {
        completedCount++;
      }
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decluttered Minimalist Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            child: Row(
              children: [
                PressableScale(
                  onTap: _toggleCollapsed,
                  onLongPress: widget.onOpenSettings != null
                      ? () {
                          HapticFeedback.mediumImpact();
                          widget.onOpenSettings!();
                        }
                      : null,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 44,
                      minWidth: 44,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: p.surface2,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: p.border.withValues(alpha: 0.5),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              NkIcons.flagFill,
                              size: 12,
                              color:
                                  (p.bg.computeLuminance() -
                                              p.accent.computeLuminance())
                                          .abs() >
                                      0.20
                                  ? p.accent
                                  : p.text,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Habits ($completedCount/${presets.length})'
                                  .localized(context),
                              style: TextStyle(
                                color: p.text2,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _isCollapsed
                                  ? CupertinoIcons.chevron_down
                                  : CupertinoIcons.chevron_up,
                              size: 11,
                              color: p.text3,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.isSessionActive && widget.onStopSession != null) ...[
                  const SizedBox(width: 8),
                  PressableScale(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      widget.onStopSession?.call();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.red.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: p.red.withValues(alpha: 0.45),
                          width: 0.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.stop_fill,
                            size: 10,
                            color: p.red,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Stop'.localized(context),
                            style: TextStyle(
                              color: p.red,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                if (widget.onOpenDashboard != null)
                  PressableScale(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.onOpenDashboard!();
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 44,
                        minWidth: 44,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Insights'.localized(context),
                                style: TextStyle(
                                  color: p.text3,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                NkIcons.chevronRight,
                                size: 13,
                                color: p.text3,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Collapsible Horizontal Chip Scroll
          if (!_isCollapsed) ...[
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  ...presets.map((preset) {
                    final isDone = CheckpointService.instance.isCompletedToday(
                      preset.id,
                      widget.moments,
                    );
                    final isArmed = widget.armedPresetId == preset.id;
                    final habitColor = preset.colorValue != null
                        ? Color(preset.colorValue!)
                        : getCategoryMeta(preset.category, p).color;
                    final chipBg = isArmed
                        ? Color.alphaBlend(
                            habitColor.withValues(alpha: 0.28),
                            p.surface2,
                          )
                        : (isDone
                              ? Color.alphaBlend(
                                  habitColor.withValues(alpha: 0.16),
                                  p.surface2,
                                )
                              : p.surface2);
                    final Color textColor;
                    if (isArmed || isDone) {
                      final chipLum = chipBg.computeLuminance();
                      final habitLum = habitColor.computeLuminance();
                      final bgLum = p.bg.computeLuminance();
                      final hasGoodContrast =
                          (chipLum - habitLum).abs() > 0.22 &&
                          (bgLum - habitLum).abs() > 0.22;
                      if (hasGoodContrast) {
                        textColor = habitColor;
                      } else {
                        textColor = p.text;
                      }
                    } else {
                      textColor = p.text;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: PressableScale(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          widget.onLogCheckpoint(preset);
                        },
                        onLongPress: () async {
                          HapticFeedback.mediumImpact();
                          final action = await AppleHigActionSheet.show<String>(
                            context,
                            p: p,
                            title: '${preset.emoji} ${preset.label}',
                            subtitle: 'Manage this habit checkpoint'.localized(
                              context,
                            ),
                            actions: [
                              AppleHigActionItem<String>(
                                title: 'Log Checkpoint'.localized(context),
                                icon: CupertinoIcons.checkmark_circle,
                                value: 'log',
                              ),
                              AppleHigActionItem<String>(
                                title: 'Edit Habit'.localized(context),
                                icon: CupertinoIcons.pencil,
                                value: 'edit',
                              ),
                              AppleHigActionItem<String>(
                                title: 'Delete Habit'.localized(context),
                                isDestructive: true,
                                icon: CupertinoIcons.trash,
                                value: 'delete',
                              ),
                            ],
                          );

                          if (!mounted || !context.mounted) return;

                          if (action == 'log') {
                            if (widget.onOpenSessionSheet != null) {
                              widget.onOpenSessionSheet!(preset);
                            } else {
                              widget.onLogCheckpoint(preset);
                            }
                          } else if (action == 'edit') {
                            if (!context.mounted) return;
                            await Future<void>.delayed(
                              const Duration(milliseconds: 90),
                            );
                            if (!mounted || !context.mounted) return;
                            final res = await AddEditHabitSheet.show(
                              context,
                              p: p,
                              preset: preset,
                            );
                            if (res == true) {
                              if (mounted) setState(() {});
                              widget.onHabitsChanged?.call();
                            }
                          } else if (action == 'delete') {
                            if (!context.mounted) return;
                            await Future<void>.delayed(
                              const Duration(milliseconds: 90),
                            );
                            if (!mounted || !context.mounted) return;
                            final confirmed = await AppleHigActionSheet.show<bool>(
                              context,
                              p: p,
                              title: 'Delete Habit Checkpoint'.localized(
                                context,
                              ),
                              subtitle:
                                  'Are you sure you want to remove "${preset.label}" from your habits?'
                                      .localized(context),
                              actions: [
                                AppleHigActionItem<bool>(
                                  title: 'Delete Habit'.localized(context),
                                  isDestructive: true,
                                  icon: CupertinoIcons.trash,
                                  value: true,
                                ),
                              ],
                            );
                            if (confirmed == true) {
                              HapticFeedback.mediumImpact();
                              await CheckpointService.instance.deletePreset(
                                preset.id,
                              );
                              if (mounted) setState(() {});
                              widget.onHabitsChanged?.call();
                            }
                          }
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: chipBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isArmed
                                      ? habitColor
                                      : (isDone
                                            ? habitColor.withValues(alpha: 0.50)
                                            : p.border.withValues(alpha: 0.5)),
                                  width: isArmed ? 1.5 : (isDone ? 0.8 : 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IosEmojiText(
                                    preset.emoji,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(width: 4.5),
                                  Text(
                                    preset.label,
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 11,
                                      fontWeight: isDone
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                  ),
                                  if (isDone) ...[
                                    const SizedBox(width: 3.5),
                                    Icon(
                                      NkIcons.checkCircle,
                                      size: 11.5,
                                      color: textColor,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  // '+ Add Habit' Action Chip at the end of the scroll row
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: PressableScale(
                      onTap: () async {
                        HapticFeedback.selectionClick();
                        final res = await AddEditHabitSheet.show(context, p: p);
                        if (res == true) {
                          if (mounted) setState(() {});
                          widget.onHabitsChanged?.call();
                        }
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          child: Builder(
                            builder: (context) {
                              final addAccent =
                                  (p.bg.computeLuminance() -
                                              p.accent.computeLuminance())
                                          .abs() >
                                      0.20
                                  ? p.accent
                                  : p.text;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: p.surface2,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: addAccent.withValues(alpha: 0.5),
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      CupertinoIcons.plus,
                                      size: 11.5,
                                      color: addAccent,
                                    ),
                                    const SizedBox(width: 4.5),
                                    Text(
                                      'Add Habit'.localized(context),
                                      style: TextStyle(
                                        color: addAccent,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
