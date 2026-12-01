import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/services/nk_sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const soundChannel = MethodChannel('com.notekar.notekar/sound');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    NkSoundService.enabled = true;
    messenger.setMockMethodCallHandler(soundChannel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  tearDown(() {
    NkSoundService.enabled = true;
    messenger.setMockMethodCallHandler(soundChannel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('NkSound enum exposes all 8 semantic sound cues', () {
    expect(NkSound.values, const [
      NkSound.sessionStart,
      NkSound.sessionEnd,
      NkSound.tapLight,
      NkSound.tapConfirm,
      NkSound.habitCheck,
      NkSound.milestone,
      NkSound.destructive,
      NkSound.error,
    ]);
  });

  test('play invokes com.notekar.notekar/sound for every NkSound', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(soundChannel, (call) async {
      calls.add(call.method);
      return null;
    });

    for (final sound in NkSound.values) {
      await NkSoundService.play(sound);
    }

    expect(calls, NkSound.values.map((s) => s.name).toList());
  });

  test('play is a no-op when disabled', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(soundChannel, (call) async {
      calls.add(call.method);
      return null;
    });

    NkSoundService.setEnabled(false);
    expect(NkSoundService.enabled, isFalse);

    await NkSoundService.play(NkSound.tapConfirm);
    expect(calls, isEmpty);

    NkSoundService.enabled = true;
    expect(NkSoundService.enabled, isTrue);

    await NkSoundService.play(NkSound.tapLight);
    expect(calls, ['tapLight']);
  });

  test(
    'falls back safely to SystemSound.play when native channel fails',
    () async {
      final systemCalls = <Object?>[];
      messenger.setMockMethodCallHandler(soundChannel, (call) async {
        throw MissingPluginException('not registered');
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemSound.play') {
          systemCalls.add(call.arguments);
        }
        return null;
      });

      await NkSoundService.play(NkSound.tapConfirm);
      await NkSoundService.play(NkSound.error);

      expect(systemCalls, [
        SystemSoundType.click.toString(),
        SystemSoundType.alert.toString(),
      ]);
    },
  );

  test(
    'does not throw if both native channel and SystemSound.play fail',
    () async {
      messenger.setMockMethodCallHandler(soundChannel, (call) async {
        throw PlatformException(code: 'UNAVAILABLE');
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        throw PlatformException(code: 'UNAVAILABLE');
      });

      await expectLater(NkSoundService.play(NkSound.milestone), completes);
    },
  );
}
