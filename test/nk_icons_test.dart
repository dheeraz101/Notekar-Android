import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notekar/utils/nk_icons.dart';

void main() {
  group('NkIcons', () {
    test('all semantic getters return valid IconData', () {
      final icons = <String, IconData>{
        'play': NkIcons.play,
        'stop': NkIcons.stop,
        'pause': NkIcons.pause,
        'history': NkIcons.history,
        'settings': NkIcons.settings,
        'add': NkIcons.add,
        'edit': NkIcons.edit,
        'delete': NkIcons.delete,
        'bell': NkIcons.bell,
        'bellSlash': NkIcons.bellSlash,
        'check': NkIcons.check,
        'checkCircle': NkIcons.checkCircle,
        'close': NkIcons.close,
        'chevronRight': NkIcons.chevronRight,
        'search': NkIcons.search,
        'filter': NkIcons.filter,
        'insights': NkIcons.insights,
        'chartBar': NkIcons.chartBar,
        'timer': NkIcons.timer,
        'flag': NkIcons.flag,
        'flagFill': NkIcons.flagFill,
        'star': NkIcons.star,
        'starFill': NkIcons.starFill,
        'tag': NkIcons.tag,
        'lock': NkIcons.lock,
        'lockOpen': NkIcons.lockOpen,
        'share': NkIcons.share,
        'info': NkIcons.info,
        'warning': NkIcons.warning,
        'note': NkIcons.note,
        'target': NkIcons.target,
      };

      expect(icons.length, 31);
      for (final entry in icons.entries) {
        expect(
          entry.value.codePoint,
          isNonZero,
          reason: '${entry.key} should have a non-zero codePoint',
        );
        expect(
          entry.value.fontFamily,
          isNotNull,
          reason: '${entry.key} should have a fontFamily',
        );
      }
    });

    test('filled variants differ from regular variants', () {
      expect(NkIcons.flagFill, isNot(equals(NkIcons.flag)));
      expect(NkIcons.starFill, isNot(equals(NkIcons.star)));
    });
  });
}
