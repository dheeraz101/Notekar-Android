# NoteKar Structured Design System & OS-Like Specification (`NkTokens`)

> **Design Philosophy**: *"Simple for everyone. Powerful for people who need it."*  
> A structured, **Tailwind-style / OS-like** design token and template system combining Apple Human Interface Guidelines spatial clarity with Android native authenticity—explicitly engineered for NoteKar's air-gapped chronometer, session timer, and intentional habit-ledger workflows.  
> **Companion Roadmap**: [`NOTEKAR_MASTER_ROADMAP_AND_PLAN.md`](./NOTEKAR_MASTER_ROADMAP_AND_PLAN.md) (migration phases, R1–R5 implementation plan, and CI hygiene gates).  
> **Originality Guarantee**: All `BitChord` and `Artefact` craft insights documented herein are translated into **original NoteKar chronometer/habit-tracker abstractions**—never direct layout or component reuse.

## Authoritative Design References

All design decisions in this specification MUST be grounded in and verified against the following official references before implementation:

| Reference | Scope | URL |
|---|---|---|
| **Apple HIG — Design Principles** | Core spatial, clarity, depth, and feedback principles | https://developer.apple.com/design/human-interface-guidelines/design-principles |
| **Apple HIG — Root** | Complete platform-wide component and pattern catalog | https://developer.apple.com/design/human-interface-guidelines/ |
| **Apple HIG — Foundations** | Color, typography, icons, layout, motion, and accessibility foundations | https://developer.apple.com/design/human-interface-guidelines/foundations |
| **Apple HIG — Layout** | Safe areas, margins, grouping, and adaptive layout on all device classes | https://developer.apple.com/design/human-interface-guidelines/layout |
| **Apple HIG — Typography** | Type scales, tracking, line height, Dynamic Type, and font pairing | https://developer.apple.com/design/human-interface-guidelines/typography |
| **Apple HIG — Materials** | Translucency, vibrancy, blur tiers, and surface layering rules | https://developer.apple.com/design/human-interface-guidelines/materials |
| **Flutter UI** | Flutter widget catalog, theming, and rendering pipeline | https://docs.flutter.dev/ui |
| **Flutter UI — Accessibility & Styling** | Semantic labels, contrast, text scaling, and touch-target guidelines for Flutter | https://docs.flutter.dev/ui/accessibility/ui-design-and-styling |

> [!IMPORTANT]
> These references supersede any stale inline comments or prior design doc values. When a token value (radius, font size, spacing, contrast ratio) conflicts with an upstream HIG rule, the HIG takes precedence—update the token and document the rationale.

---

## 1. Core Principles & Token Reconciliation

### 1.1 Apple HIG Clarity × Android Native Authenticity
1. **Apple HIG Spatial Discipline**:
   - Continuous superellipse squircle curvature (`ContinuousSquircleBorder`) on static and transform-animated surfaces.
   - Calibrated surface layering (`bg` → `surface` → `surface2` → `surface3`) with `0.5pt` hairline borders (`palette.border`) and `glassRim` specular highlights.
   - Single-source **Inter** UI typography with negative optical tracking on display headings and slight positive tracking on `12–13pt` metadata, plus **BebasNeue** / **Inter** with mandatory OpenType `.withTabularFigures()` on all chronometers and counters.
   - Dual-track motion (`NkMotion.surface` vs `NkMotion.capsule`) and `40ms`-throttled semantic haptics (`AppHaptics`).
2. **Android Native Platform Authenticity**:
   - Material 3 zoom page transitions (`ZoomPageTransitionsBuilder()`), edge-to-edge transparent chrome (`SystemUiOverlayStyle` driven by live `palette.bg.computeLuminance() > 0.45`), and predictive back gesture handling (`PredictiveBackPeek`).
   - RemoteViews home widgets, Quick Settings tiles, and flat monochrome vector notification icons (`ic_stat_notekar`).
   - Explicit GPU-budgeted translucency tiers (`blur` / `0.33x` scaled frost / opaque accessibility fallback).

