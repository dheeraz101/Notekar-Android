import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Semantic icon registry for NoteKar backed by CupertinoIcons and Material Icons.
abstract final class NkIcons {
  static IconData get play => CupertinoIcons.play;
  static IconData get stop => CupertinoIcons.stop;
  static IconData get pause => CupertinoIcons.pause;
  static IconData get history => CupertinoIcons.clock;
  static IconData get settings => CupertinoIcons.gear;
  static IconData get add => CupertinoIcons.add;
  static IconData get edit => CupertinoIcons.pencil;
  static IconData get delete => CupertinoIcons.trash;
  static IconData get bell => CupertinoIcons.bell;
  static IconData get bellSlash => CupertinoIcons.bell_slash;
  static IconData get check => CupertinoIcons.checkmark;
  static IconData get checkCircle => CupertinoIcons.checkmark_circle;
  static IconData get close => CupertinoIcons.xmark;
  static IconData get chevronRight => CupertinoIcons.chevron_right;
  static const IconData externalLink = CupertinoIcons.arrow_up_right_square;
  static IconData get search => CupertinoIcons.search;
  static IconData get filter => CupertinoIcons.line_horizontal_3_decrease;
  static IconData get insights => CupertinoIcons.sparkles;
  static IconData get chartBar => CupertinoIcons.chart_bar;
  static IconData get timer => CupertinoIcons.timer;
  static IconData get flag => CupertinoIcons.flag;
  static IconData get flagFill => CupertinoIcons.flag_fill;
  static IconData get star => CupertinoIcons.star;
  static IconData get starFill => CupertinoIcons.star_fill;
  static IconData get tag => CupertinoIcons.tag;
  static IconData get lock => CupertinoIcons.lock;
  static IconData get lockOpen => CupertinoIcons.lock_open;
  static IconData get share => CupertinoIcons.share;
  static IconData get info => CupertinoIcons.info;
  static IconData get warning => CupertinoIcons.exclamationmark_triangle;
  static IconData get note => CupertinoIcons.doc_text;
  static IconData get target => Icons.track_changes_outlined;
}
