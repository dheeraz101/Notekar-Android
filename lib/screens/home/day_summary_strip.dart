import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/nk_icons.dart';
import 'package:notekar/utils/nk_tokens.dart';

/// Summary data for a single category tracked today.
class DayCategorySummary {
  const DayCategorySummary({
    required this.label,
    required this.duration,
    required this.color,
  });

  final String label;
  final Duration duration;
  final Color color;
}

/// Compact at-a-glance strip showing today's total tracked time and top categories.
class DaySummaryStrip extends StatelessWidget {
  const DaySummaryStrip({
    super.key,
    required this.totalTracked,
    required this.topCategories,
    this.onTap,
    this.maxCategories = 3,
  });

  final Duration totalTracked;
  final List<DayCategorySummary> topCategories;
  final VoidCallback? onTap;
  final int maxCategories;

  static String formatDuration(Duration d) {
    final totalMinutes = d.inMinutes;
    if (totalMinutes <= 0) return '0m';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final visibleCategories = topCategories.take(maxCategories).toList();

    return Material(
      color: p.surface,
      shape: ContinuousSquircleBorder(
        borderRadius: BorderRadius.circular(NkTokens.radii.cardCompactVal),
        side: BorderSide(color: p.border, width: NkTokens.borders.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: NkTokens.spacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(NkIcons.chartBar, size: 16, color: p.accent),
                  SizedBox(width: NkTokens.spacing.xs),
                  Text('Today', style: NkTypo.caption(p.text2)),
                  const Spacer(),
                  Text(
                    formatDuration(totalTracked),
                    style: NkTypo.headline(p.text).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              SizedBox(height: NkTokens.spacing.sm),
              if (visibleCategories.isEmpty)
                Text(
                  'No tracked sessions today',
                  style: NkTypo.subhead(p.text3),
                )
              else
                Wrap(
                  spacing: NkTokens.spacing.sm,
                  runSpacing: NkTokens.spacing.xs,
                  children: [
                    for (final cat in visibleCategories)
                      _CategoryPill(category: cat, palette: p),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.category, required this.palette});

  final DayCategorySummary category;
  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: NkTokens.spacing.sm,
        vertical: NkTokens.spacing.xs,
      ),
      decoration: ShapeDecoration(
        color: palette.surface2,
        shape: ContinuousSquircleBorder(
          borderRadius: BorderRadius.circular(NkTokens.radii.smVal),
          side: BorderSide(
            color: palette.border,
            width: NkTokens.borders.hairline,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: category.color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: NkTokens.spacing.xs),
          Text(category.label, style: NkTypo.caption(palette.text)),
          SizedBox(width: NkTokens.spacing.xs),
          Text(
            DaySummaryStrip.formatDuration(category.duration),
            style: NkTypo.caption(
              palette.text2,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}
