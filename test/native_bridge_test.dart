import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/services/native_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(NativeBridge.hapticsChannel, null);
    messenger.setMockMethodCallHandler(NativeBridge.soundChannel, null);
    messenger.setMockMethodCallHandler(NativeBridge.nativeChannel, null);
  });

  group('NativeBridge haptics', () {
    test('triggerHaptic dispatches all NativeHapticType values', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(NativeBridge.hapticsChannel, (
        call,
      ) async {
        calls.add(call.method);
        return null;
      });

      for (final type in NativeHapticType.values) {
        final ok = await NativeBridge.triggerHaptic(type);
        expect(ok, isTrue);
      }

      expect(calls, NativeHapticType.values.map((e) => e.name).toList());
    });

    test('triggerHaptic returns false on MissingPluginException', () async {
      final ok = await NativeBridge.triggerHaptic(NativeHapticType.light);
      expect(ok, isFalse);
    });

    test('triggerHaptic returns false on PlatformException', () async {
      messenger.setMockMethodCallHandler(NativeBridge.hapticsChannel, (
        call,
      ) async {
        throw PlatformException(code: 'UNAVAILABLE', message: 'No vibrator');
      });

      final ok = await NativeBridge.triggerHaptic(NativeHapticType.warning);
      expect(ok, isFalse);
    });
  });

  group('NativeBridge sound', () {
    test('playSound dispatches all NativeSoundType values', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(NativeBridge.soundChannel, (
        call,
      ) async {
        calls.add(call.method);
        return null;
      });

      for (final type in NativeSoundType.values) {
        final ok = await NativeBridge.playSound(type);
        expect(ok, isTrue);
      }

      expect(calls, NativeSoundType.values.map((e) => e.name).toList());
    });

    test('playSound returns false on MissingPluginException', () async {
      final ok = await NativeBridge.playSound(
        NativeHapticType.light.index == 0
            ? NativeSoundType.tapLight
            : NativeSoundType.error,
      );
      expect(ok, isFalse);
    });

    test('playSound returns false on PlatformException', () async {
      messenger.setMockMethodCallHandler(NativeBridge.soundChannel, (
        call,
      ) async {
        throw PlatformException(code: 'AUDIO_ERR', message: 'SoundPool failed');
      });

      final ok = await NativeBridge.playSound(NativeSoundType.milestone);
      expect(ok, isFalse);
    });
  });

  group('NativeBridge notekar/native helpers', () {
    test('dispatches widget, notification, and bubble helpers', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(NativeBridge.nativeChannel, (
        call,
      ) async {
        calls.add(call);
        if (call.method == 'getStatus') {
          return 'active';
        }
        return null;
      });

      expect(await NativeBridge.updateWidget(payload: {'count': 3}), isTrue);
      expect(
        await NativeBridge.showNotification(
          id: 42,
          title: 'Focus',
          body: 'Session running',
          channelId: 'timer',
        ),
        isTrue,
      );
      expect(await NativeBridge.cancelNotification(42), isTrue);
      expect(
        await NativeBridge.showBubble(
          title: 'Deep Work',
          subtitle: '25:00',
          isRunning: true,
        ),
        isTrue,
      );
      expect(await NativeBridge.hideBubble(), isTrue);
      expect(await NativeBridge.invokeNative<String>('getStatus'), 'active');

      expect(calls.map((c) => c.method).toList(), [
        'updateWidget',
        'showNotification',
        'cancelNotification',
        'showBubble',
        'hideBubble',
        'getStatus',
      ]);
      expect(calls[0].arguments, {'count': 3});
      expect(calls[1].arguments, {
        'id': 42,
        'title': 'Focus',
        'body': 'Session running',
        'channelId': 'timer',
      });
      expect(calls[2].arguments, {'id': 42});
      expect(calls[3].arguments, {
        'title': 'Deep Work',
        'subtitle': '25:00',
        'isRunning': true,
      });
    });

    test('returns false/null safely on MissingPluginException', () async {
      expect(await NativeBridge.updateWidget(), isFalse);
      expect(await NativeBridge.hideBubble(), isFalse);
      expect(await NativeBridge.invokeNative<String>('getStatus'), isNull);
    });

    test('returns false/null safely on PlatformException', () async {
      messenger.setMockMethodCallHandler(NativeBridge.nativeChannel, (
        call,
      ) async {
        throw PlatformException(code: 'NATIVE_ERR', message: 'Failed');
      });

      expect(await NativeBridge.cancelNotification(1), isFalse);
      expect(await NativeBridge.invokeNative<int>('getCount'), isNull);
    });
  });
}
