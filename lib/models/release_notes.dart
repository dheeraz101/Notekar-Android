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
  static const String date = 'December 7, 2026';
  static const String edition =
      'iOS 27 Liquid Glass, Capture Alive & Ocean Accents';

  /// Concise, friendly everyday-user highlights for v8.0.1 ("What's New").
  static const List<ReleaseHighlight> userHighlights = [
    ReleaseHighlight(
      title: 'Capture Alive (Photo & 10s Video)',
      summary:
          'Tap to snap a photo or hold up to 10 seconds for a looping clip—review, add a caption, and save straight to History.',
      group: 'Capture & Media',
      icon: CupertinoIcons.camera_fill,
      tint: Color(0xFF007AFF),
    ),
    ReleaseHighlight(
      title: 'iOS 27 Glass, Pills & Ocean Accents',
      summary:
          'True capsule buttons, frosted top scroll fade, and a full-ocean Accent Pond with 11 animated fish species.',
      group: 'Design & Craft',
      icon: CupertinoIcons.sparkles,
      tint: Color(0xFF5856D6),
    ),
    ReleaseHighlight(
      title: 'Dynamic Island Bubble & Widgets',
      summary:
          'Redesigned floating orb/pill with custom edge-line sizing, distinct Quick Settings tile icons, and 4 cleaner Home widgets.',
      group: 'Android & Flow',
      icon: CupertinoIcons.circle_grid_3x3_fill,
      tint: Color(0xFF34C759),
    ),
    ReleaseHighlight(
      title: 'Cleaner Insights & Smarter Tags',
      summary:
          'Unified Insights Hub, gentle Life Audit phrasing, fixed #tag autocomplete, and local Mode suggestions.',
      group: 'Daily Flow',
      icon: CupertinoIcons.chart_bar_fill,
      tint: Color(0xFFFF9500),
    ),
  ];

  /// In-depth developer-specific changelog for current version v8.0.1 only.
  static const List<ReleaseHighlight> developerHighlights = [
    ReleaseHighlight(
      title: '[DS-27] Enforced iOS 27 Component Library',
      summary:
          'Unified NkButton (StadiumBorder), NkAlertDialog, NkToast, NkIconButton, and NkScrollEdgeFade; enforced via design_system_enforcement_test.dart.',
      group: 'Architecture',
      icon: CupertinoIcons.layers_fill,
      tint: Color(0xFF5856D6),
    ),
    ReleaseHighlight(
      title: '[GPU-02] Skia/Impeller GLSL Shaders & SVG Pond',
      summary:
          'Added liquid_glass_sheen.frag & ocean_caustics.frag via FragmentProgram, plus 11 offline SVG fish species in assets/fish/.',
      group: 'Architecture',
      icon: CupertinoIcons.wand_stars,
      tint: Color(0xFF007AFF),
    ),
    ReleaseHighlight(
      title: '[CAM-03] Native CameraX CaptureAliveActivity',
      summary:
          'Added Moment.videoPath/videoDurationMs/videoThumbnailPath, MediaStorageService videos/ sandbox, and inline looping VideoPlayer.',
      group: 'Native/Android',
      icon: CupertinoIcons.videocam_fill,
      tint: Color(0xFFFF2D55),
    ),
    ReleaseHighlight(
      title: '[AND-04] iOS 27 Notifications & R8/OOM Hardening',
      summary:
          'Added DecoratedCustomViewStyle day/night cards (API 26-35), NkLiveNotificationHelper (API 36+), R8 keep rules, and Bitmap inSampleSize.',
      group: 'Native/Android',
      icon: CupertinoIcons.shield_lefthalf_fill,
      tint: Color(0xFF34C759),
    ),
    ReleaseHighlight(
      title: '[CLN-05] Dead-Code Pruning & Hub Consolidation',
      summary:
          'Pruned 27 dead/bloat Dart files, retired ProjectService, merged SettingsDashboardPage into ExecutiveIntelligenceHubScreen, and condensed sobriety_milestones.',
      group: 'Fixes & Perf',
      icon: CupertinoIcons.bolt_fill,
      tint: Color(0xFFFF9500),
    ),
    ReleaseHighlight(
      title: '[TEST-06] Design System & Regression Gate',
      summary:
          'Verified 683+ widget/unit tests, 0-violation DS enforcement scan, and Android :app:assembleDebug.',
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