### 1.2 Reconciled Baseline vs `HEAD` (`1266227`) Drift
Previous revisions of `DESIGN_SYSTEM.md` contained stale colors (`#F8FAFC`, `#0B0F19`, `#151C2C`, `#121212`) and conflicted with `lib/theme/app_tokens.dart` (`cardVal = 28.0` vs `16.0pt`), `lib/main.dart` (`TextTheme`), and `.agents/rules/03-apple-hig-ui-consistency.md`. **This specification is the single authoritative contract** to which `app_tokens.dart`, `palette.dart`, `main.dart`, and `03-apple-hig-ui-consistency.md` converge during Phases 1–2:
- **Card Radius**: `rCard = 24.0` (standard grouped & timeline cards), `rCardCompact = 16.0` (compact habit/timeline items), `rSheet = 28.0` (modal sheets & dialogs).
- **Squircle Border Fix**: `NkRadii.squircleCardBorder` and `squircleSheetBorder` in `lib/theme/app_tokens.dart:142-157` MUST return `ContinuousSquircleBorder` (currently return `RoundedRectangleBorder`).
- **Switch Parity Fix**: `NkSwitchTile` (`lib/widgets/design_system/nk_list_tile.dart:283`) MUST render `NkIosSwitch` (`62×32` stretchable capsule) instead of `Switch.adaptive`.
- **Divider Alignment Fix**: `NkSpacing.dividerIndent` MUST equal `62.0pt` (`screenGutter 16 + iconBox 32 + iconGap 14`, fixing the `56.0pt` offset in `app_tokens.dart:68`).
- **Font Asset Fix**: `pubspec.yaml:50-60` currently bundles only `Inter-Regular.ttf` (400), `Inter-Bold.ttf` (700), and `Inter-Italic.ttf`; add `Inter-Medium.ttf` (500), `Inter-SemiBold.ttf` (600), and `Inter-ExtraBold.ttf` (800) (or `Inter-VariableFont.ttf`).

---

## 2. Semantic Color & Theme System (`Palette` — Tailwind-Style Roles)

All colors resolve through `Palette extends ThemeExtension<Palette>` (`lib/models/palette.dart`) across **5 Themes** (`dark` default, `amoled`, `light`, `matrix`, `eink`), **High Contrast**, and **11 Curated iOS 27 Tonal Accents** (`blue`, `indigo`, `violet`, `rose`, `coral`, `orange`, `amber`, `green`, `teal`, `cyan`, `graphite`, with `migrateAccentKey` for legacy keys and `supportsCustomAccent = false` on `matrix` & `eink`). **Zero raw `Color(0x...)` literals are permitted outside `lib/models/palette.dart` and `lib/theme/`.****

### 2.1 Core Surface, Border & Ink Roles (Verified Hexes from `lib/models/palette.dart`)

| Tailwind-Style Role | `Palette` Slot | Light | Dark (Default) | AMOLED | Matrix | E-Ink | Contrast / Usage Rule |
|---|---|---|---|---|---|---|---|
| `surface-canvas` | `bg` | `#F2F2F7` | `#000000` | `#000000` | `#000000` | `#FFFFFF` | Root scaffold & home chronometer backdrop (or habit color during active full-color session) |
| `surface-base` | `surface` | `#F7F7F9` | `#1C1C1E` | `#0A0A0C` | `#000000` | `#FFFFFF` | Modal sheets (`NkSheetScaffold`), pinned headers |
| `surface-card` | `surface2` | `#FFFFFF` | `#2C2C2E` | `#141416` | `#051105` | `#F4F4F4` | Grouped cards (`NkCard`), timeline session cards |
| `surface-fill` | `surface3` | `#E5E5EA` | `#3A3A3C` | `#1E1E22` | `#0A220A` | `#E5E5EA` | Secondary controls, icon wells, segmented tracks |
| `border-hairline` | `border` | `#E5E5EA` (`#8E8E93` HC) | `#48484A` (`#8E8E93` HC) | `#333338` (`#666666` HC) | `#00FF41 @ 0.4` (`0.8` HC) | `#000000` | `0.5pt` inset dividers, solid card outlines |
| `border-rim` *(new)* | `glassRim` | `#D1D1D6 @ 0.85` | `#FFFFFF @ 0.16` | `#FFFFFF @ 0.10` | `#00FF41 @ 0.35` | `#000000` | Specular rim for floating capsules & glass overlays (replaces raw literals in `glass.dart` & `home_minimal_toolbar_capsule.dart`) |
| `ink-primary` | `text` | `#000000` | `#FFFFFF` | `#FFFFFF` | `#00FF41` | `#000000` | >= 7:1 contrast; primary labels, values, note body |
| `ink-secondary` | `text2` | `#3C3C43 @ 0.75` (`#1A1A1A` HC) | `#8E8E93` (`#E5E5E5` HC) | `#8E8E93` (`#E5E5E5` HC) | `#00DD38 @ 0.8` | `#2A2A2A` | >= 4.5:1 contrast; subtitles, timestamps, status labels |
| `ink-muted` | `text3` | `#6C6C70` (`#3C3C43` HC) | `#636366` (`#BDBDBD` HC) | `#636366` (`#BDBDBD` HC) | `#008F24` | `#666666` | **Artefact Ink Discipline**: restrict to chevrons, handles, placeholders; never multi-line prose |
| `clock-rest` | `clock` | `#D1D1D6` (`#8E8E93` HC) | `#5A5A5E` (`#98989D` HC) | `#48484A` (`#8E8E93` HC) | `#00FF41` | `#000000` | Resting chronometer digits; switches to `#000000` / `#FFFFFF` when full-color session `bg.computeLuminance() > 0.45` |

