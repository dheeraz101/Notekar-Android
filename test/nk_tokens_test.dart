import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/nk_tokens.dart';

void main() {
  group('NkTypo', () {
    test('provides canonical sizes, weights, and tracking', () {
      const color = Color(0xFFFFFFFF);

      final displayClock = NkTypo.displayClock(color);
      expect(displayClock.fontFamily, 'Inter');
      expect(displayClock.fontSize, 88.0);
      expect(displayClock.fontWeight, FontWeight.w800);
      expect(displayClock.letterSpacing, -2.5);
      expect(displayClock.color, color);
      expect(
        displayClock.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );

      final displayLarge = NkTypo.displayLarge(color);
      expect(displayLarge.fontFamily, 'Inter');
      expect(displayLarge.fontSize, 34.0);
      expect(displayLarge.fontWeight, FontWeight.w800);
      expect(displayLarge.letterSpacing, -0.8);

      final headline = NkTypo.headline(color);
      expect(headline.fontSize, 17.0);
      expect(headline.fontWeight, FontWeight.w600);
      expect(headline.letterSpacing, -0.25);

      final title = NkTypo.title(color);
      expect(title.fontSize, 22.0);
      expect(title.fontWeight, FontWeight.w700);
      expect(title.letterSpacing, -0.4);

      final subhead = NkTypo.subhead(color);
      expect(subhead.fontSize, 14.0);
      expect(subhead.fontWeight, FontWeight.w400);
      expect(subhead.letterSpacing, 0.0);

      final body = NkTypo.body(color);
      expect(body.fontSize, 16.0);
      expect(body.fontWeight, FontWeight.w400);
      expect(body.letterSpacing, -0.15);

      final caption = NkTypo.caption(color);
      expect(caption.fontSize, 12.0);
      expect(caption.fontWeight, FontWeight.w500);
      expect(caption.letterSpacing, 0.2);

      final mono = NkTypo.mono(color, 18.0);
      expect(mono.fontFamily, 'Inter');
      expect(mono.fontSize, 18.0);
      expect(mono.fontWeight, FontWeight.w500);
      expect(mono.fontFeatures, contains(const FontFeature.tabularFigures()));

      final capsLabel = NkTypo.capsLabel(color);
      expect(capsLabel.fontSize, 12.0);
      expect(capsLabel.fontWeight, FontWeight.w700);
      expect(capsLabel.letterSpacing, 0.6);
    });

    test('allows omitting color argument', () {
      expect(NkTypo.body().color, isNull);
      expect(NkTypo.mono().color, isNull);
      expect(NkTypo.capsLabel().color, isNull);
    });
  });

  group('Squircle & Token Alignment', () {
    test('squircleCardBorder returns ContinuousSquircleBorder', () {
      const side = BorderSide(color: Color(0xFF48484A), width: 0.5);
      final border = NkTokens.radii.squircleCardBorder(side: side);

      expect(border, isA<ContinuousSquircleBorder>());
      expect(border, isA<ContinuousRectangleBorder>());
      expect(border, isA<RoundedRectangleBorder>());

      final squircle = border as ContinuousSquircleBorder;
      expect(squircle.borderRadius, BorderRadius.circular(24.0));
      expect(squircle.side, side);

      final custom =
          NkTokens.radii.squircleCardBorder(radius: 16.0)
              as ContinuousSquircleBorder;
      expect(custom.borderRadius, BorderRadius.circular(16.0));
    });

    test('squircleSheetBorder returns ContinuousSquircleBorder', () {
      final border = NkTokens.radii.squircleSheetBorder();

      expect(border, isA<ContinuousSquircleBorder>());
      expect(border, isA<ContinuousRectangleBorder>());
      expect(border, isA<RoundedRectangleBorder>());

      final squircle = border as ContinuousSquircleBorder;
      expect(
        squircle.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(28.0)),
      );
    });

    test('exports spacing, touch targets, motion, and palette cleanly', () {
      expect(NkTokens.spacing.screenGutter, 16.0);
      expect(NkTokens.touchTarget.minInteractive, 48.0);
      expect(NkTokens.touchTarget.minCompact, 44.0);
      expect(NkMotion.appleSpring, NkTokens.curves.appleSpring);
      expect(NkMotion.springSnap, NkTokens.durations.springSnap);

      final darkPalette = paletteFor('dark');
      expect(darkPalette.isDark, isTrue);
      expect(NkTypo.body(darkPalette.text).color, darkPalette.text);
    });
  });
}
