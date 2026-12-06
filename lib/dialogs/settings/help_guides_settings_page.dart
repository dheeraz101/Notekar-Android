import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/models/release_notes.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/settings_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HelpGuidesSettingsPage extends StatelessWidget {
  const HelpGuidesSettingsPage({
    super.key,
    required this.p,
    required this.onOpenCategory,
  });

  final Palette p;
  final void Function(String category, {required String parent}) onOpenCategory;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: spacing8),
        SettingsGroup(
          p: p,
          title: 'Philosophy'.localized(context),
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              title: 'App Philosophy'.localized(context),
              color: p.accent,
              status: 'Manifesto'.localized(context),
              trailing: Icon(
                CupertinoIcons.chevron_forward,
                color: p.text3,
                size: 20,
              ),
              onTap: () =>
                  onOpenCategory('App Philosophy', parent: 'Help & Guides'),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Our guiding convictions: why NoteKar is built offline-first, rejects telemetry, and treats human attention with reverence.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Documentation',
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.book,
              title: 'Guides'.localized(context),
              color: p.accent,
              status: 'Tutorials'.localized(context),
              onTap: () => onOpenCategory('Guides', parent: 'Help & Guides'),
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.question_circle,
              title: 'Help'.localized(context),
              color: p.orange,
              status: 'FAQ'.localized(context),
              onTap: () => onOpenCategory('Help', parent: 'Help & Guides'),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Explore interactive tutorials for tap logging, modes, widgets, duration calculations, and troubleshooting.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Build'.localized(context),
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              title: 'Version'.localized(context),
              color: p.accent,
              status: ReleaseNotesData.version,
            ),
            SettingsRow(
              p: p,
              title: 'Build number'.localized(context),
              color: p.accent,
              status: '26112001',
            ),
            SettingsRow(
              p: p,
              title: 'Release date'.localized(context),
              color: p.accent,
              status: ReleaseNotesData.date,
            ),
            FutureBuilder<String>(
              future: _loadLastUpdateChecked(),
              builder: (context, snapshot) {
                return SettingsRow(
                  p: p,
                  title: 'Last update checked'.localized(context),
                  color: p.accent,
                  status: snapshot.data ?? 'Never'.localized(context),
                );
              },
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Current installed build metadata, release date, and last local update check timestamp.'
                  .localized(context),
        ),

        SettingsGroup(
          p: p,
          title: 'Legal & Compliance',
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.doc_text,
              title: 'Licenses'.localized(context),
              color: p.accent,
              status: 'Open Source'.localized(context),
              onTap: () => onOpenCategory('Licenses', parent: 'Help & Guides'),
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.doc,
              title: 'Terms of Use'.localized(context),
              color: p.orange,
              status: 'MIT'.localized(context),
              onTap: () =>
                  onOpenCategory('Terms of Use', parent: 'Help & Guides'),
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.shield,
              title: 'Privacy Policy'.localized(context),
              color: p.green,
              status: 'Offline-First'.localized(context),
              onTap: () =>
                  onOpenCategory('Privacy Policy', parent: 'Help & Guides'),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Review open-source licenses, app usage terms, and offline-first privacy policies.'
                  .localized(context),
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }

  Future<String> _loadLastUpdateChecked() async {
    final prefs = await SharedPreferences.getInstance();
    final ms =
        prefs.getInt('last_update_check_ms') ??
        prefs.getInt('last_update_check');
    if (ms == null || ms <= 0) return 'Never';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    return DateFormat('MMM d, h:mm a').format(dt);
  }
}
