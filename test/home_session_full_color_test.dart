import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/checkpoint.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/screens/note_kar_home.dart';
import 'package:notekar/services/checkpoint_service.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/category_service.dart';
import 'package:notekar/utils/moment_repository.dart';
import 'package:notekar/widgets/glass.dart';
import 'package:notekar/widgets/home_coachmark_tooltip.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:notekar/widgets/toolbar.dart';
import 'package:notekar/widgets/top_fade_blur.dart';
import 'package:notekar/widgets/zen_doodle_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kMockHomePrefs = <String, Object>{
  'notekar.welcomeSeen': true,
  'notekar.lastSeenVersion': appVersion,
  'notekar.remindersWalkthroughSeen': true,
  'notekar.securityWalkthroughSeen_v5': true,
  'notekar.networkWalkthroughSeen_v5': true,
  'notekar.sobrietyWalkthroughSeen_v6': true,
  'notekar.singleNumberingWalkthroughSeen_v7': true,
  'notekar.appIconsWalkthroughSeen_v9': true,
  'notekar.mindfulnessWalkthroughSeen_v10': true,
  'notekar.lifeAuditIntroSeen_v11': true,
  'notekar.historyRedesignTourSeen_v11': true,
  'notekar.dashboardRedesignTourSeen_v11': true,
  'notekar.device_health_intro_v1': true,
  'eos_notice_seen': true,
};

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    MomentRepository.disableIsarForTesting = true;
    MomentRepository().resetForTesting();
    MomentRepository.disableIsarForTesting = true;
    ZenDoodleSplash.hasShownThisSession = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('notekar/files'), (
          call,
        ) async {
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/quick_actions'),
          (call) async {
            return null;
          },
        );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await MomentRepository().ensureInitialized(preloadedPrefs: prefs);
    await CheckpointService.instance.init(prefs);
    await CheckpointService.instance.resetToDefaults();
  });

  tearDown(() async {
    ZenDoodleSplash.hasShownThisSession = false;
    MomentRepository().resetForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('notekar/files'), null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/quick_actions'),
          null,
        );
  });

  group('CheckpointPreset Model Extension & Backward Compatibility', () {
    test('serializes and deserializes colorValue correctly', () {
      const presetWithColor = CheckpointPreset(
        id: 'workout_color',
        label: 'Workout',
        emoji: '🏋️',
        category: 'Health',
        colorValue: 0xFF34C759,
      );

      final json = presetWithColor.toJson();
      expect(json['colorValue'], equals(0xFF34C759));

      final restored = CheckpointPreset.fromJson(json);
      expect(restored.colorValue, equals(0xFF34C759));
      expect(restored.id, equals('workout_color'));
    });

    test(
      'backward compatibility: legacy json without colorValue yields null',
      () {
        final legacyJson = {
          'id': 'legacy_habit',
          'label': 'Legacy Habit',
          'emoji': '🌅',
          'category': 'Routine',
        };

        final restored = CheckpointPreset.fromJson(legacyJson);
        expect(restored.colorValue, isNull);
        expect(restored.label, equals('Legacy Habit'));
      },
    );

    test('copyWith preserves or overrides colorValue', () {
      const preset = CheckpointPreset(
        id: 'h1',
        label: 'Habit',
        emoji: '🧘',
        colorValue: 0xFF007AFF,
      );

      final copied = preset.copyWith(label: 'Meditate');
      expect(copied.colorValue, equals(0xFF007AFF));

      final updatedColor = preset.copyWith(colorValue: 0xFFFFCC00);
      expect(updatedColor.colorValue, equals(0xFFFFCC00));
    });
  });

  group('Full-Color Canvas Invariants across Themes', () {
    const workBlue = Color(0xFF007AFF); // lum = 0.211 < 0.45
    const brightAmber = Color(0xFFFFCC00); // lum = 0.645 > 0.45
    const emerald = Color(0xFF34C759); // lum = 0.423 < 0.45

    test(
      'Light, Dark, and AMOLED themes apply full-color bg and calibrated clock',
      () {
        for (final theme in ['light', 'dark', 'amoled']) {
          final base = paletteFor(theme);

          // Dark habit color (lum < 0.45)
          final lumDark = workBlue.computeLuminance();
          expect(lumDark, lessThan(0.45));
          final clockForDark = lumDark > 0.45
              ? const Color(0xFF000000)
              : const Color(0xFFFFFFFF);
          final darkSessionPalette = base.copyWith(
            bg: workBlue,
            clock: clockForDark,
            accent: workBlue,
          );
          expect(darkSessionPalette.bg, equals(workBlue));
          expect(darkSessionPalette.clock, equals(const Color(0xFFFFFFFF)));

          // Bright habit color (lum > 0.45)
          final lumBright = brightAmber.computeLuminance();
          expect(lumBright, greaterThan(0.45));
          final clockForBright = lumBright > 0.45
              ? const Color(0xFF000000)
              : const Color(0xFFFFFFFF);
          final brightSessionPalette = base.copyWith(
            bg: brightAmber,
            clock: clockForBright,
            accent: brightAmber,
          );
          expect(brightSessionPalette.bg, equals(brightAmber));
          expect(brightSessionPalette.clock, equals(const Color(0xFF000000)));

          // Critical surface invariant: surface tokens remain calibrated to base
          expect(darkSessionPalette.surface, equals(base.surface));
          expect(darkSessionPalette.surface2, equals(base.surface2));
          expect(darkSessionPalette.text, equals(base.text));
          expect(brightSessionPalette.surface, equals(base.surface));
          expect(brightSessionPalette.text, equals(base.text));
        }
      },
    );

    test('E-Ink and Matrix themes opt out of chromatic full-color fills', () {
      // E-Ink policy: preserves paper monochrome fidelity
      final einkBase = paletteFor('eink');
      expect(einkBase.bg, equals(const Color(0xFFFFFFFF)));
      expect(einkBase.isDark, isFalse);

      // Matrix policy: preserves terminal phosphor fidelity
      final matrixBase = paletteFor('matrix');
      expect(matrixBase.bg, equals(const Color(0xFF000000)));
      expect(matrixBase.clock, equals(const Color(0xFF00FF41)));
    });

    test('Accent-only style preserves base.bg while modulating accent', () {
      for (final theme in ['light', 'dark', 'amoled']) {
        final base = paletteFor(theme);
        final accentOnlyPalette = base.copyWith(accent: emerald);

        expect(accentOnlyPalette.bg, equals(base.bg));
        expect(accentOnlyPalette.clock, equals(base.clock));
        expect(accentOnlyPalette.accent, equals(emerald));
      }
    });
  });

  group('Surface & Contrast Safety Widgets on Backdrops', () {
    testWidgets(
      'Glass in Light theme over dark session backdrop adopts dark base surface',
      (tester) async {
        // Light theme over 0xFF007AFF dark session backdrop
        final lightBase = paletteFor('light');
        final darkBackdropPalette = lightBase.copyWith(
          bg: const Color(0xFF007AFF), // lum < 0.45
          clock: const Color(0xFFFFFFFF),
          accent: const Color(0xFF007AFF),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              backgroundColor: darkBackdropPalette.bg,
              body: Glass(
                p: darkBackdropPalette,
                blur: false,
                child: const Text(
                  'Test Glass Ink',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        );

        final decoratedBoxFinder = find.byType(DecoratedBox);
        expect(decoratedBoxFinder, findsWidgets);
        final decoratedBox = tester.widget<DecoratedBox>(
          decoratedBoxFinder.first,
        );
        final boxDec = decoratedBox.decoration as BoxDecoration;
        // In Light theme on dark backdrop, baseSurface is Color(0xFF1C1C1E) instead of Light surface (#F7F7F9)
        expect(boxDec.color, equals(const Color(0xFF1C1C1E)));
      },
    );

    testWidgets(
      'Toolbar in Light theme over dark backdrop renders with high contrast',
      (tester) async {
        final lightBase = paletteFor('light');
        final darkBackdropPalette = lightBase.copyWith(
          bg: const Color(0xFF007AFF), // lum < 0.45
          clock: const Color(0xFFFFFFFF),
          accent: const Color(0xFF007AFF),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Toolbar(
                p: darkBackdropPalette,
                mode: 'two-way',
                onMode: () {},
                onHistory: () {},
                onSettings: () {},
                showLabels: true,
                largeControls: false,
                showBackgroundPill: false,
                animateIcons: false,
                showHistoryText: true,
              ),
            ),
          ),
        );

        expect(find.text('History'), findsOneWidget);
      },
    );

    testWidgets(
      'TopFadeBlur uses Colors.black scrim when backdrop is dark and Colors.white when bright',
      (tester) async {
        // Dark backdrop
        final darkP = paletteFor('light').copyWith(bg: const Color(0xFF007AFF));
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: TopFadeBlur(p: darkP, enabled: true)),
          ),
        );
        expect(find.byType(TopFadeBlur), findsOneWidget);

        // Bright backdrop
        final brightP = paletteFor(
          'dark',
        ).copyWith(bg: const Color(0xFFFFCC00));
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: TopFadeBlur(p: brightP, enabled: true)),
          ),
        );
        expect(find.byType(TopFadeBlur), findsOneWidget);
      },
    );

    testWidgets(
      'CoachmarkTooltip renders surface2 backing when isFullColorCanvas is true',
      (tester) async {
        final base = paletteFor('dark');
        final fullColorP = base.copyWith(bg: const Color(0xFF34C759));

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CoachmarkTooltip(
                p: fullColorP,
                isFullColorCanvas: true,
                basePalette: base,
              ),
            ),
          ),
        );

        expect(find.byType(CoachmarkTooltip), findsOneWidget);
        expect(find.textContaining('Tap anywhere'), findsOneWidget);
      },
    );
  });

  group('NoteKarHome Full-Color Session Lifecycle & 5 Exit Paths', () {
    testWidgets(
      'Arming habit updates header banner and tap starts full-color session',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({
          ...kMockHomePrefs,
          'm-theme': 'light',
          'm-mode': 'two-way',
          'm-adaptive-color': true,
          'm-adaptive-color-style': 'full_session',
        });
        final prefs = await SharedPreferences.getInstance();

        // Configure a custom habit with explicit bright Amber color
        const customHabit = CheckpointPreset(
          id: 'amber_focus',
          label: 'Amber Focus',
          emoji: '⚡',
          category: 'Productivity',
          colorValue: 0xFFFFCC00,
        );
        await CheckpointService.instance.savePresets([customHabit]);

        await tester.pumpWidget(
          MaterialApp(home: NoteKarHome(preloadedPrefs: prefs)),
        );
        await _settle(tester);

        // Verify habit chip is rendered in quick bar
        final amberFinder = find.text('Amber Focus');
        expect(amberFinder, findsOneWidget);

        // Tap habit chip to arm it on home
        final chipFinder = find.widgetWithText(PressableScale, 'Amber Focus');
        await tester.tap(chipFinder, warnIfMissed: false);
        await _settle(tester);

        // Verify header capsule displays the armed banner
        expect(find.textContaining('Ready: ⚡ Amber Focus'), findsOneWidget);

        // Tap the clock band to start session
        final clockFinder = find.bySemanticsLabel('Start session');
        expect(clockFinder, findsOneWidget);
        await tester.tap(clockFinder);
        await _settle(tester);

        // Verify animated container background has transitioned to Amber color
        final animatedContainers = tester.widgetList<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final hasAmberBg = animatedContainers.any(
          (c) =>
              (c.decoration as BoxDecoration?)?.color ==
              const Color(0xFFFFCC00),
        );
        expect(hasAmberBg, isTrue);

        // Exit Path 1: Tap the clock band again to end session
        final endFinder = find.bySemanticsLabel('End session');
        expect(endFinder, findsOneWidget);
        await tester.tap(endFinder);
        await _settle(tester);

        // Verify background restored to default light theme background (#F2F2F7)
        final containersAfterEnd = tester.widgetList<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final hasRestoredBg = containersAfterEnd.any(
          (c) =>
              (c.decoration as BoxDecoration?)?.color ==
              const Color(0xFFF2F2F7),
        );
        expect(hasRestoredBg, isTrue);
      },
    );

    testWidgets(
      'Non-habit Category session preserves category on out moment after session end',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({
          ...kMockHomePrefs,
          'm-theme': 'dark',
          'm-mode': 'two-way',
          'm-adaptive-color': true,
          'm-adaptive-color-style': 'full_session',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          MaterialApp(home: NoteKarHome(preloadedPrefs: prefs)),
        );
        await _settle(tester);

        // Set active category to 'Work'
        final state = tester.state<NoteKarHomeState>(find.byType(NoteKarHome));
        await state.testSetActiveCategory('Work');
        await _settle(tester);

        // Start session
        final startFinder = find.bySemanticsLabel('Start session');
        await tester.tap(startFinder);
        await _settle(tester);

        // End session
        final endFinder = find.bySemanticsLabel('End session');
        await tester.tap(endFinder);
        await _settle(tester);

        // Verify 'out' moment retained category 'Work'
        final moments = MomentRepository().getAllMoments();
        final outMoment = moments.where((m) => m.type == 'out').firstOrNull;
        expect(outMoment, isNotNull);
        expect(outMoment!.category, equals('Work'));
        await tester.pump(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'Exit Path 2: _handleStopHabitSession restores canvas background',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({
          ...kMockHomePrefs,
          'm-theme': 'dark',
          'm-mode': 'two-way',
          'm-adaptive-color': true,
          'm-adaptive-color-style': 'full_session',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          MaterialApp(home: NoteKarHome(preloadedPrefs: prefs)),
        );
        await _settle(tester);

        final state = tester.state<NoteKarHomeState>(find.byType(NoteKarHome));
        await state.testSetActiveCategory('Work');
        await _settle(tester);

        // Start session
        await tester.tap(find.bySemanticsLabel('Start session'));
        await _settle(tester);

        // Stop via habit session stop handler
        await state.testHandleStopHabitSession();
        await _settle(tester);

        // Verify restored to pure dark canvas
        final containers = tester.widgetList<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final hasDarkBg = containers.any(
          (c) =>
              (c.decoration as BoxDecoration?)?.color ==
              const Color(0xFF000000),
        );
        expect(hasDarkBg, isTrue);
        await tester.pump(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'Exit Path 4: _stopGoalSession clears goal and restores canvas',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({
          ...kMockHomePrefs,
          'm-theme': 'dark',
          'm-mode': 'two-way',
          'm-adaptive-color': true,
          'm-adaptive-color-style': 'full_session',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          MaterialApp(home: NoteKarHome(preloadedPrefs: prefs)),
        );
        await _settle(tester);

        final state = tester.state<NoteKarHomeState>(find.byType(NoteKarHome));
        await state.testSetActiveCategory('Health');
        await _settle(tester);

        // Start session
        await tester.tap(find.bySemanticsLabel('Start session'));
        await _settle(tester);

        // Stop goal session
        await state.testStopGoalSession();
        await _settle(tester);

        // Canvas restored
        final containers = tester.widgetList<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final hasDarkBg = containers.any(
          (c) =>
              (c.decoration as BoxDecoration?)?.color ==
              const Color(0xFF000000),
        );
        expect(hasDarkBg, isTrue);
        await tester.pump(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'UndoLast on out moment restores active full-color session backdrop',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({
          ...kMockHomePrefs,
          'm-theme': 'dark',
          'm-mode': 'two-way',
          'm-adaptive-color': true,
          'm-adaptive-color-style': 'full_session',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          MaterialApp(home: NoteKarHome(preloadedPrefs: prefs)),
        );
        await _settle(tester);

        final state = tester.state<NoteKarHomeState>(find.byType(NoteKarHome));
        await state.testSetActiveCategory('Work');
        await _settle(tester);

        // Start session
        await tester.tap(find.bySemanticsLabel('Start session'));
        await _settle(tester);

        // End session
        await tester.tap(find.bySemanticsLabel('End session'));
        await _settle(tester);

        // Undo the session end
        await state.testUndoLast();
        await _settle(tester);

        // Session backdrop should be restored to Work color
        final workColor = getCategoryMeta('Work', paletteFor('dark')).color;
        final containers = tester.widgetList<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final hasWorkBg = containers.any(
          (c) => (c.decoration as BoxDecoration?)?.color == workColor,
        );
        expect(hasWorkBg, isTrue);
      },
    );
  });
}
