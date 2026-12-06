import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/design_system/design_system.dart';
import 'package:notekar/widgets/pressable_scale.dart';

class RemindersSettingsPage extends StatelessWidget {
  const RemindersSettingsPage({
    super.key,
    required this.p,
    required this.hasExactAlarmPermission,
    required this.ignoresBatteryOptimizations,
    this.batteryOptimizationCardDismissed = false,
    required this.autoStartCardDismissed,
    this.reflectionReminderEnabled = false,
    this.reflectionReminderIntervalMins = 60,
    this.onOpenTimeReflection,
    required this.dailyReminderEnabled,
    required this.dailyReminderTime,
    required this.dailyReminderBody,
    required this.inactivityReminderEnabled,
    required this.inactivityIntervalMins,
    required this.weeklyReminderEnabled,
    required this.weeklyReminderDays,
    required this.weeklyReminderTime,
    required this.weeklyReminderBody,
    required this.monthlyReminderEnabled,
    required this.monthlyReminderDay,
    required this.monthlyReminderTime,
    required this.monthlyReminderBody,
    required this.onRequestExactAlarmPermission,
    required this.onRequestIgnoreBatteryOptimizations,
    this.onDismissBatteryOptimizationCard,
    required this.onDismissAutoStartCard,
    required this.onOpenAutoStartSettings,
    required this.onToggleDailyReminder,
    required this.onTapDailyTime,
    required this.onTapDailyMessage,
    required this.onToggleInactivityReminder,
    required this.onTapInactivityInterval,
    required this.onToggleWeeklyReminder,
    required this.onTapWeeklyDays,
    required this.onTapWeeklyTime,
    required this.onTapWeeklyMessage,
    required this.onToggleMonthlyReminder,
    required this.onTapMonthlyDay,
    required this.onTapMonthlyTime,
    required this.onTapMonthlyMessage,
  });

  final Palette p;
  final bool hasExactAlarmPermission;
  final bool ignoresBatteryOptimizations;
  final bool batteryOptimizationCardDismissed;
  final bool autoStartCardDismissed;

  final bool reflectionReminderEnabled;
  final int reflectionReminderIntervalMins;
  final VoidCallback? onOpenTimeReflection;

  final bool dailyReminderEnabled;
  final TimeOfDay dailyReminderTime;
  final String dailyReminderBody;

  final bool inactivityReminderEnabled;
  final int inactivityIntervalMins;

  final bool weeklyReminderEnabled;
  final List<int> weeklyReminderDays;
  final TimeOfDay weeklyReminderTime;
  final String weeklyReminderBody;

  final bool monthlyReminderEnabled;
  final int monthlyReminderDay;
  final TimeOfDay monthlyReminderTime;
  final String monthlyReminderBody;

  final ValueChanged<bool> onRequestExactAlarmPermission;
  final ValueChanged<bool> onRequestIgnoreBatteryOptimizations;
  final VoidCallback? onDismissBatteryOptimizationCard;
  final VoidCallback onDismissAutoStartCard;
  final VoidCallback onOpenAutoStartSettings;

  final ValueChanged<bool> onToggleDailyReminder;
  final VoidCallback onTapDailyTime;
  final VoidCallback onTapDailyMessage;

  final ValueChanged<bool> onToggleInactivityReminder;
  final ValueChanged<int> onTapInactivityInterval;

  final ValueChanged<bool> onToggleWeeklyReminder;
  final ValueChanged<List<int>> onTapWeeklyDays;
  final VoidCallback onTapWeeklyTime;
  final VoidCallback onTapWeeklyMessage;

