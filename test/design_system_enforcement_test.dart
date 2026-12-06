import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Design System enforcement: no raw Material/Cupertino primitives in lib/',
    () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue, reason: 'lib/ directory must exist');

      final excludedPrefixes = <String>[
        'lib/widgets/design_system/',
        'lib/theme/',
        'lib/l10n/',
      ];

      final forbiddenPatterns = <String, RegExp>{
        'ElevatedButton': RegExp(r'\bElevatedButton\b'),
        'FilledButton': RegExp(r'\bFilledButton\b'),
        'OutlinedButton': RegExp(r'\bOutlinedButton\b'),
        'TextButton': RegExp(r'\bTextButton\b'),
        'IconButton': RegExp(r'\bIconButton\b'),
        'CupertinoButton': RegExp(r'\bCupertinoButton\b'),
        'FloatingActionButton': RegExp(r'\bFloatingActionButton\b'),
        'Switch(': RegExp(r'\bSwitch\('),
        'SwitchListTile': RegExp(r'\bSwitchListTile\b'),
        'CupertinoSwitch': RegExp(r'\bCupertinoSwitch\b'),
        'Checkbox': RegExp(r'\bCheckbox\b'),
        'CheckboxListTile': RegExp(r'\bCheckboxListTile\b'),
        'AlertDialog': RegExp(r'\bAlertDialog\b'),
        'SimpleDialog': RegExp(r'\bSimpleDialog\b'),
        'CupertinoAlertDialog': RegExp(r'\bCupertinoAlertDialog\b'),
        'SnackBar': RegExp(r'\bSnackBar\b'),
        'ScaffoldMessenger': RegExp(r'\bScaffoldMessenger\b'),
        'PopupMenuButton': RegExp(r'\bPopupMenuButton\b'),
        'Icons.': RegExp(r'\bIcons\.'),
        'fontFamily:': RegExp(r'''\bfontFamily\s*:\s*['"]'''),
      };

      final violations = <String>[];

      final dartFiles =
          libDir
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));

      for (final file in dartFiles) {
        final normalizedPath = file.path.replaceAll('\\', '/');
        if (normalizedPath.endsWith('.g.dart')) continue;
        if (excludedPrefixes.any(
          (prefix) => normalizedPath.startsWith(prefix),
        )) {
          continue;
        }

        final lines = file.readAsLinesSync();
        final isDisplaySettings = normalizedPath.endsWith(
          'display_settings_page.dart',
        );

        for (var i = 0; i < lines.length; i++) {
          final rawLine = lines[i];
          final trimmed = rawLine.trimLeft();
          if (trimmed.startsWith('//') ||
              trimmed.startsWith('/*') ||
              trimmed.startsWith('*')) {
            continue;
          }
          // Strip trailing inline comments for matching.
          final commentIdx = rawLine.indexOf('//');
          final codePart = commentIdx >= 0
              ? rawLine.substring(0, commentIdx)
              : rawLine;

          for (final entry in forbiddenPatterns.entries) {
            if (entry.key == 'fontFamily:') {
              // Intentional font-preview allowlist in display_settings_page.dart,
              // plus intentional monospace code spans and dynamic clockFont.
              if (isDisplaySettings ||
                  codePart.contains("'monospace'") ||
                  codePart.contains('"monospace"') ||
                  codePart.contains('clockFont') ||
                  codePart.contains('_clockFont')) {
                continue;
              }
            }
            if (entry.value.hasMatch(codePart)) {
              violations.add('$normalizedPath:${i + 1}: uses ${entry.key}');
            }
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Found forbidden raw UI primitives outside lib/widgets/design_system/ '
            'and lib/theme/:\n${violations.join('\n')}',
      );
    },
  );
}
