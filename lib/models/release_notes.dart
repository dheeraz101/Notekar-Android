import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Divider;
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/design_system/design_system.dart';

class ReleaseHighlight {
  const ReleaseHighlight({
    required this.title,
    required this.summary,
    required this.group,
    required this.icon,
    required this.tint,
  });

  final String title;
  final String summary;
  final String group;
  final IconData icon;
  final Color tint;
}

class ReleaseNotesData {
  ReleaseNotesData._();

  static const String webChangelogUrl =
      'https://notekarapp.vercel.app/changelog.html';

  static const String version = '8.0.1';
  static const String date = 'November 20, 2026';
  static const String edition =
      'Apple HIG Refinements, Habit Flow & Asset Optimization';

  /// Concise, friendly everyday-user highlights for v8.0.1 ("What's New").
  static const List<ReleaseHighlight> userHighlights = [
    ReleaseHighlight(
      title: 'Faster Habit Logging',
      summary:
          'Filter your habits in History with one tap, or use quick 5m and 10m chips and custom timers.',
      group: 'Daily Flow',
      icon: CupertinoIcons.flag_fill,
      tint: Color(0xFF007AFF),
    ),
    ReleaseHighlight(
      title: 'Smoother, Lighter App',
      summary:
          'Optimized built-in avatars and banners so pages open faster while using less storage.',
      group: 'Speed & Polish',
      icon: CupertinoIcons.bolt_fill,
      tint: Color(0xFFFF2D55),
    ),
    ReleaseHighlight(
      title: 'Crisper Light Mode',
      summary:
          'Refined contrast, clean borders, and matched status bar icons for comfortable daytime reading.',
      group: 'Speed & Polish',
      icon: CupertinoIcons.sun_max_fill,
      tint: Color(0xFFFF9500),
    ),
    ReleaseHighlight(
      title: 'Reliable Updates & Themes',
      summary:
          'Your theme and accent choices stay saved across updates, with smoother in-app update downloads.',
      group: 'Reliability',
      icon: CupertinoIcons.checkmark_circle_fill,
      tint: Color(0xFF34C759),
    ),
  ];

  /// In-depth developer-specific changelog for current version v8.0.1 only.
  static const List<ReleaseHighlight> developerHighlights = [
    ReleaseHighlight(
      title: '[THEME-01] Dual-Key Theme Persistence',
      summary:
          'Persists theme & accent keys across SharedPreferences with live ValueNotifier propagation.',
      group: 'Architecture',
      icon: CupertinoIcons.paintbrush_fill,
      tint: Color(0xFF5856D6),
    ),
    ReleaseHighlight(
      title: '[HBT-02] Forward-Time Scheduling',
      summary:
          'Anchors startTime and advances endTime deterministically on habit duration mutations; adds 5m/10m + CupertinoTimerPicker.',
      group: 'Architecture',
      icon: CupertinoIcons.time,
      tint: Color(0xFF34C759),
    ),
    ReleaseHighlight(
      title: '[UPD-04] Multi-Hop GitHub S3 Updater',
      summary:
          'Handles up to 10-hop GitHub S3 redirects with multi-manifest SHA-256 checksum verification.',
      group: 'Native/Android',
      icon: CupertinoIcons.arrow_down_circle_fill,
      tint: Color(0xFF30B0C7),
    ),
    ReleaseHighlight(
      title: '[A11Y-03] 48dp Single-Log Touch Target',
      summary:
          'Elevated single-timestamp habit action to NkTouchTarget.minInteractive (48x48dp) with TalkBack semantics.',
      group: 'Native/Android',
      icon: CupertinoIcons.checkmark_circle_fill,
      tint: Color(0xFF30D158),
    ),
    ReleaseHighlight(
      title: '[PERF-05] 4.8 MB Asset Downsampling',
      summary:
          'Downsampled preset avatars and banners (-92.7% payload) for instant ImageCache decoding.',
      group: 'Fixes & Perf',
      icon: CupertinoIcons.bolt_fill,
      tint: Color(0xFFFF2D55),
    ),
    ReleaseHighlight(
      title: '[UI-06] Light Mode Token Parity',
      summary:
          'Applied #D1D1D6 hairline borders, deep graphite text tokens, and SystemUiOverlayStyle icon sync.',
      group: 'Fixes & Perf',
      icon: CupertinoIcons.sun_max_fill,
      tint: Color(0xFFFF9500),
    ),
    ReleaseHighlight(
      title: '[TEST-07] Regression & Isar Suite',
      summary:
          'Verified habit lifecycle, dual-key theme persistence, and 10-hop updater redirect handling.',
      group: 'Tests',
      icon: CupertinoIcons.checkmark_shield_fill,
      tint: Color(0xFF007AFF),
    ),
  ];

