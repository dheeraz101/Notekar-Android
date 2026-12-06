import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/settings_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dedicated Apple HIG settings page for Targets & Goals.
class TargetsProjectsSettingsPage extends StatefulWidget {
  const TargetsProjectsSettingsPage({
    super.key,
    required this.p,
    this.onOpenCategory,
  });

  final Palette p;
  final void Function(String category, {required String parent})?
  onOpenCategory;

  @override
  State<TargetsProjectsSettingsPage> createState() =>
      _TargetsProjectsSettingsPageState();
}

class _TargetsProjectsSettingsPageState
    extends State<TargetsProjectsSettingsPage> {
  bool _reflectionEnabled = true;
  bool _celebrationEnabled = true;
  bool _dailyPacingEnabled = true;
  bool _autoTagEnabled = true;
  bool _exclusiveMode = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final concurrencyMode = prefs.getString('timer_concurrency_mode');
    final legacyExclusive = prefs.getBool('goals_exclusive_mode');
    if (mounted) {
      setState(() {
        _reflectionEnabled =
            prefs.getBool('goals_reflection_enabled') ??
            prefs.getBool('targets_session_reflection') ??
            prefs.getBool('projects_session_reflection') ??
            true;
        _celebrationEnabled =
            prefs.getBool('goals_celebration_enabled') ?? true;
        _dailyPacingEnabled =
            prefs.getBool('goals_daily_pacing_enabled') ?? true;
        _autoTagEnabled = prefs.getBool('goals_autotag_enabled') ?? true;
        _exclusiveMode = concurrencyMode != null
            ? concurrencyMode == 'exclusive'
            : (legacyExclusive ?? true);
      });
    }
  }

  Future<void> _toggleSetting(String key, bool val, VoidCallback update) async {
    HapticFeedback.lightImpact();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, val);
    if (key == 'goals_reflection_enabled') {
      await prefs.setBool('targets_session_reflection', val);
      await prefs.setBool('projects_session_reflection', val);
    } else if (key == 'goals_exclusive_mode') {
      await prefs.setString(
        'timer_concurrency_mode',
        val ? 'exclusive' : 'parallel',
      );
    }
    setState(update);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;

    return Column(
      children: [
        SettingsHeroHeader(
          p: p,
          icon: CupertinoIcons.flag_fill,
          title: 'Targets & Goals',
          subtitle: 'Allocation goals, daily pacing, and session reflections.',
          accentColor: p.accent,
        ),

        // 1. Session Reflections & Reviews Group
        SettingsGroup(
          p: p,
          title: 'Review & Reflection'.localized(context),
          insetDividers: true,
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Session Reflection'.localized(context),
              subtitle: 'Prompt for key takeaways when completing sessions'
                  .localized(context),
              value: _reflectionEnabled,
              color: p.accent,
              onChanged: (val) => _toggleSetting(
                'goals_reflection_enabled',
                val,
                () => _reflectionEnabled = val,
              ),
            ),
            SettingsSwitchRow(
              p: p,
              title: 'Milestone Celebration'.localized(context),
              subtitle: 'Tactile celebration when completing checkpoints'
                  .localized(context),
              value: _celebrationEnabled,
              color: p.green,
              onChanged: (val) => _toggleSetting(
                'goals_celebration_enabled',
                val,
                () => _celebrationEnabled = val,
              ),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Intentional reflections transform raw tracked duration into actionable knowledge.'
                  .localized(context),
        ),
        const SizedBox(height: 12),

        // 2. Deficit Pacing & Attribution
        SettingsGroup(
          p: p,
          title: 'Pacing & Attribution'.localized(context),
          insetDividers: true,
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Daily Deficit Pacing'.localized(context),
              subtitle: 'Calculate daily hours needed before deadline'
                  .localized(context),
              value: _dailyPacingEnabled,
              color: p.orange,
              onChanged: (val) => _toggleSetting(
                'goals_daily_pacing_enabled',
                val,
                () => _dailyPacingEnabled = val,
              ),
            ),
            SettingsSwitchRow(
              p: p,
              title: 'Auto-Tag Attribution'.localized(context),
              subtitle: 'Attach target tag to session moments'.localized(
                context,
              ),
              value: _autoTagEnabled,
              color: p.accent,
              onChanged: (val) => _toggleSetting(
                'goals_autotag_enabled',
                val,
                () => _autoTagEnabled = val,
              ),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Daily pacing computes remaining deficit and suggests realistic hours per day.'
                  .localized(context),
        ),
        const SizedBox(height: 12),

        // 3. Concurrency
        SettingsGroup(
          p: p,
          title: 'Concurrency'.localized(context),
          insetDividers: true,
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Exclusive Session Locking'.localized(context),
              subtitle: 'Focus on active target, pausing other modes'.localized(
                context,
              ),
              value: _exclusiveMode,
              color: p.accent,
              onChanged: (val) => _toggleSetting(
                'goals_exclusive_mode',
                val,
                () => _exclusiveMode = val,
              ),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Exclusive locking avoids unintentional overlapping across multiple concurrent focus modes.'
                  .localized(context),
        ),
        const SizedBox(height: 48),
      ],
    );
  }
}