  final ValueChanged<bool> onToggleMonthlyReminder;
  final ValueChanged<int> onTapMonthlyDay;
  final VoidCallback onTapMonthlyTime;
  final VoidCallback onTapMonthlyMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: spacing8),
        if (!hasExactAlarmPermission ||
            (!ignoresBatteryOptimizations &&
                !batteryOptimizationCardDismissed) ||
            !autoStartCardDismissed)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _ReminderStatusPill(
                    p: p,
                    icon: hasExactAlarmPermission
                        ? CupertinoIcons.checkmark_circle_fill
                        : CupertinoIcons.exclamationmark_triangle_fill,
                    label: hasExactAlarmPermission
                        ? 'Alarms Ready'.localized(context)
                        : 'Grant Alarms'.localized(context),
                    active: hasExactAlarmPermission,
                    onTap: hasExactAlarmPermission
                        ? null
                        : () => onRequestExactAlarmPermission(true),
                  ),
                  const SizedBox(width: 8),
                  _ReminderStatusPill(
                    p: p,
                    icon: ignoresBatteryOptimizations
                        ? CupertinoIcons.checkmark_circle_fill
                        : CupertinoIcons.battery_25,
                    label: ignoresBatteryOptimizations
                        ? 'Battery Unrestricted'.localized(context)
                        : 'Fix Battery Opt'.localized(context),
                    active: ignoresBatteryOptimizations,
                    onTap: ignoresBatteryOptimizations
                        ? null
                        : () => onRequestIgnoreBatteryOptimizations(true),
                  ),
                  if (!autoStartCardDismissed) ...[
                    const SizedBox(width: 8),
                    _ReminderStatusPill(
                      p: p,
                      icon: CupertinoIcons.arrow_2_circlepath,
                      label: 'Auto-Start'.localized(context),
                      active: false,
                      onTap: onOpenAutoStartSettings,
                      onDismiss: onDismissAutoStartCard,
                    ),
                  ],
                ],
              ),
            ),
          ),

        // Daily reminder group
        SettingsGroup(
          p: p,
          title: 'Daily Reminder'.localized(context).toUpperCase(),
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Daily Reminder'.localized(context),
              color: p.accent,
              value: dailyReminderEnabled,
              onChanged: onToggleDailyReminder,
            ),
            if (dailyReminderEnabled) ...[
              SettingsRow(
                p: p,
                title: 'Time'.localized(context),
                status: dailyReminderTime.format(context),
                color: p.accent,
                onTap: onTapDailyTime,
              ),
              SettingsRow(
                p: p,
                title: 'Message'.localized(context),
                status: dailyReminderBody.trim().isEmpty
                    ? 'Empty'.localized(context)
                    : 'Set'.localized(context),
                color: p.accent,
                onTap: onTapDailyMessage,
              ),
            ],
          ],
        ),
        SettingsPageDescription(
          p: p,
          text: 'Triggers a daily logging reminder alert at your chosen time.'
              .localized(context),
        ),

        // Dedicated Time Reflection Category Entry
        SettingsGroup(
          p: p,
          title: 'Mindfulness'.localized(context).toUpperCase(),
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.sparkles,
              title: 'Mindfulness'.localized(context),
              status: reflectionReminderEnabled
                  ? switch (reflectionReminderIntervalMins) {
                      15 => '15 Mins',
                      30 => '30 Mins',
                      45 => '45 Mins',
                      60 => '1 Hour',
                      120 => '2 Hours',
                      _ => '$reflectionReminderIntervalMins Mins',
                    }.localized(context)
                  : 'Disabled'.localized(context),
              color: p.accent,
              onTap: onOpenTimeReflection,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Full-screen hourly mindfulness prompts that turn your phone into an intentional time awareness companion.'
                  .localized(context),
        ),

        // Inactivity reminder group
        SettingsGroup(
          p: p,
          title: 'Inactivity Reminder'.localized(context).toUpperCase(),
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Inactivity Reminder'.localized(context),
              color: p.accent,
              value: inactivityReminderEnabled,
              onChanged: onToggleInactivityReminder,
            ),
            if (inactivityReminderEnabled)
              SettingsRow(
                p: p,
                title: 'Remind If Inactive For'.localized(context),
                status:
                    '${inactivityIntervalMins ~/ 60} ${inactivityIntervalMins == 60 ? 'Hour'.localized(context) : 'Hours'.localized(context)}',
                color: p.orange,
                onTap: () async {
                  HapticFeedback.selectionClick();
                  final selected = await showNkActionSheet<int>(
                    context: context,
                    p: p,
                    title: 'Remind If Inactive For'.localized(context),
                    items: [
                      for (final interval in [60, 120, 240, 480, 720, 1440])
                        NkActionSheetItem(
                          label:
                              '${interval ~/ 60} ${interval == 60 ? 'Hour'.localized(context) : 'Hours'.localized(context)}',
                          onTap: () => Navigator.pop(context, interval),
                        ),
                    ],
                  );
                  if (selected != null) {
                    onTapInactivityInterval(selected);
                  }
                },
              ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Reschedules a timer on every moment you record. Alerts you if you haven\'t logged anything in the selected interval.'
                  .localized(context),
        ),

        // Weekly reminder group
        SettingsGroup(
          p: p,
          title: 'Weekly Reminder'.localized(context).toUpperCase(),
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Weekly Reminder'.localized(context),
              color: p.accent,
              value: weeklyReminderEnabled,
              onChanged: onToggleWeeklyReminder,
            ),
            if (weeklyReminderEnabled) ...[
              SettingsRow(
                p: p,
                title: 'Days of Week'.localized(context),
                status: weeklyReminderDays
                    .map((d) {
                      return switch (d) {
                        1 => 'Sun'.localized(context),
                        2 => 'Mon'.localized(context),
                        3 => 'Tue'.localized(context),
                        4 => 'Wed'.localized(context),
                        5 => 'Thu'.localized(context),
                        6 => 'Fri'.localized(context),
                        7 => 'Sat'.localized(context),
                        _ => '',
                      };
                    })
                    .join(', '),
                color: p.green,
                onTap: () async {
                  HapticFeedback.selectionClick();
                  final days = [1, 2, 3, 4, 5, 6, 7];
                  final selectedDays = List<int>.from(weeklyReminderDays);
                  final updated = await AppSheet.show<List<int>>(
                    context: context,
                    isScrollControlled: true,
                    builder: (sheetCtx) {
                      return StatefulBuilder(
                        builder: (ctx, setSheetState) {
                          return AppSheet(
                            p: p,
                            title: 'Days of Week'.localized(ctx),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SettingsGroup(
                                  p: p,
                                  children: days.map((day) {
                                    final name = switch (day) {
                                      1 => 'Sunday'.localized(ctx),
                                      2 => 'Monday'.localized(ctx),
                                      3 => 'Tuesday'.localized(ctx),
                                      4 => 'Wednesday'.localized(ctx),
                                      5 => 'Thursday'.localized(ctx),
                                      6 => 'Friday'.localized(ctx),
                                      7 => 'Saturday'.localized(ctx),
                                      _ => '',
                                    };
                                    final contains = selectedDays.contains(day);
                                    return SettingsRow(
                                      p: p,
                                      title: name,
                                      trailing: Icon(
                                        contains
                                            ? CupertinoIcons
                                                  .checkmark_circle_fill
                                            : CupertinoIcons.circle,
                                        size: 20,
                                        color: contains ? p.accent : p.text3,
                                      ),
                                      onTap: () {
                                        NotekarHaptics.selection('standard');
                                        setSheetState(() {
                                          if (contains) {
                                            selectedDays.remove(day);
                                          } else {
                                            selectedDays.add(day);
                                          }
                                        });
                                      },
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: NkButton.primary(
                                    p: p,
                                    label: 'Done'.localized(ctx),
                                    fullWidth: true,
                                    onPressed: () {
                                      NotekarHaptics.selection('standard');
                                      Navigator.pop(ctx, selectedDays);
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                  if (updated != null) {
                    onTapWeeklyDays(updated);
                  }
                },
              ),
              SettingsRow(
                p: p,
                title: 'Time'.localized(context),
                status: weeklyReminderTime.format(context),
                color: p.green,
                onTap: onTapWeeklyTime,
              ),
              SettingsRow(
                p: p,
                title: 'Message'.localized(context),
                status: weeklyReminderBody.trim().isEmpty
                    ? 'Empty'.localized(context)
                    : 'Set'.localized(context),
                color: p.green,
                onTap: onTapWeeklyMessage,
              ),
            ],
          ],
        ),
        SettingsPageDescription(
          p: p,
          text: 'Triggers reminders on specific days of the week.'.localized(
            context,
          ),
        ),

        // Monthly reminder group
        SettingsGroup(
          p: p,
          title: 'Monthly Reminder'.localized(context).toUpperCase(),
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Monthly Reminder'.localized(context),
              color: p.accent,
              value: monthlyReminderEnabled,
              onChanged: onToggleMonthlyReminder,
            ),
            if (monthlyReminderEnabled) ...[
              SettingsRow(
                p: p,
                title: 'Day of Month'.localized(context),
                status: '$monthlyReminderDay',
                color: p.red,
                onTap: () async {
                  HapticFeedback.selectionClick();
                  final selected = await showNkActionSheet<int>(
                    context: context,
                    p: p,
                    title: 'Day of Month'.localized(context),
                    items: [
                      for (int day = 1; day <= 28; day++)
                        NkActionSheetItem(
                          label: '$day',
                          onTap: () => Navigator.pop(context, day),
                        ),
                    ],
                  );
                  if (selected != null) {
                    onTapMonthlyDay(selected);
                  }
                },
              ),
              SettingsRow(
                p: p,
                title: 'Time'.localized(context),
                status: monthlyReminderTime.format(context),
                color: p.red,
                onTap: onTapMonthlyTime,
              ),
              SettingsRow(
                p: p,
                title: 'Message'.localized(context),
                status: monthlyReminderBody.trim().isEmpty
                    ? 'Empty'.localized(context)
                    : 'Set'.localized(context),
                color: p.red,
                onTap: onTapMonthlyMessage,
              ),
            ],
          ],
        ),
        SettingsPageDescription(
          p: p,
          text: 'Triggers a monthly reminder on a chosen calendar day.'
              .localized(context),
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }
}

class ReminderMessagePage extends StatefulWidget {
  const ReminderMessagePage({
    super.key,
    required this.p,
    required this.editingReminderType,
    required this.currentValue,
    required this.recents,
    required this.onSave,
    required this.onPop,
  });

  final Palette p;
  final String editingReminderType;
  final String currentValue;
  final List<String> recents;
  final Future<void> Function(String type, String newText) onSave;
  final VoidCallback onPop;

  @override
  State<ReminderMessagePage> createState() => _ReminderMessagePageState();
}

class _ReminderMessagePageState extends State<ReminderMessagePage> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentValue);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Reminder Message'.localized(context).toUpperCase(),
                      style: TextStyle(
                        color: p.text3,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    maxLines: 1,
                    maxLength: 60,
                    style: TextStyle(
                      color: p.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter reminder message...'.localized(context),
                      hintStyle: TextStyle(color: p.text3),
                      counterText: '',
                      filled: true,
                      fillColor: p.surface2,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      suffixIcon: NkIconButton(
                        p: p,
                        icon: _focusNode.hasFocus
                            ? CupertinoIcons.checkmark_alt
                            : CupertinoIcons.square_pencil,
                        iconColor: _focusNode.hasFocus ? p.accent : p.text3,
                        iconSize: 19,
                        onPressed: () {
                          if (_focusNode.hasFocus) {
                            _focusNode.unfocus();
                          } else {
                            _focusNode.requestFocus();
                          }
                        },
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: p.accent, width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: p.border.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (widget.recents.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Recent Messages'.localized(context).toUpperCase(),
                        style: TextStyle(
                          color: p.text3,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SettingsGroup(
                      p: p,
                      insetDividers: true,
                      children: [
                        for (final item in widget.recents.take(5))
                          SettingsRow(
                            p: p,
                            icon: CupertinoIcons.clock_fill,
                            title: item,
                            color: p.text3,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _controller.text = item;
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16, top: 16),
            child: NkButton.primary(
              p: p,
              label: 'Save'.localized(context),
              fullWidth: true,
              onPressed: () async {
                final newText = _controller.text.trim();
                await widget.onSave(widget.editingReminderType, newText);
                widget.onPop();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderStatusPill extends StatelessWidget {
  const _ReminderStatusPill({
    required this.p,
    required this.icon,
    required this.label,
    required this.active,
    this.onTap,
    this.onDismiss,
  });

  final Palette p;
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final tint = active ? p.green : p.orange;
    return PressableScale(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tint.withValues(alpha: 0.35), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: tint),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? p.text : tint,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (onDismiss != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDismiss,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(CupertinoIcons.xmark, size: 12, color: p.text3),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
