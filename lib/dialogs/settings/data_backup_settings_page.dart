import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/dialogs/reset_sheets.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/common_elements.dart';
import 'package:notekar/widgets/design_system/design_system.dart';
import 'package:notekar/widgets/settings_widgets.dart';

class DataBackupSettingsPage extends StatelessWidget {
  const DataBackupSettingsPage({
    super.key,
    required this.p,
    required this.subCategory,
    required this.entriesCount,
    required this.dataHealthStatus,
    required this.backupReminderDays,
    required this.onBackupReminderDaysChanged,
    required this.onExportCsv,
    required this.onExportRecentCsv,
    required this.onExportJson,
    this.onExportMarkdown,
    this.onExportCalendar,
    required this.onExportBackup,
    this.onExportVaultBackup,
    required this.onImportBackup,
    required this.onRestoreBackupFromString,
    required this.onSaveQuickBackup,
    required this.onOpenCategory,
    this.onLearnMoreBeta,
    this.dateRangeLabel,
    this.mediaCompletenessLabel,
    this.lastExportAt,
  });

  final Palette p;
  final String
  subCategory; // 'Data & Backup', 'Backup & Export', 'Backup Status'
  final int entriesCount;
  final String dataHealthStatus;
  final int backupReminderDays;
  final ValueChanged<int> onBackupReminderDaysChanged;
  final VoidCallback onExportCsv;
  final VoidCallback onExportRecentCsv;
  final VoidCallback onExportJson;
  final VoidCallback? onExportMarkdown;
  final VoidCallback? onExportCalendar;
  final VoidCallback onExportBackup;
  final VoidCallback? onExportVaultBackup;
  final VoidCallback onImportBackup;
  final Future<bool> Function(String content) onRestoreBackupFromString;
  final VoidCallback onSaveQuickBackup;
  final void Function(String category, {required String parent}) onOpenCategory;
  final VoidCallback? onLearnMoreBeta;
  final String? dateRangeLabel;
  final String? mediaCompletenessLabel;
  final int? lastExportAt;

  @override
  Widget build(BuildContext context) {
    if (subCategory == 'Data & Backup') {
      return _buildMain(context);
    } else if (subCategory == 'Backup & Export') {
      return _buildExport(context);
    } else if (subCategory == 'Backup Status') {
      return _buildStatus(context);
    }
    return const SizedBox.shrink();
  }

