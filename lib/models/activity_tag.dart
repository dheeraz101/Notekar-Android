import 'package:flutter/cupertino.dart';

// ignore_for_file: non_const_argument_for_const_parameter

/// Represents a research-backed or user-created daily activity quick tag.
class ActivityTag {
  const ActivityTag({
    required this.id,
    required this.label,
    required this.iconCodePoint,
    this.iconFontFamily = 'MaterialIcons',
    this.iconFontPackage,
    this.colorValue = 0xFF0A84FF,
    this.isCustom = false,
  });

  final String id;
  final String label;
  final int iconCodePoint;
  final String iconFontFamily;
  final String? iconFontPackage;
  final int colorValue;
  final bool isCustom;

  IconData get icon => iconForCodePoint(iconCodePoint);

  /// Map of compile-time constant CupertinoIcons to prevent dynamic IconData tree-shaking failures
  static IconData iconForCodePoint(int codePoint) {
    return _iconLookup[codePoint] ?? CupertinoIcons.tag;
  }

  static final Map<int, IconData> _iconLookup = {
    CupertinoIcons.tag.codePoint: CupertinoIcons.tag,
    CupertinoIcons.compass.codePoint: CupertinoIcons.compass,
    CupertinoIcons.flame.codePoint: CupertinoIcons.flame,
    CupertinoIcons.heart.codePoint: CupertinoIcons.heart,
    CupertinoIcons.book.codePoint: CupertinoIcons.book,
    CupertinoIcons.desktopcomputer.codePoint: CupertinoIcons.desktopcomputer,
    CupertinoIcons.drop.codePoint: CupertinoIcons.drop,
    CupertinoIcons.sparkles.codePoint: CupertinoIcons.sparkles,
    CupertinoIcons.doc_text.codePoint: CupertinoIcons.doc_text,
    CupertinoIcons.car.codePoint: CupertinoIcons.car,
    CupertinoIcons.trash.codePoint: CupertinoIcons.trash,
    CupertinoIcons.gamecontroller.codePoint: CupertinoIcons.gamecontroller,
    CupertinoIcons.person_2.codePoint: CupertinoIcons.person_2,
    CupertinoIcons.tree.codePoint: CupertinoIcons.tree,
    CupertinoIcons.moon.codePoint: CupertinoIcons.moon,
    // Legacy MaterialIcons codePoints for persisted user tags
    0xf56b: CupertinoIcons.tag,
    0xf657: CupertinoIcons.compass,
    0xf54f: CupertinoIcons.flame,
    0xf524: CupertinoIcons.book,
    0xf598: CupertinoIcons.desktopcomputer,
    0xf772: CupertinoIcons.drop,
    0xf6e5: CupertinoIcons.sparkles,
    0xf70e: CupertinoIcons.doc_text,
    0xf6e9: CupertinoIcons.heart,
    0xf555: CupertinoIcons.car,
    0xf626: CupertinoIcons.flame,
    0xf708: CupertinoIcons.trash,
    0xf666: CupertinoIcons.gamecontroller,
    0xf6fb: CupertinoIcons.person_2,
    0xf64f: CupertinoIcons.tree,
    0xf72a: CupertinoIcons.moon,
  };

  Color get color => Color(colorValue);

  /// Normalized hashtag representation, e.g. '#gym' or '#walking'
  String get hashtag {
    if (label.startsWith('#')) return label;
    final clean = label.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    return '#$clean';
  }

  ActivityTag copyWith({
    String? id,
    String? label,
    int? iconCodePoint,
    String? iconFontFamily,
    String? iconFontPackage,
    bool clearIconFontPackage = false,
    int? colorValue,
    bool? isCustom,
  }) {
    return ActivityTag(
      id: id ?? this.id,
      label: label ?? this.label,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      iconFontPackage: clearIconFontPackage
          ? null
          : iconFontPackage ?? this.iconFontPackage,
      colorValue: colorValue ?? this.colorValue,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'iconCodePoint': iconCodePoint,
    'iconFontFamily': iconFontFamily,
    'iconFontPackage': iconFontPackage,
    'colorValue': colorValue,
    'isCustom': isCustom,
  };

  factory ActivityTag.fromJson(Map<String, dynamic> json) {
    return ActivityTag(
      id:
          json['id'] as String? ??
          'tag_${DateTime.now().millisecondsSinceEpoch}',
      label: json['label'] as String? ?? 'Tag',
      iconCodePoint:
          (json['iconCodePoint'] as num?)?.toInt() ??
          CupertinoIcons.tag.codePoint,
      iconFontFamily: json['iconFontFamily'] as String? ?? 'MaterialIcons',
      iconFontPackage: json['iconFontPackage'] as String?,
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF0A84FF,
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }

  /// Top 15 research-backed daily human activities
  static List<ActivityTag> get default15Tags => [
    ActivityTag(
      id: 'tag_walking',
      label: 'Walking',
      iconCodePoint: CupertinoIcons.compass.codePoint,
      colorValue: 0xFF30D158, // Green
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_gym',
      label: 'Gym',
      iconCodePoint: CupertinoIcons.flame.codePoint,
      colorValue: 0xFFFF453A, // Red
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_studying',
      label: 'Studying',
      iconCodePoint: CupertinoIcons.book.codePoint,
      colorValue: 0xFF0A84FF, // Blue
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_deep_work',
      label: 'Deep Work',
      iconCodePoint: CupertinoIcons.desktopcomputer.codePoint,
      colorValue: 0xFF5E5CE6, // Indigo
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_bathing',
      label: 'Bathing',
      iconCodePoint: CupertinoIcons.drop.codePoint,
      colorValue: 0xFF64D2FF, // Teal/Sky
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_washroom',
      label: 'Washroom',
      iconCodePoint: CupertinoIcons.sparkles.codePoint,
      colorValue: 0xFF64D2FF,
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_reading',
      label: 'Reading',
      iconCodePoint: CupertinoIcons.doc_text.codePoint,
      colorValue: 0xFFFF9F0A, // Orange
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_meditation',
      label: 'Meditation',
      iconCodePoint: CupertinoIcons.heart.codePoint,
      colorValue: 0xFFBF5AF2, // Purple
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_commute',
      label: 'Commute',
      iconCodePoint: CupertinoIcons.car.codePoint,
      colorValue: 0xFFFFD60A, // Yellow
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_cooking',
      label: 'Cooking',
      iconCodePoint: CupertinoIcons.flame.codePoint,
      colorValue: 0xFFFF9F0A,
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_chores',
      label: 'Chores',
      iconCodePoint: CupertinoIcons.trash.codePoint,
      colorValue: 0xFF8E8E93, // Gray
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_gaming',
      label: 'Gaming',
      iconCodePoint: CupertinoIcons.gamecontroller.codePoint,
      colorValue: 0xFFFF375F, // Pink
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_family',
      label: 'Family',
      iconCodePoint: CupertinoIcons.person_2.codePoint,
      colorValue: 0xFF30D158,
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_dining',
      label: 'Dining',
      iconCodePoint: CupertinoIcons.tree.codePoint,
      colorValue: 0xFFFF9F0A,
      isCustom: false,
    ),
    ActivityTag(
      id: 'tag_sleep',
      label: 'Sleep',
      iconCodePoint: CupertinoIcons.moon.codePoint,
      colorValue: 0xFF5E5CE6,
      isCustom: false,
    ),
  ];
}
