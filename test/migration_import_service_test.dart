import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/utils/migration_import_service.dart';

void main() {
  group('MigrationImportService', () {
    test('parses quote-aware CSV with commas inside quoted habit names', () {
      const csv = '''
Date,Habit,Value
2026-03-01,"Morning, Run",1
2026-03-02,"Read ""Deep Work"", Ch 1",1
2026-03-03,"Skipped, Habit",0
''';

      final result = MigrationImportService.parseMigrationContent(csv);

      expect(result.success, isTrue);
      expect(result.sourceApp, equals('Loop Habit Tracker'));
      expect(result.momentsCount, equals(2));
      expect(
        result.moments.map((m) => m.note),
        containsAll(['#Morning_Run', '#Read_Deep_Work_Ch_1']),
      );
    });

    test('converts parsed UTC timestamps to local time', () {
      const json = '''
{
  "habits": [
    {
      "name": "Hydrate",
      "completions": ["2026-03-10T23:30:00Z"]
    }
  ]
}
''';

      final result = MigrationImportService.parseMigrationContent(json);

      expect(result.success, isTrue);
      expect(result.sourceApp, equals('HabitKit'));
      expect(result.momentsCount, equals(1));

      final expectedLocal = DateTime.parse('2026-03-10T23:30:00Z').toLocal();
      final expectedNoon = DateTime(
        expectedLocal.year,
        expectedLocal.month,
        expectedLocal.day,
        12,
        0,
      );
      expect(
        result.moments.first.timestamp,
        equals(expectedNoon.millisecondsSinceEpoch),
      );
    });

    test('parses wide CSV format with quoted headers', () {
      const csv = '''
Date,"Meditate, Daily",Journal
2026-03-05,1,0
2026-03-06,0,1
''';

      final result = MigrationImportService.parseMigrationContent(csv);

      expect(result.success, isTrue);
      expect(result.sourceApp, equals('Spreadsheet / Habit CSV'));
      expect(result.momentsCount, equals(2));
      expect(
        result.moments.map((m) => m.note),
        containsAll(['#meditate_daily', '#journal']),
      );
    });
  });
}
