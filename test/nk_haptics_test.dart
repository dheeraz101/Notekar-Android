import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/services/nk_haptics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late DateTime currentTime;
  late List<String> nativeCalls;
  late List<String?> platformHapticCalls;

  setUp(() {
    currentTime = DateTime(2026, 1, 1, 12, 0, 0);
    nativeCalls = <String>[];
    platformHapticCalls = <String?>[];

    NkHaptics.resetForTesting();
    NkHaptics.clock = () => currentTime;

    messenger.setMockMethodCallHandler(NkHaptics.channel, (call) async {
      nativeCalls.add(call.method);
      return null;
    });

    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        platformHapticCalls.add(call.arguments as String?);
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(NkHaptics.channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    NkHaptics.resetForTesting();
  });

  group('NkHaptics', () {
    test(
      'invokes all native haptics methods when past debounce window',
      () async {
        await NkHaptics.light();
        currentTime = currentTime.add(const Duration(milliseconds: 50));
        await NkHaptics.selection();
        currentTime = currentTime.add(const Duration(milliseconds: 50));
        await NkHaptics.success();
        currentTime = currentTime.add(const Duration(milliseconds: 50));
        await NkHaptics.sessionStart();
        currentTime = currentTime.add(const Duration(milliseconds: 50));
        await NkHaptics.sessionEnd();
        currentTime = currentTime.add(const Duration(milliseconds: 50));
        await NkHaptics.warning();

        expect(nativeCalls, <String>[
          'light',
          'selection',
          'success',
          'sessionStart',
          'sessionEnd',
          'warning',
        ]);
        expect(platformHapticCalls, isEmpty);
      },
    );

    test('enforces 40ms debounce throttle', () async {
      await NkHaptics.light();
      expect(nativeCalls, <String>['light']);

      // 10ms later: throttled
      currentTime = currentTime.add(const Duration(milliseconds: 10));
      await NkHaptics.selection();
      expect(nativeCalls, <String>['light']);

      // 39ms total since first trigger: still throttled
      currentTime = currentTime.add(const Duration(milliseconds: 29));
      await NkHaptics.success();
      expect(nativeCalls, <String>['light']);

      // 40ms total since first trigger: allowed
      currentTime = currentTime.add(const Duration(milliseconds: 1));
      await NkHaptics.warning();
      expect(nativeCalls, <String>['light', 'warning']);
    });

    test('skips haptics when style is off', () async {
      await NkHaptics.light(style: 'off');
      await NkHaptics.selection(style: 'off');
      await NkHaptics.success(style: 'off');
      await NkHaptics.sessionStart(style: 'off');
      await NkHaptics.sessionEnd(style: 'off');
      await NkHaptics.warning(style: 'off');

      expect(nativeCalls, isEmpty);
      expect(platformHapticCalls, isEmpty);
    });

    test(
      'falls back safely to Flutter HapticFeedback when channel is missing',
      () async {
        messenger.setMockMethodCallHandler(NkHaptics.channel, null);

        await NkHaptics.light();
        currentTime = currentTime.add(const Duration(milliseconds: 45));
        await NkHaptics.selection();
        currentTime = currentTime.add(const Duration(milliseconds: 45));
        await NkHaptics.success();
        currentTime = currentTime.add(const Duration(milliseconds: 45));
        await NkHaptics.sessionStart();
        currentTime = currentTime.add(const Duration(milliseconds: 45));
        await NkHaptics.sessionEnd();
        currentTime = currentTime.add(const Duration(milliseconds: 45));
        await NkHaptics.warning();

        expect(platformHapticCalls, <String?>[
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.selectionClick',
          'HapticFeedbackType.mediumImpact',
          'HapticFeedbackType.mediumImpact',
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.heavyImpact',
        ]);
      },
    );

    test(
      'falls back safely when native channel throws PlatformException',
      () async {
        messenger.setMockMethodCallHandler(NkHaptics.channel, (call) async {
          throw PlatformException(code: 'UNAVAILABLE', message: 'No vibrator');
        });

        await expectLater(NkHaptics.warning(), completes);
        expect(platformHapticCalls, <String?>[
          'HapticFeedbackType.heavyImpact',
        ]);
      },
    );
  });
}
