import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/glass.dart';
import 'package:notekar/widgets/settings_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CaptureSettingsPage extends StatefulWidget {
  const CaptureSettingsPage({
    super.key,
    required this.p,
    required this.defaultMode,
    required this.tapDelay,
    required this.enableNoteOnClick,
    required this.onDefaultModeChanged,
    required this.onTapDelayChanged,
    required this.onEnableNoteOnClickChanged,
    this.logAfterUnlock = false,
    this.unlockActionStyle = 'notification',
    this.onLogAfterUnlockChanged,
    this.onUnlockActionStyleChanged,
    this.showCheckpointsOnHome = true,
    this.hideCheckpointsFromTimeline = false,
    this.onShowCheckpointsOnHomeChanged,
    this.onHideCheckpointsFromTimelineChanged,
  });

  final Palette p;
  final String defaultMode;
  final int tapDelay;
  final bool enableNoteOnClick;
  final bool logAfterUnlock;
  final String unlockActionStyle;
  final bool showCheckpointsOnHome;
  final bool hideCheckpointsFromTimeline;

  final ValueChanged<String> onDefaultModeChanged;
  final ValueChanged<int> onTapDelayChanged;
  final ValueChanged<bool> onEnableNoteOnClickChanged;
  final ValueChanged<bool>? onLogAfterUnlockChanged;
  final ValueChanged<String>? onUnlockActionStyleChanged;
  final ValueChanged<bool>? onShowCheckpointsOnHomeChanged;
  final ValueChanged<bool>? onHideCheckpointsFromTimelineChanged;

  @override
  State<CaptureSettingsPage> createState() => _CaptureSettingsPageState();
}

