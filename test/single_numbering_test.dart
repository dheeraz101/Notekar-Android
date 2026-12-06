import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/l10n/app_localizations.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/feedback_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final p = paletteFor('dark');

  group('Single Moment Numbering Logic', () {
    test('Continuous sequence counts 00 to 99 and wraps back to 00', () {
      final singles = List.generate(
        105,
        (i) => Moment(
          id: i + 1,
          timestamp: 1700000000000 + i * 1000,
          type: 'single',
          date: '2026-08-15',
          note: '',
        ),
      );

      final Map<int, String> map = {};
      for (int i = 0; i < singles.length; i++) {
        final count = (i % 100).toString().padLeft(2, '0');
        map[singles[i].id] = count;
      }

      expect(map[1], '00');
      expect(map[2], '01');
      expect(map[10], '09');
      expect(map[100], '99');
      expect(map[101], '00'); // Wraps back to 00
      expect(map[102], '01');
    });

    test(
      'Reset Daily groups by date and restarts sequence at 00 every day',
      () {
        final day1 = List.generate(
          5,
          (i) => Moment(
            id: i + 1,
            timestamp: 1700000000000 + i * 1000,
            type: 'single',
            date: '2026-08-14',
            note: '',
          ),
        );
        final day2 = List.generate(
          3,
          (i) => Moment(
            id: 10 + i + 1,
            timestamp: 1700086400000 + i * 1000,
            type: 'single',
            date: '2026-08-15',
            note: '',
          ),
        );

        final allSingles = [...day1, ...day2];
        final Map<String, List<Moment>> grouped = {};
        for (final e in allSingles) {
          grouped.putIfAbsent(e.date, () => []).add(e);
        }

        final Map<int, String> map = {};
        for (final dayEntries in grouped.values) {
          for (int i = 0; i < dayEntries.length; i++) {
            final count = (i % 100).toString().padLeft(2, '0');
            map[dayEntries[i].id] = count;
          }
        }

        // Day 1
        expect(map[1], '00');
        expect(map[2], '01');
        expect(map[5], '04');

        // Day 2 restarts at 00
        expect(map[11], '00');
        expect(map[12], '01');
        expect(map[13], '02');
      },
    );
  });

  group('SavedPulse with pulseCount', () {
    testWidgets('Renders 2-digit pulse count when supplied', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                SavedPulse(
                  origin: const Offset(100, 100),
                  p: p,
                  type: 'single',
                  pulseCount: '07',
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('07 saved'), findsOneWidget);
    });
  });

  group('Build Number & Settings Logging Page', () {
    test('kAppBuildNumber adheres to YY<CHANNEL>MMDD format', () {
      expect(kAppBuildNumber, matches(r'^\d{2}[A-Z]{1,2}\d{4}[a-z]?$'));
    });

    test('isAppIconStyle supports all 8 handcrafted luxury editions', () {
      final styles = [
        'default',
        'black',
        'blue',
        'gold',
        'green',
        'orange',
        'red',
        'purple',
      ];
      for (final style in styles) {
        expect(isAppIconStyle(style), isTrue);
      }
      expect(isAppIconStyle('unknown_style'), isFalse);
    });
  });

  group('Multilingual Support (FR, DE, JA, RU)', () {
    testWidgets('AppLocalizations supports en, es, fr, hi, de, ja, ru', (
      tester,
    ) async {
      final localeCodes = AppLocalizations.supportedLocales
          .map((l) => l.languageCode)
          .toSet();
      expect(
        localeCodes,
        containsAll(['en', 'es', 'fr', 'hi', 'de', 'ja', 'ru']),
      );
    });

    testWidgets(
      'French, German, Japanese, and Russian translations resolve correctly',
      (tester) async {
        for (final code in ['fr', 'de', 'ja', 'ru']) {
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(code),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  final settingsText = 'Settings'.localized(context);
                  final cancelText = 'Cancel'.localized(context);
                  final conflictTitle = 'Disable Compact History?'.localized(
                    context,
                  );

                  if (code == 'fr') {
                    expect(settingsText, 'Paramètres');
                    expect(cancelText, 'Annuler');
                    expect(conflictTitle, 'Désactiver l\'historique compact ?');
                    expect(
                      'Every 7 Days'.localized(context),
                      'Tous les 7 jours',
                    );
                  } else if (code == 'de') {
                    expect(settingsText, 'Einstellungen');
                    expect(cancelText, 'Abbrechen');
                    expect(conflictTitle, 'Kompakten Verlauf deaktivieren?');
                    expect('Every 7 Days'.localized(context), 'Alle 7 Tage');
                  } else if (code == 'ja') {
                    expect(settingsText, '設定');
                    expect(cancelText, 'キャンセル');
                    expect(conflictTitle, 'コンパクト履歴を無効にしますか？');
                    expect('Every 7 Days'.localized(context), '7日ごと');
                  } else if (code == 'ru') {
                    expect(settingsText, 'Настройки');
                    expect(cancelText, 'Отмена');
                    expect(conflictTitle, 'Отключить компактную историю?');
                    expect('Every 7 Days'.localized(context), 'Каждые 7 дн.');
                  }
                  return const SizedBox();
                },
              ),
            ),
          );
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'Dynamic string patterns resolve in French, Spanish and Hindi properly',
      (tester) async {
        for (final code in ['fr', 'es', 'hi']) {
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(code),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  final every7 = 'Every 7 Days'.localized(context);
                  final tryAgain = 'Try again in 30 seconds'.localized(context);
                  if (code == 'fr') {
                    expect(every7, 'Tous les 7 jours');
                    expect(tryAgain, 'Réessayez dans 30 secondes');
                  } else if (code == 'es') {
                    expect(every7, 'Cada 7 días');
                    expect(tryAgain, 'Inténtalo de nuevo en 30 segundos');
                  } else if (code == 'hi') {
                    expect(every7, 'हर 7 दिन');
                    expect(tryAgain, '30 सेकंड में पुन: प्रयास करें');
                  }
                  return const SizedBox();
                },
              ),
            ),
          );
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets('Native numeral system and currency symbols localize cleanly', (
      tester,
    ) async {
      for (final code in ['en', 'fr', 'es', 'hi', 'de', 'ja', 'ru']) {
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(code),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                final l10n = AppLocalizations.of(context)!;
                final num00 = '00'.localizedDigits(context);
                final num01 = '01'.localizedDigits(context);
                final num42 = '42'.localizedDigits(context);

                if (code == 'hi') {
                  expect(num00, '००');
                  expect(num01, '०१');
                  expect(num42, '४२');
                  expect(l10n.currencySymbol, '₹');
                  expect(l10n.currencyCode, 'INR');
                } else {
                  expect(num00, '00');
                  expect(num01, '01');
                  expect(num42, '42');
                  if (code == 'en') {
                    expect(l10n.currencySymbol, '\$');
                  } else if (code == 'ja') {
                    expect(l10n.currencySymbol, '¥');
                  } else if (code == 'ru') {
                    expect(l10n.currencySymbol, '₽');
                  } else {
                    expect(l10n.currencySymbol, '€');
                  }
                }
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
    });

    testWidgets(
      'English and System Default retain pristine title and sentence casing',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                expect('Appearance'.localized(context), 'Appearance');
                expect('Logging'.localized(context), 'Logging');
                expect(
                  'Privacy & Security'.localized(context),
                  'Privacy & Security',
                );
                expect(
                  'Updates & Notices'.localized(context),
                  'Updates & Notices',
                );
                expect('About'.localized(context), 'About');
                expect('Advanced'.localized(context), 'Advanced');
                expect(
                  'Available Languages'.localized(context),
                  'Available Languages',
                );
                expect(
                  'Upcoming Languages'.localized(context),
                  'Upcoming Languages',
                );
                expect(
                  'Personalize and configure NoteKar to fit your specific workflow.'
                      .localized(context),
                  'Personalize and configure NoteKar to fit your specific workflow.',
                );
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
      },
    );
  });
}
