import 'package:flutter/material.dart';

class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.name,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.border,
    required this.text,
    required this.text2,
    required this.text3,
    required this.clock,
    required this.accent,
    required this.green,
    required this.orange,
    required this.red,
    required this.blue,
  });

  @override
  Palette copyWith({
    String? name,
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? surface3,
    Color? border,
    Color? text,
    Color? text2,
    Color? text3,
    Color? clock,
    Color? accent,
    Color? green,
    Color? orange,
    Color? red,
    Color? blue,
  }) {
    return Palette(
      name: name ?? this.name,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      surface3: surface3 ?? this.surface3,
      border: border ?? this.border,
      text: text ?? this.text,
      text2: text2 ?? this.text2,
      text3: text3 ?? this.text3,
      clock: clock ?? this.clock,
      accent: accent ?? this.accent,
      green: green ?? this.green,
      orange: orange ?? this.orange,
      red: red ?? this.red,
      blue: blue ?? this.blue,
    );
  }

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    return Palette(
      name: t < 0.5 ? name : other.name,
      bg: Color.lerp(bg, other.bg, t) ?? bg,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surface2: Color.lerp(surface2, other.surface2, t) ?? surface2,
      surface3: Color.lerp(surface3, other.surface3, t) ?? surface3,
      border: Color.lerp(border, other.border, t) ?? border,
      text: Color.lerp(text, other.text, t) ?? text,
      text2: Color.lerp(text2, other.text2, t) ?? text2,
      text3: Color.lerp(text3, other.text3, t) ?? text3,
      clock: Color.lerp(clock, other.clock, t) ?? clock,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      green: Color.lerp(green, other.green, t) ?? green,
      orange: Color.lerp(orange, other.orange, t) ?? orange,
      red: Color.lerp(red, other.red, t) ?? red,
      blue: Color.lerp(blue, other.blue, t) ?? blue,
    );
  }

  final String name;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color border;
  final Color text;
  final Color text2;
  final Color text3;
  final Color clock;
  final Color accent;
  final Color green;
  final Color orange;
  final Color red;
  final Color blue;

  bool get isDark => name != 'light' && name != 'eink';
  bool get supportsCustomAccent => name != 'matrix' && name != 'eink';
  Color get onAccent => accent.computeLuminance() > 0.179
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  Color get accentSoft => accent.withValues(alpha: isDark ? 0.18 : 0.12);
  Color get accentGlassTint => accent.withValues(alpha: isDark ? 0.24 : 0.16);
  Color get subtext => text2;
  Color get surface1 => surface;
  Color get glassRim => isDark
      ? const Color(0xFFFFFFFF).withValues(alpha: 0.12)
      : const Color(0xFF000000).withValues(alpha: 0.08);
  Color get greenSoft => green.withValues(alpha: isDark ? 0.18 : 0.12);
  Color get orangeSoft => orange.withValues(alpha: isDark ? 0.18 : 0.12);
  Color get redSoft => red.withValues(alpha: isDark ? 0.18 : 0.12);
  Color get blueSoft => blue.withValues(alpha: isDark ? 0.18 : 0.12);
}

extension PaletteContextExtension on BuildContext {
  Palette get palette =>
      Theme.of(this).extension<Palette>() ?? paletteFor('dark');
}