  static Map<String, List<ReleaseHighlight>> _group(
    List<ReleaseHighlight> items,
  ) {
    final map = <String, List<ReleaseHighlight>>{};
    for (final item in items) {
      map.putIfAbsent(item.group, () => []).add(item);
    }
    return map;
  }

  static Map<String, List<ReleaseHighlight>> get groupedUserHighlights =>
      _group(userHighlights);

  static Map<String, List<ReleaseHighlight>> get groupedDeveloperHighlights =>
      _group(developerHighlights);

  static Map<String, List<ReleaseHighlight>> get groupedHighlights =>
      groupedDeveloperHighlights;

  static List<ReleaseHighlight> get highlights => userHighlights;
}

/// Shared Apple HIG release header card with version capsule and date.
class ReleaseHeroCard extends StatelessWidget {
  const ReleaseHeroCard({
    super.key,
    required this.p,
    this.isLatestOnly = false,
  });

  final Palette p;
  final bool isLatestOnly;

  @override
  Widget build(BuildContext context) {
    return NkCard.container(
      p: p,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.14),
                  borderRadius: NkTokens.radii.pill,
                  border: Border.all(
                    color: p.accent.withValues(alpha: 0.35),
                    width: 0.75,
                  ),
                ),
                child: Text(
                  'v${ReleaseNotesData.version}',
                  style: NkTokens.typography
                      .caption(p.accent)
                      .copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.green.withValues(alpha: 0.14),
                  borderRadius: NkTokens.radii.pill,
                ),
                child: Text(
                  'STABLE'.localized(context),
                  style: NkTokens.typography
                      .caption2(p.green)
                      .copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ReleaseNotesData.date.localized(context),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NkTokens.typography.caption(p.text3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            (isLatestOnly ? "What's New in NoteKar" : 'Release Highlights')
                .localized(context),
            style: NkTokens.typography.title3(p.text),
          ),
          const SizedBox(height: 4),
          Text(
            ReleaseNotesData.edition.localized(context),
            style: NkTokens.typography.footnote(p.text2),
          ),
        ],
      ),
    );
  }
}

/// Shared grouped bullet highlights card using subtle SF-icon badges inside NkCard.
class ReleaseHighlightsGroupCard extends StatelessWidget {
  const ReleaseHighlightsGroupCard({
    super.key,
    required this.p,
    required this.groupTitle,
    required this.items,
  });

  final Palette p;
  final String groupTitle;
  final List<ReleaseHighlight> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
          child: Text(
            groupTitle.localized(context).toUpperCase(),
            style: NkTokens.typography
                .footnote(p.text3)
                .copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3),
          ),
        ),
        NkCard.container(
          p: p,
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                _HighlightRow(p: p, item: items[i]),
                if (i < items.length - 1)
                  Divider(
                    height: 18,
                    thickness: 0.5,
                    color: p.border.withValues(alpha: 0.35),
                    indent: 42,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({required this.p, required this.item});

  final Palette p;
  final ReleaseHighlight item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: item.tint.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Icon(item.icon, size: 15, color: item.tint),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title.localized(context),
                style: NkTokens.typography
                    .subheadline(p.text)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                item.summary.localized(context),
                style: NkTokens.typography
                    .footnote(p.text2)
                    .copyWith(height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