class _CaptureSettingsPageState extends State<CaptureSettingsPage>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('notekar/files');

  bool _floatingTimerEnabled = false;
  String _singleTapAction = 'quick_log';
  String _doubleTapAction = 'quick_menu';
  String _bubbleSize = 'medium';
  int _edgeWidthDp = 5;
  int _edgeHeightDp = 68;
  int _edgeOpacity = 85;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadFloatingPrefs();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkOverlayPermissionOnResume();
    }
  }

  Future<void> _checkOverlayPermissionOnResume() async {
    try {
      final canDraw =
          await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;
      final prefs = await SharedPreferences.getInstance();
      if (_floatingTimerEnabled && canDraw) {
        await _channel.invokeMethod('startFloatingTimer');
      } else if (!canDraw && _floatingTimerEnabled) {
        _floatingTimerEnabled = false;
        await prefs.setBool('floating_timer_enabled', false);
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  Future<void> _loadFloatingPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _floatingTimerEnabled = prefs.getBool('floating_timer_enabled') ?? false;
      _singleTapAction =
          prefs.getString('floating_single_tap_action') ?? 'quick_log';
      _doubleTapAction =
          prefs.getString('floating_double_tap_action') ?? 'quick_menu';
      _bubbleSize = prefs.getString('floating_bubble_size') ?? 'medium';
      _edgeWidthDp = (prefs.getInt('floating_edge_width_dp') ?? 5).clamp(3, 12);
      _edgeHeightDp = (prefs.getInt('floating_edge_height_dp') ?? 68).clamp(
        40,
        120,
      );
      _edgeOpacity = (prefs.getInt('floating_edge_opacity') ?? 85).clamp(
        35,
        100,
      );
    });
  }

  Future<void> _toggleFloatingTimer(bool val) async {
    HapticFeedback.lightImpact();
    final prefs = await SharedPreferences.getInstance();
    if (val) {
      final canDraw =
          await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;
      if (!canDraw) {
        await _channel.invokeMethod('requestOverlayPermission');
      } else {
        await _channel.invokeMethod('startFloatingTimer');
      }
    } else {
      await _channel.invokeMethod('stopFloatingTimer');
    }
    await prefs.setBool('floating_timer_enabled', val);
    if (mounted) setState(() => _floatingTimerEnabled = val);
  }

  Future<void> _refreshFloatingServiceIfActive() async {
    if (!_floatingTimerEnabled) return;
    try {
      await _channel.invokeMethod('startFloatingTimer');
    } catch (_) {}
  }

  Future<void> _showGesturePicker(
    BuildContext anchorContext, {
    required bool isSingleTap,
  }) async {
    final p = widget.p;
    final currentVal = isSingleTap ? _singleTapAction : _doubleTapAction;
    final options = isSingleTap
        ? [
            (
              key: 'quick_log',
              title: 'Quick Log',
              subtitle: 'Haptic instant note entry',
            ),
            (
              key: 'toggle_expand',
              title: 'Expand Controls',
              subtitle: 'Show actions toolbar',
            ),
          ]
        : [
            (
              key: 'quick_menu',
              title: 'Modes Menu',
              subtitle: 'Open quick mode selector',
            ),
            (
              key: 'toggle_expand',
              title: 'Toggle Expand',
              subtitle: 'Show or hide toolbar',
            ),
          ];

    final renderBox = anchorContext.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (renderBox == null || overlay == null) return;

    final position = RelativeRect.fromRect(
      renderBox.localToGlobal(Offset.zero) & renderBox.size,
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: p.surface2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.border.withValues(alpha: 0.6), width: 0.8),
      ),
      elevation: 8,
      items: [
        for (final opt in options)
          PopupMenuItem<String>(
            value: opt.key,
            height: opt.subtitle.isNotEmpty ? 50 : 42,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        opt.title.localized(context),
                        style: TextStyle(
                          color: opt.key == currentVal ? p.accent : p.text,
                          fontSize: 13.5,
                          fontWeight: opt.key == currentVal
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      if (opt.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          opt.subtitle.localized(context),
                          style: TextStyle(color: p.text3, fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
                if (opt.key == currentVal) ...[
                  const SizedBox(width: 8),
                  Icon(CupertinoIcons.checkmark, size: 15, color: p.accent),
                ],
              ],
            ),
          ),
      ],
    );

    if (selected != null) {
      HapticFeedback.selectionClick();
      final prefs = await SharedPreferences.getInstance();
      if (isSingleTap) {
        await prefs.setString('floating_single_tap_action', selected);
        if (mounted) setState(() => _singleTapAction = selected);
      } else {
        await prefs.setString('floating_double_tap_action', selected);
        if (mounted) setState(() => _doubleTapAction = selected);
      }
      await _refreshFloatingServiceIfActive();
    }
  }

  Widget _buildEdgeSlider({
    required Palette p,
    required String title,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onChangeEnd,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.localized(context),
                style: NkTokens.typography
                    .subheadline(p.text)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                valueLabel,
                style: NkTokens.typography
                    .footnote(p.text2)
                    .copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: CupertinoSlider(
              min: min,
              max: max,
              divisions: divisions,
              value: value,
              activeColor: p.accent,
              thumbColor: p.text,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final defaultMode = widget.defaultMode;
    final tapDelay = widget.tapDelay;
    final enableNoteOnClick = widget.enableNoteOnClick;
    final logAfterUnlock = widget.logAfterUnlock;
    final unlockActionStyle = widget.unlockActionStyle;
    final showCheckpointsOnHome = widget.showCheckpointsOnHome;
    final hideCheckpointsFromTimeline = widget.hideCheckpointsFromTimeline;
    final delayIndex = delayValues.indexOf(tapDelay);

    return Column(
      children: [
        SettingsHeroHeader(
          p: p,
          icon: CupertinoIcons.hand_point_right_fill,
          title: 'Capture & Controls',
          subtitle:
              'Startup capture mode, tap delay, unlock triggers, and floating pill.',
          accentColor: p.green,
        ),
        SettingsGroup(
          p: p,
          title: 'Startup Mode',
          children: [
            SettingsRow(
              p: p,
              title: 'Single'.localized(context),
              subtitle: 'Every tap records a standalone moment.'.localized(
                context,
              ),
              trailing: defaultMode == 'single'
                  ? Icon(CupertinoIcons.checkmark, color: p.accent, size: 18)
                  : const SizedBox.shrink(),
              onTap: () {
                if (defaultMode == 'single') return;
                widget.onDefaultModeChanged('single');
              },
            ),
            SettingsRow(
              p: p,
              title: 'Two-Way'.localized(context),
              subtitle: 'Sessions are recorded as IN and OUT pairs.'.localized(
                context,
              ),
              trailing: defaultMode == 'two-way'
                  ? Icon(CupertinoIcons.checkmark, color: p.accent, size: 18)
                  : const SizedBox.shrink(),
              onTap: () {
                if (defaultMode == 'two-way') return;
                widget.onDefaultModeChanged('two-way');
              },
            ),
            SettingsRow(
              p: p,
              title: 'Last Used'.localized(context),
              subtitle:
                  'Resumes whichever mode was active when you last used the app.'
                      .localized(context),
              trailing: defaultMode == 'last-used'
                  ? Icon(CupertinoIcons.checkmark, color: p.accent, size: 18)
                  : const SizedBox.shrink(),
              onTap: () {
                if (defaultMode == 'last-used') return;
                widget.onDefaultModeChanged('last-used');
              },
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Defines the primary logging mode active when the app launches. Select Last Used to remember and restore your previous workflow.'
                  .localized(context),
        ),

        Glass(
          p: p,
          radius: 32,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tap Delay'.localized(context),
                    style: TextStyle(
                      color: p.text,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    delayLabel(tapDelay).localized(context),
                    style: TextStyle(color: p.text2, fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  DelayStepButton(
                    p: p,
                    icon: CupertinoIcons.minus,
                    enabled: (delayIndex < 0 ? 0 : delayIndex) > 0,
                    onTap: () {
                      final current = delayIndex < 0 ? 0 : delayIndex;
                      final next = delayValues[math.max(0, current - 1)];
                      NotekarHaptics.selection('standard');
                      widget.onTapDelayChanged(next);
                    },
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: CupertinoSlider(
                            min: 0,
                            max: 6,
                            divisions: 6,
                            value: (delayIndex < 0 ? 0 : delayIndex).toDouble(),
                            activeColor: p.accent,
                            thumbColor: p.text,
                            onChanged: (value) {
                              final next = delayValues[value.round()];
                              if (next == tapDelay) return;
                              NotekarHaptics.selection('soft');
                              widget.onTapDelayChanged(next);
                            },
                          ),
                        ),
                        Transform.translate(
                          offset: const Offset(0, -4),
                          child: SliderScale(p: p, activeValue: tapDelay),
                        ),
                      ],
                    ),
                  ),
                  DelayStepButton(
                    p: p,
                    icon: CupertinoIcons.plus,
                    enabled:
                        (delayIndex < 0 ? 0 : delayIndex) <
                        delayValues.length - 1,
                    onTap: () {
                      final current = delayIndex < 0 ? 0 : delayIndex;
                      final next =
                          delayValues[math.min(
                            delayValues.length - 1,
                            current + 1,
                          )];
                      NotekarHaptics.selection('standard');
                      widget.onTapDelayChanged(next);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Tap Delay prevents accidental rapid-fire logging by setting a cooldown between captured moments.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Note on Click',
              subtitle:
                  'Tap to compose a note before logging. When disabled, tapping logs instantly and holding prompts for a note.',
              color: p.accent,
              value: enableNoteOnClick,
              onChanged: widget.onEnableNoteOnClickChanged,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'When enabled, tap opens the note composer for both single moments and two-way sessions.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Floating Control Pill'.localized(context),
          insetDividers: true,
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Floating Control Pill'.localized(context),
              subtitle:
                  'Always-on Dynamic Island orb to start, stop, switch modes, and log from any screen. Auto-hides inside NoteKar and docks into an edge line.'
                      .localized(context),
              value: _floatingTimerEnabled,
              color: p.green,
              onChanged: _toggleFloatingTimer,
            ),
            if (_floatingTimerEnabled) ...[
              Builder(
                builder: (rowCtx) => SettingsRow(
                  p: p,
                  title: 'Single Tap'.localized(context),
                  status: _singleTapAction == 'quick_log'
                      ? 'Quick Log'.localized(context)
                      : 'Expand'.localized(context),
                  rowKind: 'none',
                  color: p.accent,
                  onTap: () => _showGesturePicker(rowCtx, isSingleTap: true),
                ),
              ),
              Builder(
                builder: (rowCtx) => SettingsRow(
                  p: p,
                  title: 'Double Tap'.localized(context),
                  status: _doubleTapAction == 'quick_menu'
                      ? 'Modes Menu'.localized(context)
                      : 'Expand'.localized(context),
                  rowKind: 'none',
                  color: p.accent,
                  onTap: () => _showGesturePicker(rowCtx, isSingleTap: false),
                ),
              ),
              SegmentedSetting(
                p: p,
                embedded: true,
                title: 'Bubble Size',
                value: _bubbleSize,
                values: const {
                  'small': 'Small',
                  'medium': 'Medium',
                  'large': 'Large',
                },
                onChanged: (val) async {
                  HapticFeedback.selectionClick();
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('floating_bubble_size', val);
                  if (mounted) setState(() => _bubbleSize = val);
                  await _refreshFloatingServiceIfActive();
                },
              ),
              _buildEdgeSlider(
                p: p,
                title: 'Edge Line Width',
                valueLabel: '${_edgeWidthDp}dp',
                value: _edgeWidthDp.toDouble(),
                min: 3,
                max: 12,
                divisions: 9,
                onChanged: (val) {
                  setState(() => _edgeWidthDp = val.round());
                },
                onChangeEnd: (val) async {
                  final rounded = val.round();
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('floating_edge_width_dp', rounded);
                  await _refreshFloatingServiceIfActive();
                },
              ),
              _buildEdgeSlider(
                p: p,
                title: 'Edge Line Height',
                valueLabel: '${_edgeHeightDp}dp',
                value: _edgeHeightDp.toDouble(),
                min: 40,
                max: 120,
                divisions: 16,
                onChanged: (val) {
                  setState(() => _edgeHeightDp = val.round());
                },
                onChangeEnd: (val) async {
                  final rounded = val.round();
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('floating_edge_height_dp', rounded);
                  await _refreshFloatingServiceIfActive();
                },
              ),
              _buildEdgeSlider(
                p: p,
                title: 'Edge Line Opacity',
                valueLabel: '$_edgeOpacity%',
                value: _edgeOpacity.toDouble(),
                min: 35,
                max: 100,
                divisions: 13,
                onChanged: (val) {
                  setState(() => _edgeOpacity = val.round());
                },
                onChangeEnd: (val) async {
                  final rounded = val.round();
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('floating_edge_opacity', rounded);
                  await _refreshFloatingServiceIfActive();
                },
              ),
            ],
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Customize the docked edge line width, height, opacity, and bubble size for comfortable one-handed access.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Triggered Quick Logging',
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Log after unlock',
              subtitle:
                  'Prompt to quickly capture a note, habit checkpoint, or session when unlocking your phone.',
              color: p.accent,
              value: logAfterUnlock,
              onChanged: widget.onLogAfterUnlockChanged ?? (_) {},
            ),
            if (logAfterUnlock) ...[
              SettingsRow(
                p: p,
                title: 'Notification Alert'.localized(context),
                subtitle:
                    'Interactive heads-up alert with Note & Checkpoint actions.'
                        .localized(context),
                trailing: unlockActionStyle == 'notification'
                    ? Icon(CupertinoIcons.checkmark, color: p.accent, size: 18)
                    : const SizedBox.shrink(),
                onTap: () =>
                    widget.onUnlockActionStyleChanged?.call('notification'),
              ),
              SettingsRow(
                p: p,
                title: 'Floating Note Overlay'.localized(context),
                subtitle:
                    'Directly opens the lightweight floating quick note dialog.'
                        .localized(context),
                trailing: unlockActionStyle == 'quick_note'
                    ? Icon(CupertinoIcons.checkmark, color: p.accent, size: 18)
                    : const SizedBox.shrink(),
                onTap: () =>
                    widget.onUnlockActionStyleChanged?.call('quick_note'),
              ),
            ],
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Seamlessly captures state changes throughout the day without having to remember to open the app manually.'
                  .localized(context),
        ),
        SettingsGroup(
          p: p,
          title: 'Routine Habit Checkpoints',
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Show Habits on Home Canvas',
              subtitle:
                  'Display the quick habit logging bar on the home screen.',
              color: p.accent,
              value: showCheckpointsOnHome,
              onChanged: widget.onShowCheckpointsOnHomeChanged ?? (_) {},
            ),
            SettingsSwitchRow(
              p: p,
              title: 'Hide Habits from Main Timeline',
              subtitle:
                  'Keep the main Life Ledger focused on deep work and focus sessions by filtering routine habits.',
              color: p.accent,
              value: hideCheckpointsFromTimeline,
              onChanged: widget.onHideCheckpointsFromTimelineChanged ?? (_) {},
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Checkpoints are always accessible from the dedicated Checkpoints filter and Dashboard.'
                  .localized(context),
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }
}
