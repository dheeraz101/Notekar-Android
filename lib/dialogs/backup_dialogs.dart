import 'package:flutter/cupertino.dart';
import 'package:notekar/widgets/design_system/design_system.dart';
import 'package:notekar/models/backup_models.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';

class BackupImportPreviewDialog extends StatelessWidget {
  const BackupImportPreviewDialog({
    super.key,
    required this.p,
    required this.summary,
    this.blur = false,
    this.largeText = false,
  });

  final Palette p;
  final BackupDryRunSummary summary;
  final bool blur;
  final bool largeText;

  @override
  Widget build(BuildContext context) {
    final exported = summary.exportedAt == null
        ? 'Unknown date'
        : datePretty(summary.exportedAt!.millisecondsSinceEpoch);

    return AppSheet(
      p: p,
      title: 'Review Backup',
      blur: blur,
      largeText: largeText,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 410),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SettingsGroup(
              p: p,
              children: [
                BackupPreviewRow(
                  p: p,
                  label: 'Backup contains',
                  value:
                      '${summary.backupMoments} moments - ${summary.backupNotes} notes',
                  icon: CupertinoIcons.cloud_upload,
                  color: p.accent,
                ),
                BackupPreviewRow(
                  p: p,
                  label: 'Exported',
                  value: exported,
                  icon: CupertinoIcons.calendar,
                  color: p.green,
                ),
                BackupPreviewRow(
                  p: p,
                  label: 'New moments',
                  value: '${summary.newMoments}',
                  icon: CupertinoIcons.add_circled,
                  color: p.accent,
                ),
                BackupPreviewRow(
                  p: p,
                  label: 'Duplicates skipped',
                  value: '${summary.duplicatesSkipped}',
                  icon: CupertinoIcons.line_horizontal_3_decrease_circle,
                  color: p.orange,
                ),
                BackupPreviewRow(
                  p: p,
                  label: 'Settings to restore',
                  value: '${summary.settingsToRestore}',
                  icon: CupertinoIcons.slider_horizontal_3,
                  color: p.green,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Import merges new moments into this device. Existing moments stay in place.',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.text2, fontSize: 12, height: 1.35),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: NkButton.secondary(
                    p: p,
                    label: 'Cancel',
                    fullWidth: true,
                    isPill: true,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NkButton.primary(
                    p: p,
                    label: 'Import',
                    fullWidth: true,
                    isPill: true,
                    onPressed:
                        summary.newMoments == 0 &&
                            summary.settingsToRestore == 0
                        ? null
                        : () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BackupPreviewRow extends StatelessWidget {
  const BackupPreviewRow({
    super.key,
    required this.p,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final Palette p;
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: p.text, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: p.text2,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
