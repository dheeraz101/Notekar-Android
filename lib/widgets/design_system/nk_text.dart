import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';

enum NkTextVariant {
  largeTitle,
  title1,
  title2,
  title3,
  headline,
  body,
  callout,
  subheadline,
  footnote,
  caption1,
  caption2,
}

/// Standardized Apple HIG typography widget for NoteKar.
class NkText extends StatelessWidget {
  const NkText(
    this.text, {
    super.key,
    required this.p,
    this.variant = NkTextVariant.body,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  });

  const NkText.largeTitle(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.largeTitle;

  const NkText.title1(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.title1;

  const NkText.title2(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.title2;

  const NkText.title3(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.title3;

  const NkText.headline(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.headline;

  const NkText.body(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.body;

  const NkText.callout(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.callout;

  const NkText.subheadline(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.subheadline;

  const NkText.footnote(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.footnote;

  const NkText.caption1(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.caption1;

  const NkText.caption2(
    this.text, {
    super.key,
    required this.p,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.tabularFigures = false,
  }) : variant = NkTextVariant.caption2;

  final String text;
  final Palette p;
  final NkTextVariant variant;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool tabularFigures;

  TextStyle _baseStyle(Color resolvedColor) {
    switch (variant) {
      case NkTextVariant.largeTitle:
        return NkTokens.typography.largeTitle(resolvedColor);
      case NkTextVariant.title1:
        return NkTokens.typography.title1(resolvedColor);
      case NkTextVariant.title2:
        return NkTokens.typography.title2(resolvedColor);
      case NkTextVariant.title3:
        return NkTokens.typography.title3(resolvedColor);
      case NkTextVariant.headline:
        return NkTokens.typography.headline(resolvedColor);
      case NkTextVariant.body:
        return NkTokens.typography.body(resolvedColor);
      case NkTextVariant.callout:
        return NkTokens.typography.callout(resolvedColor);
      case NkTextVariant.subheadline:
        return NkTokens.typography.subheadline(resolvedColor);
      case NkTextVariant.footnote:
        return NkTokens.typography.footnote(resolvedColor);
      case NkTextVariant.caption1:
        return NkTokens.typography.caption(resolvedColor);
      case NkTextVariant.caption2:
        return NkTokens.typography.caption2(resolvedColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedColor =
        color ??
        switch (variant) {
          NkTextVariant.footnote ||
          NkTextVariant.caption1 ||
          NkTextVariant.caption2 => p.text2,
          _ => p.text,
        };

    final style = _baseStyle(resolvedColor).copyWith(
      fontWeight: fontWeight,
      fontFeatures: tabularFigures
          ? const [FontFeature.tabularFigures()]
          : null,
    );

    return Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