Palette paletteFor(
  String theme, {
  bool highContrast = false,
  String accentName = 'blue',
}) {
  final accent = accentColorFor(accentName, theme: theme);
  if (theme == 'light') {
    return Palette(
      name: 'light',
      bg: const Color(0xFFF2F2F7),
      // Apple Grouped Base Surface (Sheets / Pinned Headers): #F7F7F9
      surface: const Color(0xFFF7F7F9),
      // Apple Grouped Card Surface: #FFFFFF
      surface2: const Color(0xFFFFFFFF),
      // Apple Tertiary Control / Fill: #E5E5EA
      surface3: const Color(0xFFE5E5EA),
      border: highContrast ? const Color(0xFF8E8E93) : const Color(0xFFE5E5EA),
      text: const Color(0xFF000000),
      text2: highContrast
          ? const Color(0xFF1A1A1A)
          : const Color(0xFF3C3C43).withValues(alpha: 0.75),
      text3: highContrast ? const Color(0xFF3C3C43) : const Color(0xFF6C6C70),
      clock: highContrast ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93),
      accent: accent,
      green: const Color(0xFF248A3D),
      orange: const Color(0xFFC46A00),
      red: const Color(0xFFD70015),
      blue: const Color(0xFF007AFF),
    );
  }
  if (theme == 'matrix') {
    return Palette(
      name: 'matrix',
      bg: const Color(0xFF000000),
      surface: const Color(0xFF000000),
      surface2: const Color(0xFF051105),
      surface3: const Color(0xFF0A220A),
      border: const Color(
        0xFF00FF41,
      ).withValues(alpha: highContrast ? 0.8 : 0.4),
      text: const Color(0xFF00FF41),
      text2: const Color(0xFF00DD38).withValues(alpha: 0.8),
      text3: const Color(0xFF008F24),
      clock: const Color(0xFF00FF41),
      accent: const Color(0xFF00FF41),
      green: const Color(0xFF00FF41),
      orange: const Color(0xFF39FF14),
      red: const Color(0xFFFF0055),
      blue: const Color(0xFF00FFCC),
    );
  }
  if (theme == 'eink') {
    return Palette(
      name: 'eink',
      bg: const Color(0xFFFFFFFF),
      surface: const Color(0xFFFFFFFF),
      surface2: const Color(0xFFF4F4F4),
      surface3: const Color(0xFFE5E5EA),
      border: const Color(0xFF000000),
      text: const Color(0xFF000000),
      text2: const Color(0xFF2A2A2A),
      text3: const Color(0xFF666666),
      clock: const Color(0xFF000000),
      accent: const Color(0xFF000000),
      green: const Color(0xFF222222),
      orange: const Color(0xFF444444),
      red: const Color(0xFF000000),
      blue: const Color(0xFF111111),
    );
  }
  final amoled = theme == 'amoled';
  return Palette(
    name: theme,
    // Apple Dark: Pure OLED Black canvas creates luminous contrast for glass surfaces
    bg: amoled ? Colors.black : const Color(0xFF000000),
    // Apple Secondary Grouped Background: #1C1C1E (Base for modal sheets, dialogs & pinned headers)
    surface: amoled ? const Color(0xFF0A0A0C) : const Color(0xFF1C1C1E),
    // Apple Tertiary Grouped Background: #2C2C2E (Cards, tiles & elevated containers)
    surface2: amoled ? const Color(0xFF141416) : const Color(0xFF2C2C2E),
    // Apple Quaternary Fill: #3A3A3C (Controls, input fills, action circles & selected highlights)
    surface3: amoled ? const Color(0xFF1E1E22) : const Color(0xFF3A3A3C),
    // Apple System Separator / Hairline Border: #48484A (crisp, visible contrast on surfaces 1, 2, and 3)
    border: amoled
        ? (highContrast ? const Color(0xFF666666) : const Color(0xFF333338))
        : (highContrast ? const Color(0xFF8E8E93) : const Color(0xFF48484A)),
    text: const Color(0xFFFFFFFF),
    // Apple Secondary Label: #8E8E93
    text2: highContrast ? const Color(0xFFE5E5E5) : const Color(0xFF8E8E93),
    // Calibrated for WCAG AA contrast on #2C2C2E / #141416
    text3: highContrast ? const Color(0xFFBDBDBD) : const Color(0xFF8E8E93),
    clock: amoled
        ? (highContrast ? const Color(0xFF8E8E93) : const Color(0xFF48484A))
        : (highContrast ? const Color(0xFF98989D) : const Color(0xFF5A5A5E)),
    accent: accent,
    green: amoled ? const Color(0xFF30D158) : const Color(0xFF34C759),
    orange: amoled ? const Color(0xFFFF9F0A) : const Color(0xFFFF9500),
    red: amoled ? const Color(0xFFFF453A) : const Color(0xFFFA2D48),
    // Apple Music Accent Red
    blue: amoled ? const Color(0xFF0A84FF) : const Color(0xFF007AFF),
  );
}

