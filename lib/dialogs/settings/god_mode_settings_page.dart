import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/settings_widgets.dart';

class GodModeSettingsPage extends StatelessWidget {
  const GodModeSettingsPage({
    super.key,
    required this.p,
    required this.currentTheme,
    required this.onThemeChanged,
    required this.totalMoments,
    required this.streakDays,
    required this.onRelockGodMode,
    this.onOpenAppIcons,
    this.onUnlockBuilds,
  });

  final Palette p;
  final String currentTheme;
  final ValueChanged<String> onThemeChanged;
  final int totalMoments;
  final int streakDays;
  final VoidCallback onRelockGodMode;
  final VoidCallback? onOpenAppIcons;
  final VoidCallback? onUnlockBuilds;

  Future<void> _confirmRevocation(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoTheme(
        data: CupertinoThemeData(
          brightness: !p.isDark ? Brightness.light : Brightness.dark,
          primaryColor: p.accent,
        ),
        child: CupertinoAlertDialog(
          title: Text('Disable Developer Perks?'.localized(ctx)),
          content: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'This will deactivate hidden themes, lock the Developer Perks icon, and remove the unlock card from history.'
                  .localized(ctx),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('Cancel'.localized(ctx)),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text('Disable Perks'.localized(ctx)),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      onRelockGodMode();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: spacing8),

        // Secret Themes Group
        SettingsGroup(
          p: p,
          title: 'Secret Developer Themes'.localized(context).toUpperCase(),
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.chevron_left_slash_chevron_right,
              title: 'Matrix Phosphor Terminal'.localized(context),
              subtitle: 'Monospace green on OLED black'.localized(context),
              trailing: currentTheme == 'matrix'
                  ? const Icon(
                      CupertinoIcons.checkmark,
                      color: Color(0xFF00FF41),
                      size: 20,
                    )
                  : const SizedBox.shrink(),
              color: const Color(0xFF00FF41),
              onTap: () {
                HapticFeedback.selectionClick();
                onThemeChanged(currentTheme == 'matrix' ? 'dark' : 'matrix');
              },
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.book,
              title: 'Kindle E-Ink Paperwhite'.localized(context),
              subtitle: '100% monochrome grayscale contrast'.localized(context),
              trailing: currentTheme == 'eink'
                  ? Icon(CupertinoIcons.checkmark, color: p.text, size: 20)
                  : const SizedBox.shrink(),
              color: p.text2,
              onTap: () {
                HapticFeedback.selectionClick();
                onThemeChanged(currentTheme == 'eink' ? 'dark' : 'eink');
              },
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text: 'Exclusive themes unlocked via Developer Perks.'.localized(
            context,
          ),
        ),

        const SizedBox(height: spacing12),

        // Exclusive God Mode App Icon Group
        SettingsGroup(
          p: p,
          title: 'Exclusive App Icon'.localized(context),
          children: [
            SettingsRow(
              p: p,
              customIcon: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'app_icons/g.png',
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                ),
              ),
              title: 'Developer Perks Icon'.localized(context),
              subtitle: 'Classic 2000s Aqua Gold Edition'.localized(context),
              status: 'Open'.localized(context),
              color: const Color(0xFFFFD700),
              onTap: () {
                HapticFeedback.selectionClick();
                onOpenAppIcons?.call();
              },
            ),
          ],
        ),

        const SizedBox(height: spacing12),

        // Direct Tester Access: Unlock Builds
        SettingsGroup(
          p: p,
          title: 'Direct Tester Access'.localized(context),
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.sparkles,
              title: 'Unlock Builds'.localized(context),
              subtitle: 'Unlock experimental build choose option directly'
                  .localized(context),
              status: 'Tester'.localized(context),
              color: const Color(0xFFFFD700),
              softIcon: true,
              onTap: () {
                HapticFeedback.selectionClick();
                onUnlockBuilds?.call();
              },
            ),
          ],
        ),

        const SizedBox(height: spacing12),

        // Lock Control
        SettingsGroup(
          p: p,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.lock_shield,
              title: 'Disable Developer Perks'.localized(context),
              subtitle: 'Deactivates hidden perks and relocks Developer Perks'
                  .localized(context),
              color: p.red,
              onTap: () => _confirmRevocation(context),
            ),
          ],
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }
}
