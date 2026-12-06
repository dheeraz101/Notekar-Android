import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/dialogs/changelog_dialog.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/network_gate.dart';
import 'package:notekar/utils/notice_service.dart';
import 'package:notekar/utils/update_service.dart';
import 'package:notekar/widgets/notice_image_post_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TrackingHttpOverrides extends HttpOverrides {
  int createClientCount = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    createClientCount++;
    throw StateError('Outbound HTTP is blocked in air-gapped mode');
  }
}

const _testPalette = Palette(
  name: 'test',
  bg: Colors.white,
  surface: Colors.white,
  surface2: Colors.white,
  surface3: Colors.white,
  border: Colors.grey,
  text: Colors.black,
  text2: Colors.black87,
  text3: Colors.black54,
  clock: Colors.black,
  accent: Colors.blue,
  green: Colors.green,
  orange: Colors.orange,
  red: Colors.red,
  blue: Colors.blue,
);

void main() {
  late _TrackingHttpOverrides httpTracker;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    httpTracker = _TrackingHttpOverrides();
    HttpOverrides.global = httpTracker;
  });

  tearDown(() {
    HttpOverrides.global = null;
  });

  group('NetworkGate', () {
    test('defaults to false (air-gapped) and respects opt-in', () async {
      expect(await NetworkGate.isAllowed(), isFalse);
      expect(await NetworkGate.isAllowed(userInitiated: true), isTrue);

      await NetworkGate.setOptIn(true);
      expect(await NetworkGate.isAllowed(), isTrue);

      await NetworkGate.setOptIn(false);
      expect(await NetworkGate.isAllowed(), isFalse);
    });
  });

  group('Zero outbound HTTP when air-gapped', () {
    test('UpdateService makes zero HTTP calls by default', () async {
      final service = UpdateService();
      final info = AppUpdateInfo(
        version: '8.0.1',
        tagName: 'v8.0.1',
        body: 'Test',
        isSecurity: false,
        isImportant: false,
        type: 'Regular Update',
      );

      expect(await service.fetchLatestVersion(), isNull);
      expect(await service.fetchCurrentVirusTotalInfo(), isNull);
      expect(await service.fetchRecentCommits(), isNull);
      expect(await service.getApkSizeMb(info), isNull);
      expect(await service.verifyApkHash(info, '/tmp/fake.apk'), isFalse);
      expect(httpTracker.createClientCount, 0);
    });

    test(
      'NoticeService.fetchNotices makes zero HTTP calls by default',
      () async {
        await NoticeService.instance.fetchNotices();
        expect(httpTracker.createClientCount, 0);
      },
    );

    testWidgets('ChangelogDialog initState makes zero HTTP calls', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ChangelogDialog(p: _testPalette)),
        ),
      );
      await tester.pump();
      expect(httpTracker.createClientCount, 0);
    });

    testWidgets(
      'NoticeImagePostDialog with https URL makes zero HTTP calls by default',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: NoticeImagePostDialog(
              p: _testPalette,
              imageUrl: 'https://example.com/banner.png',
            ),
          ),
        );
        await tester.pump();
        expect(httpTracker.createClientCount, 0);
      },
    );
  });
}
