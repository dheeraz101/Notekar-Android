import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('NoteKarApp theme transitions and scroll behavior', () {
    testWidgets('uses PredictiveBackPageTransitionsBuilder on Android', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(NoteKarApp(prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final builders = materialApp.theme?.pageTransitionsTheme.builders;

      expect(builders, isNotNull);
      expect(
        builders![TargetPlatform.android],
        isA<PredictiveBackPageTransitionsBuilder>(),
      );
    });

    testWidgets(
      'NoteKarScrollBehavior uses BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()) on Android',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          late ScrollPhysics resolvedPhysics;

          await tester.pumpWidget(
            MaterialApp(
              scrollBehavior: const NoteKarScrollBehavior(),
              home: Builder(
                builder: (context) {
                  resolvedPhysics = ScrollConfiguration.of(
                    context,
                  ).getScrollPhysics(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          );

          expect(resolvedPhysics, isA<BouncingScrollPhysics>());
          expect(resolvedPhysics.parent, isA<AlwaysScrollableScrollPhysics>());
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  });
}