  Widget _buildMain(BuildContext context) {
    return Column(
      children: [
        SettingsHeroHeader(
          p: p,
          icon: CupertinoIcons.lock_shield_fill,
          title: 'Sovereign Vault & Backups',
          subtitle:
              'Your moments and private reflections are kept strictly offline on this device. Create encrypted exports or snapshot backups.',
          accentColor: p.green,
        ),
        SettingsGroup(
          p: p,
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.archivebox,
              title: 'Backup & Export'.localized(context),
              status: '$entriesCount ${'Logs'.localized(context)}',
              color: p.green,
              onTap: () =>
                  onOpenCategory('Backup & Export', parent: 'Data & Backup'),
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.shield,
              title: 'Backup Status'.localized(context),
              status: dataHealthStatus,
              color: p.accent,
              onTap: () =>
                  onOpenCategory('Backup Status', parent: 'Data & Backup'),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'NoteKar uses a private offline database. Use these tools to secure your history via manual exports.'
                  .localized(context),
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }

  Widget _buildExport(BuildContext context) {
    final lastExportLabel = lastExportAt != null
        ? datePretty(lastExportAt!)
        : 'Never'.localized(context);

    return Column(
      children: [
        const SizedBox(height: spacing8),
        SettingsGroup(
          p: p,
          title: 'Export Summary',
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.doc_text,
              title: 'Entries'.localized(context),
              status: '$entriesCount',
              color: p.accent,
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.calendar,
              title: 'Date Range'.localized(context),
              status: dateRangeLabel ?? 'No entries'.localized(context),
              color: p.green,
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.photo,
              title: 'Media'.localized(context),
              status:
                  mediaCompletenessLabel ??
                  'No media attachments'.localized(context),
              color: p.orange,
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.clock,
              title: 'Last Export'.localized(context),
              status: lastExportLabel,
              color: p.accent,
            ),
          ],
        ),
        SettingsGroup(
          p: p,
          title: 'Backup Schedule',
          children: [
            for (final days in [0, 7, 14, 30])
              SettingsRow(
                p: p,
                title: days == 0
                    ? 'Disabled'.localized(context)
                    : 'Every $days Days'.localized(context),
                trailing: backupReminderDays == days
                    ? Icon(CupertinoIcons.checkmark, color: p.accent, size: 18)
                    : const SizedBox.shrink(),
                onTap: () {
                  if (backupReminderDays == days) return;
                  onBackupReminderDaysChanged(days);
                },
              ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text: backupReminderDays == 0
              ? 'Reminders are currently disabled. Set an interval to be reminded to safeguard your data.'
                    .localized(context)
              : 'NoteKar will prompt for a backup every $backupReminderDays days.'
                    .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'CSV Export',
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.table,
              title: 'Export CSV'.localized(context),
              status: 'Table'.localized(context),
              color: p.green,
              rowKind: 'link',
              onTap: onExportCsv,
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.calendar,
              title: 'Export Last 7 Days'.localized(context),
              status: 'Recent'.localized(context),
              color: p.green,
              rowKind: 'link',
              onTap: onExportRecentCsv,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Export moments to standard CSV formats. "Export CSV" saves your entire history, while "Export Last 7 Days" saves only recent records.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'JSON Export',
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.chevron_left_slash_chevron_right,
              title: 'Export JSON'.localized(context),
              status: 'Dev'.localized(context),
              color: p.accent,
              rowKind: 'link',
              onTap: onExportJson,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Export moments to developer-friendly JSON format for advanced integrations and data portability.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Markdown Journal',
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.doc_text,
              title: 'Export Journal (.md)'.localized(context),
              status: 'Markdown'.localized(context),
              color: const Color(0xFF7000FF),
              rowKind: 'link',
              onTap: onExportMarkdown,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Generates date-grouped Markdown tables compatible with Obsidian, Logseq, and Notion.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Calendar Sessions',
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.calendar,
              title: 'Export Calendar (.ics)'.localized(context),
              status: 'Calendar'.localized(context),
              color: p.orange,
              rowKind: 'link',
              onTap: onExportCalendar,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Converts Two-Way intervals into standard calendar events for Google Calendar, Outlook, and Samsung Calendar.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Database Backups',
          insetDividers: true,
          children: [
            if (onExportVaultBackup != null)
              SettingsRow(
                p: p,
                icon: CupertinoIcons.lock_shield,
                title: 'Export Encrypted Vault (.notekar-vault)'.localized(
                  context,
                ),
                status: 'Encrypted'.localized(context),
                color: p.green,
                rowKind: 'link',
                onTap: onExportVaultBackup!,
              ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.archivebox,
              title: 'Export Backup'.localized(context),
              status: 'Full'.localized(context),
              color: p.accent,
              rowKind: 'link',
              onTap: onExportBackup,
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.arrow_up_doc,
              title: 'Import Backup'.localized(context),
              status: 'Restore'.localized(context),
              color: p.orange,
              rowKind: 'link',
              onTap: onImportBackup,
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.folder,
              title: 'Local Backups'.localized(context),
              status: 'Manage'.localized(context),
              color: p.accent,
              onTap: () =>
                  onOpenCategory('Local Backups', parent: 'Data & Backup'),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Manage complete database backups. Safely archive your entire history or restore it when migrating to another device.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Third-Party Migration',
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.arrow_right_arrow_left,
              title: 'Migrate from Other Apps'.localized(context),
              status: 'Import'.localized(context),
              color: const Color(0xFF00E5FF),
              rowKind: 'link',
              onTap: onImportBackup,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Seamlessly import your history from external habit and time trackers. Currently, only Loop Habit Tracker (.csv) and HabitKit (.json) are supported. Support for additional third-party applications will be included in upcoming updates.'
                  .localized(context),
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }

  Widget _buildStatus(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: spacing8),
        SettingsGroup(
          p: p,
          title: 'Active Protection',
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.device_phone_portrait,
              title: 'Android Backup'.localized(context),
              color: p.green,
              status: 'Active'.localized(context),
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.heart,
              title: 'Data Health'.localized(context),
              color: p.green,
              status: dataHealthStatus,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Android OS auto-backup preserves app preferences only. Your moments and notes stay 100% local and private to this device.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Cloud & Sync (Planned)',
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.lock,
              title: 'Encrypted Backup'.localized(context),
              color: p.orange,
              status: 'Planned'.localized(context),
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.cloud,
              title: 'Google Drive Backup'.localized(context),
              color: p.orange,
              status: 'Planned'.localized(context),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Planned cloud features will provide direct cloud synchronization across your personal devices.'
                  .localized(context),
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }
}

class LocalBackupsPage extends StatefulWidget {
  const LocalBackupsPage({
    super.key,
    required this.p,
    required this.onRestore,
    required this.onCreateQuickBackup,
  });

  final Palette p;
  final Future<bool> Function(String content) onRestore;
  final VoidCallback onCreateQuickBackup;

  @override
  State<LocalBackupsPage> createState() => _LocalBackupsPageState();
}

class _LocalBackupsPageState extends State<LocalBackupsPage> {
  List<File> _backupFiles = [];
  Map<String, FileStat> _backupStats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    setState(() => _loading = true);
    try {
      const channel = MethodChannel('notekar/files');
      final dataDir = await channel.invokeMethod<String>('appDataDir');
      if (dataDir == null) {
        setState(() {
          _backupFiles = [];
          _backupStats = {};
          _loading = false;
        });
        return;
      }
      final dir = Directory('$dataDir/local_backups');
      if (await dir.exists()) {
        final List<FileSystemEntity> entities = await dir.list().toList();
        final List<File> files = entities
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList();
        final statPairs = await Future.wait(
          files.map((file) async => MapEntry(file.path, await file.stat())),
        );
        final Map<String, FileStat> stats = Map.fromEntries(statPairs);
        files.sort((a, b) {
          final aTime =
              stats[a.path]?.modified ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime =
              stats[b.path]?.modified ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
        });
        setState(() {
          _backupFiles = files;
          _backupStats = stats;
          _loading = false;
        });
      } else {
        setState(() {
          _backupFiles = [];
          _backupStats = {};
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _backupFiles = [];
        _backupStats = {};
        _loading = false;
      });
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final minuteStr = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year} - $hour:$minuteStr $period';
  }

  Future<void> _deleteBackup(File file) async {
    try {
      await file.delete();
      await _loadBackups();
    } catch (_) {}
  }

  Future<void> _restoreFile(File file) async {
    AppHaptics.warning();
    final confirmed = await showIosConfirmSheet(
      context,
      p: widget.p,
      title: 'Restore Database Backup?'.localized(context),
      message:
          'Restoring this backup will replace current timeline sessions and categories. Any unsaved changes may be overwritten.'
              .localized(context),
      confirmLabel: 'Restore'.localized(context),
      isDestructive: true,
      icon: CupertinoIcons.arrow_counterclockwise,
    );
    if (!confirmed) return;

    try {
      final content = file.readAsStringSync();
      final success = await widget.onRestore(content);
      if (success) {
        // Success toast is shown in note_kar_home, reload backups just in case
        await _loadBackups();
      }
    } catch (_) {
      if (!mounted) return;
      showIosPillToast(
        context: context,
        p: widget.p,
        message: 'Failed to read local backup file'.localized(context),
        icon: CupertinoIcons.exclamationmark_triangle_fill,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: spacing8),
        SettingsPageDescription(
          p: p,
          text:
              'Restore previous database states locally with a single tap. Backups here are stored securely inside your local app sandbox.'
                  .localized(context),
        ),
        const SizedBox(height: spacing12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: spacing16),
          child: NkButton.primary(
            p: p,
            fullWidth: true,
            icon: CupertinoIcons.plus_square,
            label: 'Create Quick Local Backup'.localized(context),
            onPressed: () async {
              widget.onCreateQuickBackup();
              await Future<void>.delayed(const Duration(milliseconds: 300));
              await _loadBackups();
            },
          ),
        ),
        const SizedBox(height: spacing16),
        if (_loading)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(spacing32),
              child: CupertinoActivityIndicator(radius: 12, color: p.accent),
            ),
          )
        else if (_backupFiles.isEmpty)
          NkEmptyState(
            p: p,
            icon: CupertinoIcons.folder,
            title: 'No Local Backups Found'.localized(context),
            subtitle:
                'Tap the button above to create an immediate local snapshot.'
                    .localized(context),
          )
        else
          SettingsGroup(
            p: p,
            title: 'Backup History',
            insetDividers: true,
            children: [for (final file in _backupFiles) _buildBackupRow(file)],
          ),
        const SizedBox(height: spacing48),
      ],
    );
  }

  Future<void> _confirmDeleteBackup(File file) async {
    AppHaptics.warning();
    final confirmed = await showIosConfirmSheet(
      context,
      p: widget.p,
      title: 'Delete Backup?',
      message: 'This local backup file will be erased permanently.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: CupertinoIcons.trash_fill,
    );
    if (confirmed) {
      await _deleteBackup(file);
    }
  }

  Widget _buildBackupRow(File file) {
    final p = widget.p;
    final stat = _backupStats[file.path];
    final modified = stat?.modified ?? DateTime.now();
    final size = stat?.size ?? 0;
    final dateFormatted = _formatDate(modified);
    final sizeFormatted = _formatSize(size);

    return Dismissible(
      key: Key(file.path),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        AppHaptics.warning();
        return await showIosConfirmSheet(
          context,
          p: widget.p,
          title: 'Delete Backup?'.localized(context),
          message: 'This local backup file will be erased permanently.'
              .localized(context),
          confirmLabel: 'Delete'.localized(context),
          isDestructive: true,
          icon: CupertinoIcons.trash_fill,
        );
      },
      background: Container(
        color: p.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(CupertinoIcons.trash, color: Colors.white),
      ),
      onDismissed: (direction) => _deleteBackup(file),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: spacing16,
            vertical: spacing8,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(CupertinoIcons.folder, color: p.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateFormatted,
                      style: TextStyle(
                        color: p.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sizeFormatted,
                      style: TextStyle(color: p.text3, fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Restore Backup',
                icon: Icon(
                  CupertinoIcons.arrow_counterclockwise,
                  color: p.accent,
                  size: 18,
                ),
                onPressed: () => _restoreFile(file),
              ),
              IconButton(
                tooltip: 'Delete Backup',
                icon: Icon(
                  CupertinoIcons.trash_fill,
                  color: p.red.withValues(alpha: 0.8),
                  size: 20,
                ),
                onPressed: () => _confirmDeleteBackup(file),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