### 2.2 Semantic Status & Soft Tint Roles

| Status Role | `Palette` Slot | Light | Dark | AMOLED | `*Soft` Token *(new, 12–15% surface tint)* |
|---|---|---|---|---|---|
| Positive / Session IN | `green` / `greenSoft` | `#248A3D` | `#34C759` | `#30D158` | `green.withValues(alpha: isLight ? 0.12 : 0.16)` |
| Warning / Paused | `orange` / `orangeSoft` | `#C46A00` | `#FF9500` | `#FF9F0A` | `orange.withValues(alpha: isLight ? 0.12 : 0.16)` |
| Destructive / Alert | `red` / `redSoft` | `#D70015` | `#FA2D48` | `#FF453A` | `red.withValues(alpha: isLight ? 0.12 : 0.16)` |
| Info / Neutral Accent | `blue` / `blueSoft` | `#007AFF` | `#007AFF` | `#0A84FF` | `blue.withValues(alpha: isLight ? 0.12 : 0.16)` |
| Brand Interactive | `accent` / `onAccent` | `accentColorFor(name, 'light')` | `accentColorFor(name, 'dark')` | `accentColorFor(name, 'amoled')` | `onAccent`: `accent.computeLuminance() > 0.179 ? #000000 : #FFFFFF`; `accentSoft` & `accentGlassTint` |

### 2.3 `NkHabitTone` — Day-Tint / Night-Jewel Tokens *(Original Adaptation of Artefact `CardTone`)*
Replaces hardcoded hexes in `lib/utils/category_service.dart:53-108` (`#007AFF`, `#5856D6`, `#AF52DE`, `#34C759`, `#FF2D55`, `#30B0C7`):
```dart
class NkHabitTone {
  const NkHabitTone({
    required this.swatch,       // Saturated hue for icon badges & full-color session canvas
    required this.surfaceTint,  // Light: airy pastel tint (8-12%); Dark/AMOLED: deep jewel tint (14-18%)
    required this.borderTint,   // Calibrated 0.5pt border around habit chips & rainbow timeline cards
    required this.glyphColor,   // WCAG-guaranteed icon/label color on surfaceTint
    required this.sessionInk,   // #000000 or #FFFFFF for full-color session home overlay
  });
}
```
- **Light Mode**: Soft tinted fills (`surfaceTint`) paired with darkened saturated `glyphColor` (`accentColorFor(..., theme: 'light')`).
- **Dark & AMOLED Mode**: Avoids muddy darkened pastels by using rich jewel-saturated `swatch` + luminous `glyphColor` over low-luminance `surfaceTint` anchored on `surface2`.
- **E-Ink & High Contrast**: Automatically flips `surfaceTint` to crisp `surface2` + `1.0pt` solid `border` for zero-ambiguity readability.

