import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/models/release_notes.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/common_elements.dart';
import 'package:notekar/widgets/design_system/design_system.dart';

class ChangelogDialog extends StatelessWidget {
  const ChangelogDialog({
    super.key,
    required this.p,
    this.latestOnly = false,
    this.blur = false,
    this.largeText = false,
  });

  final Palette p;
  final bool latestOnly;
  final bool blur;
  final bool largeText;

  static Future<void> show(
    BuildContext context, {
    required Palette p,
    bool latestOnly = false,
    bool blur = false,
    bool largeText = false,
  }) {
    return AppSheet.show<void>(
      context: context,
      builder: (context) => ChangelogDialog(
        p: p,
        latestOnly: latestOnly,
        blur: blur,
        largeText: largeText,
      ),
    );
  }

  Future<void> _openWebChangelog(BuildContext context) async {
    HapticFeedback.selectionClick();
    await openExternalLinkSafely(
      context,
      p: p,
      url: ReleaseNotesData.webChangelogUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = latestOnly
        ? ReleaseNotesData.groupedUserHighlights
        : ReleaseNotesData.groupedDeveloperHighlights;

    return AppSheet(
      p: p,
      blur: blur,
      title: (latestOnly ? "What's New" : 'Changelog').localized(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReleaseHeroCard(p: p, isLatestOnly: latestOnly),
          const SizedBox(height: 10),

          for (final entry in grouped.entries) ...[
            ReleaseHighlightsGroupCard(
              p: p,
              groupTitle: entry.key,
              items: entry.value,
            ),
            const SizedBox(height: 10),
          ],

          if (!latestOnly) ...[
            NkCard.container(
              p: p,
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      CupertinoIcons.clock_fill,
                      color: p.accent,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Full Release History'.localized(context),
                          style: NkTokens.typography
                              .subheadline(p.text)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Explore all past versions on our website.'.localized(
                            context,
                          ),
                          style: NkTokens.typography.caption(p.text3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  NkButton.secondary(
                    p: p,
                    label: 'View Web'.localized(context),
                    isPill: true,
                    size: NkButtonSize.small,
                    onPressed: () => _openWebChangelog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          NkButton.primary(
            p: p,
            label: 'Got It'.localized(context),
            icon: CupertinoIcons.checkmark,
            isPill: true,
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
