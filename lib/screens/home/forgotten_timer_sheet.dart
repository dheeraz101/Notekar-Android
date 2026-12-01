import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/screens/home/day_summary_strip.dart';
import 'package:notekar/utils/nk_icons.dart';
import 'package:notekar/utils/nk_tokens.dart';

/// Bottom sheet prompting the user about a session running longer than 4 hours.
class ForgottenTimerSheet extends StatelessWidget {
  const ForgottenTimerSheet({
    super.key,
    required this.sessionLabel,
    required this.startedAt,
    required this.elapsed,
    required this.onEndNow,
    required this.onSetCustomEndTime,
    required this.onKeepRunning,
  });

  static const Duration threshold = Duration(hours: 4);

  final String sessionLabel;
  final DateTime startedAt;
  final Duration elapsed;
  final VoidCallback onEndNow;
  final ValueChanged<DateTime> onSetCustomEndTime;
  final VoidCallback onKeepRunning;

  static Future<void> show(
    BuildContext context, {
    required String sessionLabel,
    required DateTime startedAt,
    required Duration elapsed,
    required VoidCallback onEndNow,
    required ValueChanged<DateTime> onSetCustomEndTime,
    required VoidCallback onKeepRunning,
  }) {
    final p = context.palette;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      isScrollControlled: true,
      shape: ContinuousSquircleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NkTokens.radii.cardVal),
        ),
      ),
      builder: (ctx) => ForgottenTimerSheet(
        sessionLabel: sessionLabel,
        startedAt: startedAt,
        elapsed: elapsed,
        onEndNow: onEndNow,
        onSetCustomEndTime: onSetCustomEndTime,
        onKeepRunning: onKeepRunning,
      ),
    );
  }

  Future<void> _pickCustomEndTime(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (picked == null || !context.mounted) return;

    var customEnd = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    if (customEnd.isBefore(startedAt)) {
      customEnd = startedAt;
    }
    Navigator.of(context).pop();
    onSetCustomEndTime(customEnd);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final elapsedText = DaySummaryStrip.formatDuration(elapsed);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          NkTokens.spacing.xl,
          NkTokens.spacing.md,
          NkTokens.spacing.xl,
          NkTokens.spacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: NkTokens.spacing.lg),
            Row(
              children: [
                Icon(NkIcons.warning, color: p.orange, size: 22),
                SizedBox(width: NkTokens.spacing.sm),
                Expanded(
                  child: Text(
                    'Timer running over 4h',
                    style: NkTypo.title(p.text),
                  ),
                ),
              ],
            ),
            SizedBox(height: NkTokens.spacing.xs),
            Text(
              '$sessionLabel • $elapsedText elapsed',
              style: NkTypo.subhead(p.text2),
            ),
            SizedBox(height: NkTokens.spacing.xl),
            _SheetActionButton(
              icon: NkIcons.stop,
              label: 'End now',
              backgroundColor: p.red,
              foregroundColor: Colors.white,
              onPressed: () {
                Navigator.of(context).pop();
                onEndNow();
              },
            ),
            SizedBox(height: NkTokens.spacing.sm),
            _SheetActionButton(
              icon: NkIcons.history,
              label: 'Set custom end time',
              backgroundColor: p.surface2,
              foregroundColor: p.text,
              borderColor: p.border,
              onPressed: () => _pickCustomEndTime(context),
            ),
            SizedBox(height: NkTokens.spacing.sm),
            _SheetActionButton(
              icon: NkIcons.play,
              label: 'Keep running',
              backgroundColor: Colors.transparent,
              foregroundColor: p.text2,
              onPressed: () {
                Navigator.of(context).pop();
                onKeepRunning();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetActionButton extends StatelessWidget {
  const _SheetActionButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Material(
        color: backgroundColor,
        shape: ContinuousSquircleBorder(
          borderRadius: BorderRadius.circular(NkTokens.radii.buttonVal),
          side: borderColor != null
              ? BorderSide(
                  color: borderColor!,
                  width: NkTokens.borders.hairline,
                )
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: NkTokens.spacing.lg,
              vertical: NkTokens.spacing.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: foregroundColor),
                SizedBox(width: NkTokens.spacing.sm),
                Text(label, style: NkTypo.headline(foregroundColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