### 2.4 Accessibility Solid-Surface Switch
All translucent wrappers (`Glass`, `HomeMinimalToolbarCapsule`, `DynamicHeaderCapsule`) MUST check:
```dart
final useGlass = enableTranslucency &&
    !highContrast &&
    !reduceMotion &&
    AdaptiveEngine().supportsBlur;
```
When `useGlass == false` (matching Artefact's `cleanAppearance` / `reduceTransparency` pattern), surfaces render opaque `p.surface` / `p.surface2` with `p.border` (`0.5pt`–`0.8pt`), preserving identical padding and radii.

---

## 3. Canonical Typography Scale (`NkTokens.typography`)

Retires the conflicting `TextTheme` in `lib/main.dart:267-322` so `ThemeData.textTheme` derives directly from `NkTokens.typography`. Pairs **Inter** (with bundled weights `w400`, `w500`, `w600`, `w700`, `w800`) and BitChord-inspired **optical tracking compensation** (tight negative tracking on headlines, gentle positive tracking on `12–13pt` captions).

| Token (`NkTokens.typography.*`) | Size | Weight | Line Height | Tracking | Canonical Usage |
|---|---:|---:|---:|---:|---|
| `largeTitle` | `34pt` | `w800` | `40pt` | `-0.8` | Screen & sheet hero titles (`AppSheetLargeTitle`) |
| `title1` | `28pt` | `w700` | `34pt` | `-0.6` | Onboarding headlines, summary modal titles |
| `title2` | `22pt` | `w700` | `28pt` | `-0.4` | Dashboard section titles, empty-state headers |
| `title3` | `20pt` | `w600` | `25pt` | `-0.3` | Stat numbers, secondary headings |
| `headline` | `17pt` | `w600` | `22pt` | `-0.25` | Sheet navbar title, emphasized row headers |
| `body` / `bodyStrong` | `16pt` | `w400` / `w600` | `22pt` | `-0.15` | Default list row title (`NkListTile`), note body |
| `callout` | `15pt` | `w500` | `20pt` | `-0.1` | `NkButton` (regular), status trailing values, habit chips |
| `subheadline` | `14pt` | `w400` | `19pt` | `0.0` | Row subtitles, timeline metadata |
| `footnote` | `13pt` | `w400` | `18pt` | `+0.05` | Group footer copy, secondary descriptions, small buttons |
| `caption` | `12pt` | `w500` (`w700` eyebrow) | `16pt` | `+0.2` (`+0.6` eyebrow) | Section uppercase headers, pills — **minimum readable prose floor** (Artefact rule) |
| `micro` *(glyph/badge only)* | `11pt` | `w600` | `14pt` | `+0.3` | Single-word badges & compact tab labels only; never multi-line prose |

### Chronometer & Numeric Invariants
- **Tabular Figures**: Every timestamp, elapsed timer, streak counter, and analytics metric MUST call `.withTabularFigures()` (`NkTokens.typography.tabular.*`).
- **Home Clock Dial (`ClockFace`)**: Scales proportionally by viewport breakpoint (`NkLayout.clockScale(size)`) within `[76..106]pt` (`Inter` `w800`, `-2.5` tracking) and `[96..144]pt` (`BebasNeue` `w400`, `+1.0` tracking), preserving `FittedBox(fit: BoxFit.scaleDown)` as a final overflow safeguard.

---

## 4. 4pt Spacing & Pixel-Alignment Grid (`NkSpacing`)

Retires `spacing4..spacing64` in `lib/utils/app_utils.dart:51-59` (278 legacy refs) in favor of `NkTokens.spacing`:

| Token | Value | Usage |
|---|---:|---|
| `xxs` | `2pt` | Micro hairline gaps, title-to-subtitle gap |
| `xs` | `4pt` | Tight chip padding, `NkSubToggleRow` vertical coupling, `pillInset` |
| `sm` | `8pt` | Element gaps, drag-handle spacing |
| `md` | `12pt` | Vertical gap between grouped cards & form fields |
| `lg` | `16pt` | Canonical `screenGutter` (Compact), horizontal row padding |
| `xl` | `20pt` | `screenGutter` (Medium/Expanded), dialog body insets |
| `xxl` | `24pt` | Section vertical rhythm |
| `xxxl` | `32pt` | Empty-state horizontal padding, `iconBox` size |
| `huge` | `48pt` | Hero clearances, `NkTouchTarget.minInteractive` |

### Canonical Row & Divider Alignment Constants *(BitChord Precision Adapted to NoteKar)*
- `rowPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12)`
- `iconBox = 32.0` (`8pt` squircle icon tile)
- `iconGap = 14.0`
- `dividerIndent = 62.0` (`16 + 32 + 14` — guarantees hairline dividers start pixel-for-pixel under row title text!)
- `navBarGutter = 19.0`, `navBarLift = 6.0`

---

## 5. Radii & Performance-Aware Squircle Rules (`NkRadii`)

| Token | Value | Shape Class Rule | Usage |
|---|---:|---|---|
| `rXs` | `6pt` | `BorderRadius` | Micro count badges, heatmap cells |
| `rSm` | `8pt` | `ContinuousSquircleBorder` | Leading `32×32` icon tiles in `NkListTile` |
| `rMd` | `12pt` | `BorderRadius` | Compact inputs, media thumbnails, chips |
| `nested` / `rButton` | `14pt` | `ContinuousSquircleBorder` | Nested cards, compact inputs, chips |
| `rCardCompact` | `16pt` | `BorderRadius` (scrolling) / `Squircle` (static) | Compact timeline items, habit chips, toast pills |
| `cardGrouped` | `20pt` | `ContinuousSquircleBorder` | Grouped settings cards, timeline cards |
| `rCard` | `26pt` | `ContinuousSquircleBorder` (static) / `BorderRadius` (lists) | Standard standalone `NkCard`, dashboard containers |
| `sheetOuter` / `rSheet` / `rDialog` | `28pt` | `ContinuousSquircleBorder` | `NkSheetScaffold`, `AppSheet`, modal dialogs |
| `rPill` | `999pt` | `StadiumBorder` / `BorderRadius.circular(999)` | `NkButton` (default `isPill: true`), `DynamicHeaderCapsule`, `Toolbar`, `NkPillSegmentedControl` |

> **Skia / Impeller Performance Rule *(from Artefact `Shapes.kt`)***: Use `ContinuousSquircleBorder` **only** on static or transform-animated surfaces (`NkSheetScaffold`, modal dialogs, `DynamicHeaderCapsule`, static `NkCard` settings groups). Inside high-velocity scrolling `ListView.builder` cells (`HistoryDialog`, `TimelineSessionCard`), use circular `BorderRadius` (`rCard` / `rCardCompact`) to avoid per-frame Skia path-mask re-uploads.

---

## 6. Responsive Layout & Breakpoint System (`NkLayout` / `NkBreakpoints`)

Replaces scattered `MediaQuery.sizeOf` magic offsets (`note_kar_home.dart:5117-5118`, `app_sheet.dart:203`) with explicit window size classes computed via `LayoutBuilder`:

| Size Class | Width Range | `screenGutter` | Content Max Width | Sheet / Dialog Max Width | Grid Columns (`ExecutiveHub` / `Checkpoints`) |
|---|---|---:|---:|---:|---|
| **`Compact`** (Phones) | `< 600dp` | `16pt` | Full width | Sheet: full (`460pt` floating) · Dialog: `360pt` | 2 columns (or 1 for dense cards) |
| **`Medium`** (Foldables / Small Tablets) | `600..839dp` | `20pt` | `readableMaxWidth = 720pt` | Sheet: `540pt` · Dialog: `400pt` | `SliverGridDelegateWithMaxCrossAxisExtent(280)` (2–3 cols) |
| **`Expanded`** (Large Tablets / Landscape) | `>= 840dp` | `24pt` | `readableMaxWidth = 720pt` | Sheet: `540pt` · Dialog: `420pt` | `SliverGridDelegateWithMaxCrossAxisExtent(280)` (3–4 cols) |

### Touch Target & Text Scaling Guarantees
1. **Touch Targets**: All interactive controls (`NkListTile`, `NkButton`, `CheckpointsQuickBar` Stop button, `HigSectionHeader` action links) MUST satisfy `>= 48×48dp` (`NkTouchTarget.minInteractive`), using transparent hit-slop padding when visuals are compact (`36×36`).
2. **Font Scaling**: Global `textScaler` clamped `[0.85, 2.0]` (`main.dart:409`). When `textScaleFactor > 1.15`, `NkPillSegmentedControl`, `CheckpointsQuickBar` chips, and `NkButton` automatically allow `maxLines: 2` and expand container min-height instead of ellipsizing or overflowing.

---

## 7. Predefined Component & Layout Templates (`lib/widgets/design_system/`)

All UI code MUST compose from the canonical `design_system.dart` barrel. Legacy `SettingsGroup`, `SettingsRow`, `SettingsSwitchRow`, `HigGroupedCard`, `HigRow`, `HigSwitchRow`, and `HIGEmptyState` are retired into `Nk*` equivalents:

### 7.1 Layout Templates
- **`NkPageScaffold`**: Standard full-screen route scaffold (`palette.bg`, centered `ConstrainedBox(maxWidth: NkLayout.readableMaxWidth)`, responsive `screenGutter`, `SafeArea` bottom inset, optional `TopFadeBlur` / 16-stop `NkEdgeScrim` header).
- **`NkSheetScaffold`** *(replaces raw `AppSheet` literals)*: Modal bottom sheet / floating dialog (`NkRadii.rSheet = 28pt` `ContinuousSquircleBorder`, `36×4.5pt` drag handle, `NkLayout.sheetMaxWidth = 540pt` on Medium/Expanded, `SafeArea(bottom: true)`, `NkScrollEdgeFade` wrapping scrollable body, `NkMotion.surface` entrance/exit).

### 7.2 Core & Original Adapted Components
| Component | Replaces | Key Contract |
|---|---|---|
| **`NkCard`** | `SettingsGroup`, `HigGroupedCard` | Grouped inset card (`surface2`, `0.5pt` `border`, `rCard = 24pt` or `rCardCompact = 16pt`), uppercase `caption` header (`+0.6` tracking), `footnote` footer, `dividerIndent = 62pt` (only when children contain icons). |
| **`NkListTile`** | `SettingsRow`, `HigRow` | `minHeight >= 48dp`, `32×32` `rSm = 8pt` icon badge, `body` title, `subheadline`/`footnote` subtitle, trailing status/chevron, `PressableScale` + `NkFocusRing`. |
| **`NkSwitchTile`** | `SettingsSwitchRow`, `HigSwitchRow` | Identical to `NkListTile` + **`NkIosSwitch`** (`62×32` stretchable capsule, fixing `Switch.adaptive` at `nk_list_tile.dart:283`) + `AppHaptics.selection()`. |
| **`NkSubToggleRow`** *(new — BitChord adaptation)* | Flat indented switch rows | Parent-anchored dependent toggle: no leading icon, no top divider, tight `4pt` coupling under parent `NkSwitchTile`; auto-restores top divider/padding if isolated by search filtering inside **`NkSearchableCard`**. |
| **`NkButton`** | Ad-hoc `FilledButton` / `Container` | Variants: `.primary`, `.secondary`, `.ghost`, `.destructive`; `52pt` regular / `48pt` min interactive (`>= 48dp` hit box), `isPill: true` (`999pt` capsule default), `p.onAccent` foreground contrast, `NkTokens.typography.callout`, `isLoading` state. |
| **`NkPillSegmentedControl`** | `SegmentedSetting` | Sliding pill thumb (`NkMotion.capsule`), `rPill`, `maxLines: 2` when `textScale > 1.15`, `AppHaptics.selection()`. |
| **`NkEmptyState`** | `HIGEmptyState` | Circle-tinted icon (`64×64`), `title2` headline, `footnote` description, optional `NkButton.secondary` CTA, `compact` mode. |
| **`NkBottomBarTapGuard`** *(new — BitChord adaptation)* | Unprotected bottom home gap | `8pt` `HitTestBehavior.opaque` pointer buffer above `Toolbar` / `HomeMinimalToolbarCapsule` / `UndoToast` preventing phantom home-screen chronometer logs. |
| **`NkScrollEdgeFade`** *(new — Artefact adaptation)* | Hard scroll clip in `AppSheet` | `ShaderMask(BlendMode.dstIn)` top/bottom fade controlled by `ScrollMetricsNotification` (`extentBefore > 0` / `extentAfter > 0`). |
| **`NkEdgeScrim`** *(new — BitChord adaptation)* | Banded gradient / heavy scroll blur | 16-stop `EaseInCubic` vertical scrim in `palette.bg` / `palette.surface` for low-tier or scroll-heavy sheets when `BackdropFilter` is disabled. |
| **`NkFocusRing`** *(new — Artefact adaptation)* | Invisible focus in `PressableScale` | `2pt` `p.accent` squircle outline rendered when `FocusNode.hasFocus` is active (Switch Access / external keyboard accessibility). |
| **`NkAnchoredContextOverlay`** *(new — BitChord adaptation)* | Detached `AppleHigActionSheet` on cards | In-place `1.02x` lift (`NkMotion.capsule`) on long-pressed `TimelineSessionCard` / `CheckpointsQuickBar` pill with soft backdrop dim and compact horology actions (*Edit Note*, *Trim*, *Merge*, *Repeat Habit*, *Delete*). |

---

## 8. Dual-Track Motion, GPU Blur Budget & Throttled Haptics

### 8.1 `NkMotion` (Dual-Track Vocabulary — Adapted from Artefact `Fluid` vs `GlassMotion`)
1. **`NkMotion.surface`** *(Routes, `NkSheetScaffold`, `NkCard` expand, timeline collapse — zero overshoot)*:
   - Enter curve: `Cubic(0.32, 0.72, 0.0, 1.0)` (`280–350ms`)
   - Exit curve: `Curves.easeInCubic` (`200ms`)
   - Press scale: `0.97` critically damped (`150ms`)
2. **`NkMotion.capsule`** *(Floating `DynamicHeaderCapsule`, `NkPillSegmentedControl`, `UndoToast`, `NkAnchoredContextOverlay`)*:
   - Spring curve: `Cubic(0.25, 0.9, 0.35, 1.0)` (`220–260ms`, single soft pass beyond target)
   - **Opacity Invariant**: Overshoot curves apply **strictly to draw-time `scale` and `translation`**, never to `opacity` (opacity uses `Curves.linear` / `Curves.easeOut` clamped `[0.0..1.0]`).
3. **Reduce Motion & Low-End Collapse**: When `_reduceMotion == true` or `MediaQuery.disableAnimationsOf(context) == true`, durations collapse to `Duration.zero` (or `100ms` cross-fade).

### 8.2 GPU Blur & Scrim Budget (Adapted from BitChord `TopFadeBlur` / `BottomFadeScrim`)
- **Tier 1 (`supportsBlur && !highContrast && !reduceMotion`)**: `BackdropFilter` at capped sigma (`<= 12.0` standard, `6.0` on low-memory devices; `0.33x` scaled frost for pinned top bars) + `NkEdgeScrim` foot fade.
- **Tier 2 (Scrolling Sheets & Low-Tier GPUs)**: Zero `BackdropFilter` over active scrolling feeds; use **16-stop `EaseInCubic` `NkEdgeScrim`** + opaque `p.surface` (`p.border` `0.8pt` rim).
- **Tier 3 (High Contrast / E-Ink)**: Solid `p.surface2` + `1.0pt` crisp `p.border`, zero blur, zero drop shadow.

### 8.3 Throttled Horology Haptics (`AppHaptics`)
Add a **`40ms` per-channel debounce gate** inside `AppHaptics` (`lib/utils/app_utils.dart:76`) so rapid habit taps, 5-minute `SmartTrimSheet` detents, and crown-swipe toggles never stack vibrations:
- `selection`: Mode/category pill switch, `NkIosSwitch` flip, segmented control, trim detent.
- `medium`: Chronometer tap log (`single`), session start (`in`), session stop (`out`), anchored context lift.
- `heavy`: Permanent delete, vault reset, warning/blocked-tap feedback.