/// The 11 curated iOS 27 tonal accent keys.
const List<String> curatedAccentKeys = [
  'blue',
  'indigo',
  'violet',
  'rose',
  'coral',
  'orange',
  'amber',
  'green',
  'teal',
  'cyan',
  'graphite',
];

/// Display labels for the 11 curated iOS 27 tonal accents.
const Map<String, String> curatedAccentLabels = {
  'blue': 'System Blue',
  'indigo': 'Indigo',
  'violet': 'Violet',
  'rose': 'Rose',
  'coral': 'Coral Red',
  'orange': 'Sunset Orange',
  'amber': 'Amber Gold',
  'green': 'Emerald',
  'teal': 'Teal',
  'cyan': 'Cyan',
  'graphite': 'Graphite',
};

/// Migrates legacy 20-color accent keys to the 11 curated iOS 27 tonal accents.
String migrateAccentKey(String name) {
  return switch (name.toLowerCase().trim()) {
    'blue' => 'blue',
    'indigo' => 'indigo',
    'violet' || 'purple' || 'lavender' => 'violet',
    'rose' || 'pink' => 'rose',
    'coral' => 'coral',
    'orange' || 'peach' => 'orange',
    'amber' || 'sand' || 'brown' => 'amber',
    'green' || 'emerald' || 'sage' || 'olive' => 'green',
    'teal' || 'mint' => 'teal',
    'cyan' || 'sky' => 'cyan',
    'graphite' || 'slate' => 'graphite',
    _ => 'blue',
  };
}

Color accentColorFor(String name, {String theme = 'dark', bool light = false}) {
  if (theme == 'matrix') return const Color(0xFF00FF41);
  if (theme == 'eink') return const Color(0xFF000000);

  final isLight = theme == 'light' || light;
  final isAmoled = theme == 'amoled';
  final canonical = migrateAccentKey(name);

  return switch (canonical) {
    'indigo' =>
      isLight
          ? const Color(0xFF4B49D0)
          : (isAmoled ? const Color(0xFF7D89FF) : const Color(0xFF5E5CE6)),
    'violet' =>
      isLight
          ? const Color(0xFF7E3AF2)
          : (isAmoled ? const Color(0xFFC76BFF) : const Color(0xFFBF5AF2)),
    'rose' =>
      isLight
          ? const Color(0xFFC92A56)
          : (isAmoled ? const Color(0xFFFF4F73) : const Color(0xFFFF375F)),
    'coral' =>
      isLight
          ? const Color(0xFFC83E2B)
          : (isAmoled ? const Color(0xFFFF6E59) : const Color(0xFFFF5E47)),
    'orange' =>
      isLight
          ? const Color(0xFFB85400)
          : (isAmoled ? const Color(0xFFFFA928) : const Color(0xFFFF9F0A)),
    'amber' =>
      isLight
          ? const Color(0xFF9E6700)
          : (isAmoled ? const Color(0xFFFFDD33) : const Color(0xFFFFD60A)),
    'green' =>
      isLight
          ? const Color(0xFF1F7A36)
          : (isAmoled ? const Color(0xFF34D960) : const Color(0xFF30D158)),
    'teal' =>
      isLight
          ? const Color(0xFF0B726D)
          : (isAmoled ? const Color(0xFF4ED4EC) : const Color(0xFF40C8C0)),
    'cyan' =>
      isLight
          ? const Color(0xFF00719C)
          : (isAmoled ? const Color(0xFF73D8FF) : const Color(0xFF64D2FF)),
    'graphite' =>
      isLight
          ? const Color(0xFF5A5E66)
          : (isAmoled ? const Color(0xFF98989D) : const Color(0xFF8E8E93)),
    _ =>
      isLight
          ? const Color(0xFF007AFF)
          : (isAmoled ? const Color(0xFF0A84FF) : const Color(0xFF007AFF)),
  };
}
