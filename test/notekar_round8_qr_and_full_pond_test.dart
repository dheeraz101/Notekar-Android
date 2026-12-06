import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/dialogs/settings/app_icons_settings_page.dart';
import 'package:notekar/dialogs/settings/personalization_settings_page.dart';
import 'package:notekar/dialogs/settings/update_center_page.dart';
import 'package:notekar/dialogs/shareable_profile_card_sheet.dart';
import 'package:notekar/models/palette.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testPalette = Palette(
    name: 'dark',
    bg: const Color(0xFF000000),
    surface: const Color(0xFF1C1C1E),
    surface2: const Color(0xFF2C2C2E),
    surface3: const Color(0xFF3A3A3C),
    border: const Color(0xFF38383A),
    text: const Color(0xFFFFFFFF),
    text2: const Color(0xFFEBEBF5),
    text3: const Color(0xFF8E8E93),
    clock: const Color(0xFFFFFFFF),
    accent: const Color(0xFF007AFF),
    green: const Color(0xFF34C759),
    orange: const Color(0xFFFF9500),
    red: const Color(0xFFFF3B30),
    blue: const Color(0xFF007AFF),
  );

  group('Round 8: Shareable Profile Card Sheet Minimal QR Pass', () {
    testWidgets(
      'Renders minimal Apple HIG QR pass without extraneous pass text',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ShareableProfileCardSheet(p: testPalette)),
          ),
        );

        await tester.pumpAndSettle();

        // Verify QR Code is present
        expect(find.byType(QrImageView), findsOneWidget);
        // Verify extraneous pass text is removed for minimal Apple HIG aesthetics
        expect(find.text('TEMPORAL HORIZON PASS'), findsNothing);
        expect(find.text('OFFLINE PASS'), findsNothing);
      },
    );
  });

  group('Round 8: Accent Color Full-Width Pond Sanctuary & Royal Crown', () {
    testWidgets('PersonalizationSettingsPage renders full pond and top texts', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PersonalizationSettingsPage(
              p: testPalette,
              subCategory: 'Accent Color',
              theme: 'dark',
              accentColor: 'blue',
              appIconStyle: 'default',
              currentLocale: 'en',
              reduceMotion: false,
              enableTranslucency: true,
              onLocaleChanged: (_) {},
              onAccentColorChanged: (_) {},
              onOpenCategory: (_, {String? parent}) {},
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 400));

      // Verify top header & refined texts
      expect(find.text('Liquid Accent Sanctuary'), findsOneWidget);
      expect(find.text('TAP ANY FISH TO HARMONIZE ACCENT'), findsOneWidget);
      expect(find.text('11 Living Species'), findsOneWidget);
      expect(
        find.textContaining('Riverbed stones retain their fixed hues'),
        findsOneWidget,
      );
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });

  group('Round 8: App Icon Page Instruction Header', () {
    testWidgets(
      'AppIconsSettingsPage shows instructions and available icon count',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppIconsSettingsPage(
                p: testPalette,
                appIconStyle: 'default',
                onAppIconStyleChanged: (_) async => true,
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('CHOOSE APP ICON'), findsOneWidget);
        expect(find.textContaining('Icons Available'), findsOneWidget);
      },
    );
  });

  group('Round 8: Update Center Bottom Description', () {
    testWidgets('UpdateCenterView places formal description at bottom', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: UpdateCenterView(
                p: testPalette,
                appVersion: '7.5.7',
                enableTranslucency: true,
                reduceMotion: false,
                onOpenLink: (_) {},
                onCheckUpdates: () {},
                checkingUpdates: false,
                updateStatus: 'Up to date',
                currentBuildChannel: 'stable',
                onLearnMoreBeta: () {},
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'Update Center provides verified, sovereign software releases',
        ),
        findsOneWidget,
      );
    });
  });
}
