import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/models/goal.dart';
import 'package:notekar/services/goals_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const goalsKey = 'notekar_goals_list_v1';
  const legacyProjectsKey = 'notekar_projects_list_v1';

  Goal makeGoal(String id, {String title = 'Test Goal'}) {
    return Goal(
      id: id,
      title: title,
      targetMinutes: 60,
      createdAt: 1700000000000,
    );
  }

  group('GoalsService P0 reliability tests', () {
    test(
      'preserves corrupt JSON in notekar_goals_list_v1 on mutation',
      () async {
        const corruptJson = '{not-valid-json';
        SharedPreferences.setMockInitialValues({goalsKey: corruptJson});

        await expectLater(
          GoalsService.instance.saveGoal(makeGoal('g1')),
          throwsFormatException,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(goalsKey), equals(corruptJson));
      },
    );

    test('concurrent saveGoal calls serialize without lost updates', () async {
      SharedPreferences.setMockInitialValues({});

      await Future.wait([
        GoalsService.instance.saveGoal(makeGoal('g1', title: 'Goal 1')),
        GoalsService.instance.saveGoal(makeGoal('g2', title: 'Goal 2')),
        GoalsService.instance.saveGoal(makeGoal('g3', title: 'Goal 3')),
        GoalsService.instance.saveGoal(makeGoal('g4', title: 'Goal 4')),
      ]);

      final goals = await GoalsService.instance.getGoals();
      final ids = goals.map((g) => g.id).toSet();
      expect(ids, equals({'g1', 'g2', 'g3', 'g4'}));
    });

    test(
      'autoMigrateLegacyProjects removes legacy key only after success',
      () async {
        final legacyProjects = jsonEncode([
          {
            'id': 'proj_1',
            'title': 'Legacy Project',
            'description': 'Migrated',
            'targetMinutes': 120,
            'createdAt': 1700000000000,
          },
        ]);
        SharedPreferences.setMockInitialValues({
          legacyProjectsKey: legacyProjects,
        });

        await GoalsService.instance.autoMigrateLegacyProjects();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey(legacyProjectsKey), isFalse);
        final goals = await GoalsService.instance.getGoals();
        expect(goals.any((g) => g.id == 'proj_1'), isTrue);
      },
    );

    test(
      'autoMigrateLegacyProjects keeps legacy key on corrupt JSON',
      () async {
        const corruptLegacy = '[{broken';
        SharedPreferences.setMockInitialValues({
          legacyProjectsKey: corruptLegacy,
        });

        await GoalsService.instance.autoMigrateLegacyProjects();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(legacyProjectsKey), equals(corruptLegacy));
      },
    );

    test(
      'addMilestone generates unique milestone IDs in rapid succession',
      () async {
        SharedPreferences.setMockInitialValues({});
        await GoalsService.instance.saveGoal(makeGoal('g_ms'));

        await Future.wait([
          GoalsService.instance.addMilestone('g_ms', 'First'),
          GoalsService.instance.addMilestone('g_ms', 'Second'),
        ]);

        final goals = await GoalsService.instance.getGoals();
        final goal = goals.firstWhere((g) => g.id == 'g_ms');
        expect(goal.milestones.length, equals(2));
        expect(goal.milestones.map((m) => m.id).toSet().length, equals(2));
      },
    );
  });
}
