# NoteKar (`Notekar - Flutter`) — Master Strategic Roadmap & Implementation-Ready Specification

> [!WARNING]
> **Superseded**: This document is superseded by `docs/NOTEKAR_IMPROVEMENT_ROADMAP.md` and `docs/NOTEKAR_DESIGN_SYSTEM.md` (see `docs/NOTEKAR_*.md`).

> **Document Scope**: Combined High-Level Roadmap & Implementation-Ready Technical Plan covering Requirements **R1–R5** under strict **Plan-Only Constraint (C1)**.  
> **Verified Repository Baseline (`HEAD`)**: `1266227` (`v8.0.1+26112001` in `pubspec.yaml:5`) · Dart SDK `^3.12.0` · **207** Dart files in `lib/` (**196** non-l10n, non-generated) · **76** `*_test.dart` suites in `test/` · `dart format` (283 files, exit 0) & `flutter analyze --fatal-infos --fatal-warnings` (exit 0).  
> **Companion Specification**: [`DESIGN_SYSTEM.md`](./DESIGN_SYSTEM.md) (Tailwind-style / OS-like canonical token, typography, spacing, breakpoint, and component specification) and [`NOTEKAR_IMPROVEMENT_PLAN.md`](./NOTEKAR_IMPROVEMENT_PLAN.md) (reconciled 100-item backlog).  
> **Protected Invariants**: All implementations derived from this plan MUST preserve all 11 domain invariants in `NOTEKAR_PROTECTED_FEATURES.md` / `.agents/rules/11-notekar-domain-invariants.md`, strict 100% air-gapped zero telemetry, and original NoteKar chronometer/habit-ledger identity (zero direct layout/component reuse from `BitChord` or `Artefact`).

## Authoritative Design References

All design decisions in this roadmap MUST be grounded in and verified against the following official references before implementation:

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
> When implementing any phase of this plan, all token values (radius, spacing, typography, contrast) must be cross-checked against the Apple HIG foundations and Flutter UI documentation above. These references resolve ambiguity and must be cited in PR descriptions for design-related changes.

---

## Executive Summary & High-Level Strategic Roadmap

NoteKar (`Notekar - Flutter`) is a mature offline-first chronometer, timestamp logger, and life ledger (`5,628`-line home screen, `34` settings sub-pages, `22` native Kotlin files, `76` test suites). However, deep inspection at `HEAD` (`1266227`) reveals five interconnected structural issues:

1. **R1 — Full-Color Session Home Screen Regression (`BROKEN` in `HEAD`)**: Commit `d0b61c4` unconditionally stripped `bg: adaptive`, `clock: contrastClock`, and adaptive status-bar luminance handling from `NoteKarHome`, breaking the `71040abc` full-color home screen behavior across all themes. Secondary UX/lifecycle gaps (`_adaptiveModeColor` defaulting to `false`, `CheckpointPreset` lacking per-habit color, habit chips opening `CheckpointSessionSheet` instead of arming home tap, and missing session/category cleanup across `HistoryDialog.onEndLiveSession`, `_stopGoalSession`, `_syncBackgroundLogs`, and `_undoLast`) compound the regression.
2. **R2 — Structural Drift & Unwired Abstractions**: Three god-files (`note_kar_home.dart` 5,628 total lines / 136 `setState` calls; `settings_dialog.dart` 5,107 total lines; `history_dialog.dart` 4,645 total lines) bypass dead abstractions (`PrefKeys`, `SettingsProvider`/`SettingsController`, `HomeSessionController`), leaving **9 verified preference key & default mismatches**, **101** direct `SharedPreferences.getInstance()` calls, **596** raw `'m-'`/`'notekar.'` key occurrences across **24** files (**139** unique keys), **39** scattered `MethodChannel` definitions, and **177** silent `catch (_)` blocks.
3. **R3 — Design Token & Responsive Fragmentation**: While `Palette` (`lib/models/palette.dart`) and `NkTokens` (`lib/theme/app_tokens.dart`) exist, `NkTokens.*` appears only **34** external times (**35** total including `NkTokens._()` in `app_tokens.dart:6`) compared to **1,478** numeric `fontSize:` literals (**1,530** total `fontSize:` occurrences), **1,220** raw `EdgeInsets.*`, **876** raw `BorderRadius.circular(`, and **448** raw `Color(0x` occurrences across **393** lines (**134** in `palette.dart` + **314** outside `palette.dart`). Three incompatible card/row/empty-state families coexist (`133` `SettingsGroup(` vs `6` `NkCard` tokens / `3` `NkCard(` calls), `pubspec.yaml:50-60` lacks `Inter` weights `500/600/800`, `NkSwitchTile` regresses to `Switch.adaptive`, and no `NkBreakpoints` system exists.
4. **R4 — Reference Analysis (`BitChord` & `Artefact`) → Original NoteKar Adaptations**: Translating the underlying engineering craft of `BitChord` (continuous corner curvature, optical weight/tracking shifts, pixel-aligned settings indents, 16-stop anti-banding scrims, tap guards, sub-row isolation) and `Artefact` (Day-Tint/Night-Jewel tones, static-vs-scrolling squircle performance rule, scroll-edge fades, 720dp readable columns, dual-track motion, throttled haptics, focus rings) into **original NoteKar chronometer & habit-ledger components**—without copying either app's music-player or document-desk layouts.
5. **R5 — Tooling, Formatting & Project-Management Hygiene**: Hardening `analysis_options.yaml` (`strict-inference: true`, scoped deprecation policy), unifying `scripts/install-git-hook.ps1` with `lefthook.yml`/`verify.ps1`/CI, adding a deterministic CI design-hygiene ratchet (`scripts/check_design_hygiene.ps1`), and syncing stale project docs (`NOTEKAR_AUDIT.md`, `NOTEKAR_TESTING_PLAN.md`, `NOTEKAR_PROTECTED_FEATURES.md`, `NOTEKAR_IMPROVEMENT_PLAN.md`) to `v8.0.1+26112001` / 76 test suites.

### Phased Execution Roadmap & Dependency DAG

```mermaid
flowchart LR
    P0["Phase 0: R1 Hotfix & Doc Truth\n(Full-Color Session Restore + Spec Sync)"] --> P1["Phase 1: State, Prefs & Token Foundation\n(PrefMigrator + PrefKeys + Palette/NkTokens + Inter Fonts)"]
    P1 --> P2["Phase 2: Component Consolidation & Home Split\n(NkCard/NkSwitchTile/NkSheetScaffold + NoteKarHome Coordinators)"]
    P2 --> P3["Phase 3: Hotspot UI Migration & R4 Craft\n(Top 10 Drift Files + BitChord/Artefact Original Adaptations)"]
    P3 --> P4["Phase 4: Strict Lints, CI Hygiene & Governance\n(analysis_options + Hygiene Ratchet + Hook/CI Parity)"]
```

| Phase | Primary Scope | Prerequisites | Key Exit Gate |
| :--- | :--- | :--- | :--- |
| **Phase 0** | **R1** full-color session backdrop fix + 5-path session cleanup & `_undoLast` restoration + `DESIGN_SYSTEM.md` / `NOTEKAR_IMPROVEMENT_PLAN.md` reconciliation | Plan approval | `test/home_session_full_color_test.dart` passes across Light/Dark/AMOLED/E-Ink/Matrix; `flutter test` (77+ suites) & fatal analyze green |
| **Phase 1** | **R2/R3** `PrefKeys` + `PrefMigrator`, `SettingsController` wiring, `Palette` & `NkTokens` fixes, `Inter` weights in `pubspec.yaml`, `NkLayout` breakpoints | Phase 0 | Zero preference key mismatches; `NkRadii.squircle*Border` returns `ContinuousSquircleBorder`; `NkSwitchTile` renders `NkIosSwitch` |
| **Phase 2** | **R2/R3** `NoteKarHome` coordinator extraction, `NativeBridge` consolidation, `SettingsGroup`/`HigGroupedCard` → `NkCard`, `AppSheet` → `NkSheetScaffold` | Phase 1 | `NoteKarHome` < 1,200 lines; `SettingsGroup(` & `HigGroupedCard(` = 0; `SharedPreferences.getInstance(` outside services = 0 |
| **Phase 3** | **R3/R4** Top 10 drift hotspots migrated, `NkHabitTone` Day-Tint/Night-Jewel palette, `NkBottomBarTapGuard`, `NkScrollEdgeFade`, `NkSubToggleRow`, `NkMotion`, `NkAnchoredContextOverlay` | Phase 2 | Top 10 hotspots use `NkTokens`/`NkCard`; zero touch targets < 48dp; visual QA on Light/Dark/AMOLED/Compact/Expanded |
| **Phase 4** | **R5** `analysis_options.yaml` hardening, `scripts/check_design_hygiene.ps1` CI gate, unified Git hooks, `NOTEKAR_AUDIT/TESTING/PROTECTED` doc sync | Phase 3 | Zero `deprecated_member_use: ignore`; CI enforces ratchet baselines; hook/CI/verify parity 100% |

---

## R1 — Old Sessions Full-Color Home Screen Investigation & Concrete Fix Plan

### R1.1 Definitive Verdict

**VERDICT: BROKEN in `HEAD` (`1266227`).**  
Compared against commit `71040abc` (where selecting a category/mode or running a two-way session with adaptive color enabled painted the entire home screen canvas in the chosen color and restored the default canvas on session end), `HEAD` **never changes the home screen background color** in **any** theme (`light`, `dark`, `amoled`, `matrix`, `eink`) and **never changes the clock contrast color**. Additionally, four UX and lifecycle gaps prevent the full end-to-end *"select any habit → tap home screen → full-color session → restore default color on session end"* workflow from functioning reliably.

### R1.2 Verified Git History Timeline (`5369c1a` → `HEAD`)

| Commit | Date / Tag | Verified Change | Impact on R1 |
| :--- | :--- | :--- | :--- |
| `5369c1a` | `2026-09-20` | Introduced `"Adaptive Color"` toggle (`m-adaptive-color` / `adaptive_mode_color`, default `false`) in `ModesCategoriesSettingsPage` and `NoteKarHome`. | Added feature flag (off by default). |
| `a6f460d` | `2026-09-21` | Implemented full-color home backdrop in `_NoteKarHomeState.p` (`bg: adaptive`, luminance-based `clock: contrastClock`, `accent: adaptive`), `_applySystemUiStyle()` luminance status-bar icon calculation, and `AnimatedContainer(duration: 300ms, color: palette.bg)`. | Established full-color home screen. |
| `71040abc` | `2026-11-07` (`7.5.13(26BR1107)`) | Verified working baseline. `Palette get p` applied `bg: adaptive`, `clock: contrastClock`, `accent: adaptive`; `_applySystemUiStyle()` tracked `adaptive.computeLuminance() > 0.45`. | **Working reference commit.** |
| `5285175` | `2026-11-14 08:20` | Preserved full-color home canvas (`p.bg`), fixed bottom toolbar contrast (`toolbar.dart:403-405` checks `p.bg.computeLuminance() < 0.45`), isolated `CheckpointsDashboardScreen` (`checkpoints_dashboard_screen.dart:79-85`), and reset `_activeCategory = 'All'` on habit session stop. | Hardened full-color UI readability. |
| `d0b61c4` | `2026-11-14 23:03` | *"fix(ui): preserve dark mode session surfaces..."* — Rewrote `Palette get p` (`note_kar_home.dart:327-340`) to `return base.copyWith(accent: adaptive);` unconditionally, stripped `adaptive != null` luminance check in `_applySystemUiStyle()` (`5009-5029`), and added `test/adaptive_palette_dark_mode_test.dart`. | **Introduced the regression breaking R1 across all themes.** |
| `1266227` | `HEAD` (`v8.0.1(26BR1120)`) | Current state of `Notekar - Flutter`. | **R1 remains broken.** |

### R1.3 Exact `71040abc..HEAD` Diff & Root-Cause Evidence

> **Baseline Anchor (`1266227`)**: All file line numbers, symbol names, and `71040abc..HEAD` comparisons in § R1 are anchored to baseline commit `1266227` (`HEAD`). If concurrent or in-flight working-tree edits have already added `CheckpointPreset.colorValue` (`lib/models/checkpoint.dart:4-89`) or `CheckpointService.getPresetById` (`lib/services/checkpoint_service.dart:106-111`), verify and retain those additions against Step 2 rather than re-adding duplicates, and replace any partial R1 edits in `note_kar_home.dart` or `lib/widgets/` with the full Step 1–3 specification below.

1. **`Palette get p` Regression (`lib/screens/note_kar_home.dart:327-340`)**:
   ```diff
   # git diff 71040abc..HEAD -- lib/screens/note_kar_home.dart
         final adaptive = _activeAdaptiveColor;
         if (adaptive != null) {
   -       final lum = adaptive.computeLuminance();
   -       final contrastClock = lum > 0.45
   -           ? const Color(0xFF000000)
   -           : const Color(0xFFFFFFFF);
   -       return base.copyWith(
   -         bg: adaptive,
   -         clock: contrastClock,
   -         accent: adaptive,
   -       );
   +       // In dark and AMOLED themes, preserve the pristine dark canvas and surfaces.
   +       // Modulate the interactive accent token cleanly without inverting surfaces to white.
   +       return base.copyWith(accent: adaptive);
         }
   ```
   - **Primary Root Cause**: Even though the comment in `d0b61c4` specifically mentions *"dark and AMOLED themes"*, the code removed `bg: adaptive` and `clock: contrastClock` **unconditionally for every theme** (including `light`). Both `AnimatedContainer` (`lib/screens/note_kar_home.dart:5093-5096`) and `Scaffold` (`5620-5624`) read `palette = p`, so `palette.bg` stays frozen at `base.bg` (`#F2F2F7` in light, `#000000` in dark/AMOLED).
2. **`_applySystemUiStyle()` & Duplicate `build()` Overlay Regression (`lib/screens/note_kar_home.dart:5009-5029, 5591-5605`)**:
   - In `71040abc`, `_applySystemUiStyle()` computed `isDarkIcons = adaptive != null ? adaptive.computeLuminance() > 0.45 : light`.
   - In `HEAD` (`5009-5029`), `_applySystemUiStyle()` uses `final isDarkIcons = !p.isDark;`, and `build()` (`5591-5602`) duplicates `final isDarkIcons = !palette.isDark;`. If `bg` changes to a bright habit color while `p.isDark == true` (or a dark habit color while `p.isDark == false`), status bar and navigation icons become unreadable.
3. **`ClockFace` Contrast Interaction (`lib/widgets/clock_face.dart:211-227`)**:
   - `ClockFace` checks `isContrastClock = widget.p.clock == const Color(0xFFFFFFFF) || widget.p.clock == const Color(0xFF000000)`. When `d0b61c4` stopped passing `clock: contrastClock`, `clock` stayed `base.clock` (`#5A5A5E` dark / `#48484A` AMOLED / `#D1D1D6` light), and active sessions overrode clock digits with `sessionColor` (`p.green` or `p.orange`) — which would vanish against a green or orange full-color session backdrop!
4. **Secondary Root Causes & Habit/Session Flow Gaps**:
   - **Gap A — Flag Off by Default**: `_adaptiveModeColor` initializes to `false` (`note_kar_home.dart:307, 782-785`), and `ModesCategoriesSettingsPage:421-422` only labels it *"Match theme to active mode"* without distinguishing full-color session backdrop vs accent tint.
   - **Gap B — `CheckpointPreset` Lacks Per-Habit Color**: `CheckpointPreset` (`lib/models/checkpoint.dart:4-23`) has `id`, `label`, `emoji`, `targetMinuteOfDay`, `category` (default `'Routine'`), `iconCodePoint`, `activeDays` — **no `colorValue` field**. All habits resolve color solely via `getCategoryMeta(preset.category, base).color` (`lib/utils/category_service.dart:23-109`), causing 7 of 8 default `'Routine'` habits to share `#30B0C7`.
   - **Gap C — Habit Chip Tap Opens Sheet Instead of Arming Home Tap**: `CheckpointsQuickBar` (`lib/widgets/checkpoints_quick_bar.dart:308-311`) invokes `widget.onLogCheckpoint(preset)` → `_handleLogCheckpoint` (`note_kar_home.dart:3016-3043`) → `CheckpointSessionSheet.show(...)` (`lib/dialogs/checkpoint_session_sheet.dart:45-82`). Tapping a habit chip does **not** arm the home screen tap target (`_handleTap` → `_logEntry`); starting a live session via `_handleStartLiveCheckpointSession` (`note_kar_home.dart:3079-3133`) starts the session inside the modal instead of on home tap.
   - **Gap D — Conditional Reset in `_logEntry()` (`note_kar_home.dart:1454-1463, 1496-1505`)**: Ending a two-way session by tapping the home screen only resets `_activeCategory = 'All'` if `_activeHabitSessionPresetId != null || _sessionTargetDuration != null`. If the user picked a Mode/Category (`_activeCategory != 'All'`) or started a goal session without a habit preset, ending the session leaves `_activeCategory` non-`'All'`—so `palette.bg` would remain stuck in the category color after session end!
   - **Gap E — Incomplete Session-End & Undo Cleanup Across 4 Additional Paths**:
     - `HistoryDialog.onEndLiveSession` (`note_kar_home.dart:3268-3282`) clears `_inout`, `_sessionStart`, `_isPaused`, `_pausedAt`, **but omits** clearing `_activeHabitSessionPresetId`, `_sessionTargetDuration`, `_hasTriggeredRoutineAlarm`, `_activeCategory`, and their prefs keys (`'m-active-habit-preset-id'`, `'m-session-target-duration-mins'`, `'m-active-cat'`), or calling `_applySystemUiStyle()`.
     - `_stopGoalSession` (`note_kar_home.dart:2578-2585`) clears `_activeGoalId`, leaving `_activeCategory` set if `_startGoalSession` (`2556-2558`) changed it.
     - `_syncBackgroundLogs` (`note_kar_home.dart:2473-2482`, invoked when Android Home Widget or `FloatingTimerService` records `entry.type == 'out'`) clears `_inout`, `_sessionStart`, `_isPaused`, `_pausedAt` without clearing `_activeCategory`, `_activeHabitSessionPresetId`, `_sessionTargetDuration`, or calling `_applySystemUiStyle()`.
     - `_undoLast` (`note_kar_home.dart:2080-2113`) restores `_inout` and `_sessionStart` when undoing an `'in'` or `'out'` moment without restoring/clearing `_activeCategory` / `_activeHabitSessionPresetId` or calling `_applySystemUiStyle()`.
   - **Gap F — Zero Widget Test Coverage**: `test/adaptive_palette_dark_mode_test.dart:1-61` tests `paletteFor('dark').copyWith(accent: ...)` in isolation; zero tests in `test/` mount `NoteKarHome` to verify full-color session background transitions or session-end color restoration.

### R1.4 Concrete Implementation-Ready Fix Specification

#### Step 1: Reconcile `d0b61c4` Surface Safety with Full-Color Session Canvas
Update `test/adaptive_palette_dark_mode_test.dart` and `lib/screens/note_kar_home.dart` so **both** requirements hold cleanly without breaking dark/AMOLED cards, home overlays, or modal sheets:
1. **Locked Session Backdrop Defaults & Theme Policy (`PrefKeys.adaptiveColorStyle = 'm-adaptive-color-style'`)**:
   - **Locked Defaults**: Initialize `_adaptiveModeColor = true` and `adaptiveColorStyle = 'full_session'` on new installs (while honoring explicit user opt-outs saved in prefs: `_adaptiveModeColor = false` or `adaptiveColorStyle = 'accent_only'`).
   - Values: `'full_session'` (default — paints full-color home `bg` during armed/active sessions) vs `'accent_only'` (opt-out preserving `d0b61c4`'s dark/AMOLED canvas with accent tint only for users who prefer an OLED-dark session backdrop).
   - **`eink` & `matrix` Theme Policy**: Under `'full_session'`, `'eink'` (`#FFFFFF`/`#000000` paper fidelity, `palette.dart:161-179`) and `'matrix'` (`#000000`/`#00FF41` phosphor fidelity, `palette.dart:140-160`) **intentionally opt out** of chromatic full-color canvas fills and preserve their theme-native monochrome/phosphor `base.bg` and `base.clock` (equivalent to `'accent_only'` / native ink). Full-color `bg: adaptive` applies to `'light'`, `'dark'`, and `'amoled'`.
   - Update copy in `ModesCategoriesSettingsPage` (`411-449`) to present *"Full-Color Session Canvas"* (default) vs *"Accent Only"*.
2. **Luminance-Calibrated `Palette get p` + Dedicated `canvasInk` (`lib/screens/note_kar_home.dart:327-340`)**:
   - Compute `_activeAdaptiveColor` using:
     1. If `_activeHabitPresetId` (armed or active) has `colorValue != null`, return `Color(colorValue!)`.
     2. Else if `_activeCategory != 'All'`, return `getCategoryMeta(_activeCategory, base).color`.
     3. Else if `_mode == 'two-way' && (_sessionStart != null || _inout == 'out')`, return `base.green`.
   - **Critical Surface/Ink Invariant (Do NOT Mutate `p.text` / `p.text2`)**:
     - `NoteKarHome.build()` passes `palette` (`p`) to surface-backed home cards (`DynamicHeaderCapsule:5262`, `CheckpointsQuickBar:5315`, `_buildSobrietyStreakCard:5255`, `_lastDeletedPreview:5543`) that paint card fills with `p.surface`/`p.surface2` (still `base.surface*`) and labels with **`p.text`/`p.text2`**. Overwriting `p.text` with `contrastClock` would produce **black text on `#2C2C2E`/`#141416` dark cards** in Dark/AMOLED mode on bright colors (e.g., Amber `#FFCC00`) and **white text on `#FFFFFF` white cards** in Light mode on dark colors (e.g., Indigo `#5856D6`).
     - Therefore, keep `71040abc`'s luminance-calibrated `bg` and `clock` override when `adaptive != null`, `style == 'full_session'`, `_theme != 'eink'`, `_theme != 'matrix'`, and a habit/mode is armed or a two-way session is active — while **preserving `accent: base.accent`** (only `'accent_only'` modulates `accent` per `d0b61c4`):
       ```dart
       final lum = adaptive.computeLuminance();
       final contrastClock = lum > 0.45 ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
       return base.copyWith(bg: adaptive, clock: contrastClock);
       ```
       Keeping `accent: base.accent` prevents uncalibrated raw habit/category colors (such as `#FFCC00` Amber, `lum = 0.6445`) from bypassing `accentColorFor(...)` (`lib/models/palette.dart:212-299`) and breaking contrast on surface-backed controls (`DynamicHeaderCapsule` at `dynamic_header_capsule.dart:385, 435, 465, 470, 644, 650, 668, 696, 707, 765, 788`, `HomeCategoryPills` at `home_category_pills.dart:145, 150, 184, 195, 201`, and `HomeMinimalToolbarCapsule` at `home_minimal_toolbar_capsule.dart:95` — which would otherwise drop to `1.32:1`–`1.51:1` on Light `#FFFFFF`/`#EFEFF2` surfaces). `base.text`, `base.text2`, `base.surface*`, and `base.accent` all stay calibrated to `base`, and `CheckpointsDashboardScreen:79-85` keeps `paletteFor(widget.p.name)`.
   - **Fix `Toolbar`, `Glass`, `DynamicHeaderCapsule`, `HomeMinimalToolbarCapsule`, and `UndoToast` Contrast (Opaque Light-on-Dark + Translucency Guard)**:
     - Unlike `DynamicHeaderCapsule` and `CheckpointsQuickBar`, `Toolbar` (`note_kar_home.dart:5472`; `lib/widgets/toolbar.dart:122-127, 568-573, 633-639, 734-737`) and `Glass` (`lib/widgets/glass.dart:38-44`) do **not** read `p.text`/`p.text2`; both compute `isLight = !p.isDark && p.bg.computeLuminance() >= 0.45`. In Light theme (`p.isDark == false`, `p.surface == #F7F7F9`, `p.surface3 == #E5E5EA`) over dark habit backdrops (`0xFF007AFF`, `0xFF34C759`, `0xFFFA2D48`, `lum < 0.45`), `isLight` flips to `false`, switching `Toolbar` text/icons to `#FFFFFF` while `Glass` falls back to `p.surface` (`#F7F7F9`) and `Toolbar` icon wells stay `p.surface3` (`#E5E5EA`) — producing `1.07:1`–`1.26:1` white-on-white illegibility (whereas `_bottomNavDecoration` at `toolbar.dart:403-412` already switches to `const Color(0xFF18181B)` when `!isLight && !isAmoled`). Additionally, because `note_kar_home.dart:5497-5499` passes `activeGoalTitle: _activeCategory != 'All' ? _activeCategory : null`, `isGoalActive` (`toolbar.dart:129-132`) is `true` for any active habit/category; on a dark-flipped `Glass` (`#1C1C1E`), Light `base.accent` (`#007AFF` `3.57:1`, `#4F5BD5` `2.68:1`, `#795548` `2.30:1`) inside `toolbar.dart:280-290` would also under-contrast.
     - **Translucency Chromatic-Bleed Hazard (`_enableTranslucency = true` / `blur = true`)**: When the user enables Translucency (`m-translucency = true`), `Glass` (`glass.dart:46-49`, `alpha: 0.68`/`0.72`), `HomeMinimalToolbarCapsule` (`home_minimal_toolbar_capsule.dart:44-52`, `alpha: 0.75`/`0.90`), and `DynamicHeaderCapsule` (`dynamic_header_capsule.dart:169`, `alpha: 0.78`) blend 22%–32% of `p.bg` into their surfaces, collapsing `base.accent` (`#007AFF`) contrast on `Toolbar:280-290` (`1.79:1`–`2.88:1`), `DynamicHeaderCapsule:385, 459-470, 668` (`1.92:1`–`2.92:1`), and `HomeMinimalToolbarCapsule:95` (`1.87:1`–`2.72:1`) on chromatic session backdrops (`0xFFFFCC00`, `0xFF34C759`, `0xFF007AFF`, `0xFFFA2D48`).
     - **Locked Fix**:
       1. In `lib/widgets/glass.dart:36-49`, compute `final isChromaticBg = p.bg != paletteFor(p.name).bg;` (or `p.bg.toARGB32() != paletteFor(p.name).bg.toARGB32()`). When `!isLight && !p.isDark` (Light theme over a dark session backdrop), set `baseSurface = const Color(0xFF1C1C1E)` instead of Light `p.surface` (`#F7F7F9`): `final baseSurface = isLight ? const Color(0xFFFFFFFF) : (p.isDark ? p.surface : const Color(0xFF1C1C1E));`. Clamp translucent surface opacity to **`1.0` (opaque)** (`effectiveBlur = blur && !isChromaticBg && AdaptiveEngine().supportsBlur;`, `effectiveAlpha = effectiveBlur ? (isLight ? 0.72 : 0.68) : 1.0;`, and `isChromaticBg ? 1.0 : (opacity * effectiveAlpha).clamp(0.0, 1.0)`) so chromatic session backdrops never bleed into `Glass` even when `m-translucency = true` (retaining blur only on neutral resting `base.bg`).
       2. Apply the same chromatic-backdrop opacity clamp (`isChromaticBg ? 1.0 : ...`) in `lib/widgets/dynamic_header_capsule.dart:169` (`p.surface2.withValues(alpha: isChromaticBg ? 1.0 : (widget.blur ? 0.78 : 0.94))` using `p.bg != paletteFor(p.name).bg`, plus `!_isFullColorCanvasActive` on `blur` in `note_kar_home.dart:5278-5281`) and `lib/widgets/home_minimal_toolbar_capsule.dart:43-53` (`palette.bg != paletteFor(palette.name).bg ? 1.0 : ...`, plus `!_isFullColorCanvasActive` in `_buildMinimalToolbarCapsule`), keeping `base.accent` at `3.47:1`–`5.42:1` across Light/Dark/AMOLED with zero chromatic bleed.
       3. In `lib/widgets/toolbar.dart:282, 334, 657, 678, 756`, replace direct `p.surface3` icon-well fills with `(!isLight && !p.isDark) ? const Color(0xFF3A3A3C) : p.surface3`; and in `toolbar.dart:280-290` (active goal flag badge), when `(!isLight && !p.isDark)` use `const Color(0xFF3A3A3C)` fill and `toolbarTextColor` (`#FFFFFF`, `11.35:1` contrast) instead of Light `p.accent.withValues(alpha: 0.16)` / `p.accent` (preserving `5285175`'s crisp `#FFFFFF` toolbar ink on dark session backdrops with >= 10:1 contrast).
       4. Route `UndoToast` (`note_kar_home.dart:5449`) to `p: _p` (`base`) so `"Undo"` (`widget.p.accent` in `lib/widgets/feedback_widgets.dart:201`) and `Glass` always stay calibrated to `base` and never wash out on bright/matching session accents.
   - **Dedicated `canvasInk` Helper & Raw-Canvas Elements**:
     - Expose `Color get _canvasInk => (_isFullColorCanvasActive && palette.bg.computeLuminance() > 0.45) ? const Color(0xFF000000) : (_isFullColorCanvasActive ? const Color(0xFFFFFFFF) : palette.text3);` (or derive directly from `palette.clock` when `isContrastClock`).
     - Route every raw-canvas element painted directly over `palette.bg` to `canvasInk` / surface backing:
       - `LiveClockFace` (`note_kar_home.dart:5175`): already renders `palette.clock` (`contrastClock`).
       - Resting hint text (`note_kar_home.dart:5405-5406`): replace `palette.text3` with `_canvasInk.withValues(alpha: _isFullColorCanvasActive ? 0.82 : 1.0)`.
       - Minimal toolbar drag indicator (`note_kar_home.dart:5525`): replace `palette.text3` with `_canvasInk.withValues(alpha: 0.30)`.
       - `CoachmarkTooltip` (`note_kar_home.dart:5196`, `lib/widgets/home_coachmark_tooltip.dart:51-94`, which currently paints `TooltipArrowPainter(color: p.accent)` at `53`, container `color: p.accent` at `58`, `Colors.white24` inner icon badge at `74`, and `Colors.white` icon/text at `79, 89`): during full-color sessions, render a `base.surface2`-backed pill and `TooltipArrowPainter` fill with `base.border` outline, replacing `Colors.white24` (`74`) with `base.surface3` and `Colors.white` (`79, 89`) with `base.text` so neither the pill nor the inner touch icon renders white-on-white in Light theme.
       - **`CheckpointsQuickBar` Header Row (`1266227:lib/widgets/checkpoints_quick_bar.dart:107-176, 220-260`)**: Although the left `'Habits ($completedCount/${presets.length})'` pill (`111-176`) already wraps in an opaque `p.surface2` `Container` (`126-173`), `Icons.flag_rounded` (`146`) compares `p.bg.computeLuminance()` instead of `p.surface2.computeLuminance()`, the collapse chevron (`169`) uses `p.text3` (`2.33:1` on Dark `#2C2C2E`), and the right `'Insights'` + `Icons.chevron_right_rounded` dashboard button (`220-260`) uses an unbacked `Padding` (`233-257`) painting `p.text3` directly onto `palette.bg` (`1.30:1` Light / `1.49:1` Dark & AMOLED on `0xFF007AFF`, `1.38:1` / `1.58:1` on `0xFFFA2D48`, `2.36:1` / `2.70:1` on `0xFF34C759`). Rather than routing header text/icons to raw `canvasInk` on `palette.bg` (where `lum > 0.45` selects `#FFFFFF` on `0xFF34C759` Emerald at only `2.22:1`), wrap the `'Insights'` dashboard button (`233-257`) in an **opaque `p.surface2` (`alpha: 1.0`)** `Container` + `Border.all(color: p.border.withValues(alpha: 0.5), width: 0.5)` (`borderRadius: BorderRadius.circular(10)`, `padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)`) matching `126-173` and the `Stop` pill (`184-216`), check `p.surface2.computeLuminance()` at `146` (`>= 3.47:1` `p.accent` or `>= 13.94:1` `p.text`), and route the collapse chevron (`169`), `'Insights'` (`244`), and `chevron_right_rounded` (`253`) from `p.text3` to **`p.text2`** inside those opaque `p.surface2` pills (`5.15:1` Light, `4.27:1` Dark, `5.64:1` AMOLED, `6.95:1` Matrix, `13.05:1` E-Ink — invariant across all 4 chromatic test colors).
       - **Both `Stop` Pills** (`CheckpointsQuickBar` default-visible pill at `note_kar_home.dart:189, 5315` → `lib/widgets/checkpoints_quick_bar.dart:184-216` when `_showCheckpointsOnHome == true`, **and** the fallback pill at `note_kar_home.dart:5347-5366` when `_showCheckpointsOnHome == false`, both of which currently paint `p.red.withValues(alpha: 0.15)` + `p.red` directly onto `palette.bg` and drop to `1.00:1`–`1.34:1` on `0xFFFA2D48` Coral/Red): back **both** pill containers with **opaque `p.surface2`** (`alpha: 1.0`, i.e. `p.surface2` / `palette.surface2` — never `0.92` alpha, which drops Dark + Amber to `3.05:1`) + `p.border` (`base.border`) + `p.red` (`base.red`) ink (`5.38:1` Light, `3.67:1` Dark, `5.40:1` AMOLED, `19.09:1` E-Ink, `4.94:1` Matrix).
       - `SavedPulse` (`note_kar_home.dart:5217` → `lib/widgets/feedback_widgets.dart:326-356`, which currently paints `color.withValues(alpha: 0.14)` + `color` ink from `momentColor(widget.p, widget.type)` directly on `palette.bg` and drops `"IN saved"` to `1.00:1` Dark / `1.81:1` Light on `0xFF34C759` Emerald): back the pill container at `feedback_widgets.dart:338-342` with **opaque `widget.p.surface2`** (`alpha: 1.0`, never `0.92` alpha which drops `type == 'single'` `#007AFF` on Dark + Amber `0xFFFFCC00` to `2.88:1`) + `Border.all(color: widget.p.border)` while preserving `momentColor(widget.p, widget.type)` ink (`'single'` `p.blue`: `4.02:1` Light, **`3.47:1` Dark**, `5.04:1` AMOLED, `17.17:1` E-Ink, `14.86:1` Matrix; `'in'` `p.green`: `4.40:1` Light, `6.28:1` Dark, `9.10:1` AMOLED, `14.47:1` E-Ink, `14.13:1` Matrix; `'out'` `p.orange`: **`3.88:1` Light**, `6.34:1` Dark, `8.95:1` AMOLED, `8.86:1` E-Ink, `14.22:1` Matrix).
   - **Migrate Modal Callers from `p` to `_p` (`base`)**:
     - Update all modal dialog/sheet callers in `note_kar_home.dart` currently passing `p: p` or `p: palette` (`29` total `p:` modal sites: `20` unshadowed `p: p` at `656, 1268, 1698, 1920, 2155, 2201, 2795, 2902, 3227, 3362, 3579, 3603, 3855, 3987, 4006, 4294, 4308, 4583, 4825, 5042`; `7` shadowed by local `final p = paletteFor(...)` at `1183` by `1176`, `1571` by `1564`, `1744` by `1737`, `2692` by `2685`, `3471` by `3466`, `3543` by `3527`, `4089` by `4082`; and `2` `p: palette` at `900` `EndOfSupportScreen.open` and `4997` `showMilestoneUnlockDialog` inside `_buildSobrietyStreakCard`) **plus** inline modal `p.`/`p` usages inside `_showAddCategoryDialog` (`1942-1978`), `_showModeSelectorSheet` (`2818-2852`), `PinSetupWidget` `Scaffold` (`4582` `backgroundColor: _p.bg` paired with `4583`), and `_showDuration` (`5031`, inline uses `5054-5070`) to pass **`_p`** (`base`, matching existing `_p` callers at `1391, 1799, 2648, 2995, 3020, 3071, 3126, 3172, 3182`), ensuring modal sheets/dialogs never inherit a home-session `bg`/`clock`/`accent` override unintentionally.
3. **Single Authoritative System Chrome Brightness (`_effectiveSystemOverlayStyle`) & `TopFadeBlur`**:
   - Replace duplicate `isDarkIcons = !p.isDark` logic in `_applySystemUiStyle()` (`5009-5029`) and `build()` (`5591-5602`) with:
     ```dart
     final isDarkIcons = palette.bg.computeLuminance() > 0.45;
     ```
     so bright habit backdrops (Amber, Cyan, Mint, Sand, E-Ink) render dark status-bar/nav icons, and deep backdrops (Indigo, Emerald, AMOLED, Dark, Matrix) render light icons.
   - Update `lib/widgets/top_fade_blur.dart:34-35` (`final isLight = p.bg.computeLuminance() > 0.45;` instead of `!p.isDark`) so `scrimBase` tracks actual backdrop luminance rather than base theme — preventing a white top scrim behind white status-bar icons in Light theme on dark habit backdrops (and matching dark icons on bright backdrops in Dark/AMOLED).

#### Step 2: Habit Selection (`CheckpointPreset.colorValue`) + Home-Tap Flow Parity
1. **Model Extension (`lib/models/checkpoint.dart:4-73` at baseline `1266227`)**:
   - Add `final int? colorValue;` to `CheckpointPreset` (`toJson`, `fromJson`, `copyWith`) — 100% backward-compatible with existing JSON (`null` falls back to `getCategoryMeta(preset.category, base).color`). *(If concurrent/in-flight working-tree edits already added `colorValue` at `checkpoint.dart:4-89` and `getPresetById` in `checkpoint_service.dart:106-111`, verify and retain them rather than re-adding duplicates.)*
   - Add a compact color swatch selector (`NkHabitTone` / `accentOptions`) in `AddEditHabitSheet` so every habit can have its own chosen color.
2. **Locked Habit Chip Tap Behavior (`PrefKeys.habitChipTapMode = 'm-habit-chip-tap-mode'`)**:
   - **Locked Default (`'arm_home'`)**: Tapping a habit chip in `CheckpointsQuickBar` **arms the habit on Home** (`_armedHabitPresetId`, capturing `_preSessionCategory`, displaying a `"Ready: <Emoji> <Label> • Tap clock to start"` banner in `DynamicHeaderCapsule`, and switching `_mode = 'two-way'` if needed). On **home screen tap (`_handleTap` → `_logEntry`)**, NoteKar logs the `'in'` `Moment` tagged with `preset.category` & `[#checkpoint:<id>]` and immediately transitions `AnimatedContainer` (`300ms`) to the habit's full color.
   - **Secondary Sheet Path (`'sheet'` + Long-Press / Info Action)**: Keep `CheckpointSessionSheet` accessible via long-press / chip info button (and via an explicit `"Arm Home Tap"` action inside `CheckpointSessionSheet`), plus an optional setting in `ModesCategoriesSettingsPage` (`habit_chip_tap_mode`: `'arm_home'` default vs `'sheet'`) so zero existing `CheckpointSessionSheet` workflows or `checkpoint_habit_fixes_test.dart` expectations are broken (`NOTEKAR_PROTECTED_FEATURES.md` compliance).

#### Step 3: Guaranteed Restoration on Session End (All 5 Exit Paths + `_undoLast`)
Extract a single private helper `_clearActiveHabitAndCategorySessionState({bool resetCategory = true})` in `_NoteKarHomeState`:
- Clears: `_activeHabitSessionPresetId = null`, `_armedHabitPresetId = null`, `_sessionTargetDuration = null`, `_hasTriggeredRoutineAlarm = false`, `_activeGoalId = null` (if goal-linked).
- When `resetCategory == true`, restores `_activeCategory = _preSessionCategory ?? 'All'` (default `'All'`), clears `_preSessionCategory = null`, and persists/removes `'m-active-cat'`.
- Removes `'m-active-habit-preset-id'`, `'m-session-target-duration-mins'`, `'m-active-goal-id'` from `SharedPreferences`.
- Calls `_applySystemUiStyle()` and `unawaited(_updateAndroidWidget())`.
- **Invoke in ALL 5 session-end paths + `_undoLast`**:
  1. `_logEntry()` (`1448-1464`, `1490-1506`, **AND `1593-1601`**):
     - Remove the `if (_activeHabitSessionPresetId != null || _sessionTargetDuration != null)` guard at lines `1454-1463` and `1496-1505` so *every* ended two-way session calls `_clearActiveHabitAndCategorySessionState()` and returns `palette.bg` to `base.bg`.
     - **CRITICAL (`note_kar_home.dart:1593-1601`)**: Update `resolvedCategory` calculation to drop the `oldActiveHabitPresetId != null` requirement on `type == 'out'`:
       ```dart
       final resolvedCategory =
           (type == 'out' &&
               oldActiveCategory != 'All' &&
               oldActiveCategory.trim().isNotEmpty)
           ? oldActiveCategory.trim()
           : (_activeCategory != 'All' && _activeCategory.trim().isNotEmpty
                 ? _activeCategory.trim()
                 : null);
       ```
       so non-habit category sessions (e.g., `'Work'`) preserve `oldActiveCategory` on the saved `'out'` `Moment` even after `_activeCategory` was reset at lines `1458`/`1500`!
  2. `_handleStopHabitSession()` (`3135-3150`).
  3. `HistoryDialog.onEndLiveSession` (`3268-3282`) — currently missing all habit/category cleanup and `_applySystemUiStyle()`.
  4. `_stopGoalSession()` (`2578-2585`) — ensures goal-initiated category overrides also restore `'All'` / `_preSessionCategory` + `_applySystemUiStyle()`.
  5. `_syncBackgroundLogs()` (`2473-2482`, when Android Home Widget or `FloatingTimerService` ends a session with `entry.type == 'out'`) — invoke `_clearActiveHabitAndCategorySessionState()` + `_applySystemUiStyle()`.
  6. `_undoLast()` (`2080-2113`):
     - When `entry.type == 'in'` (undoing session start): invoke `_clearActiveHabitAndCategorySessionState()` so armed/active habit/category backdrop clears cleanly.
     - When `entry.type == 'out'` (undoing session end): restore `_activeCategory` from `entry.category` (or matching `'in'` moment's `category`, else `'All'`) and `_activeHabitSessionPresetId` from `checkpoint:<id>` tag on `entry.tags` (or matching `'in'` moment), persist them to `SharedPreferences`, and call `_applySystemUiStyle()` + `unawaited(_updateAndroidWidget())` so the active full-color session backdrop is faithfully restored.

#### Step 4: Verification Test Plan (`test/home_session_full_color_test.dart`)
Add widget & state verification tests covering:
1. Selecting a habit/mode with an explicit color (e.g., `0xFF007AFF` Work Blue `lum = 0.211 < 0.45`, `0xFFFFCC00` bright Amber `lum = 0.645 > 0.45`, `0xFF34C759` Emerald `lum = 0.423 < 0.45`, `0xFFFA2D48` Coral/Red `lum = 0.227 < 0.45`) across **`light`**, **`dark`**, and **`amoled`** themes, plus verifying **`eink`** and **`matrix`** preserve their monochrome/phosphor `base.bg`.
2. Tapping the home screen clock band (`GestureDetector` at `note_kar_home.dart:5128`) starts a two-way session (`_inout == 'out'`) and transitions `AnimatedContainer` (`5093`) and `Scaffold.backgroundColor` (`5621`) to the habit's chosen color, while explicitly asserting:
   - `DynamicHeaderCapsule`, `CheckpointsQuickBar` (including its entire header row at `checkpoints_quick_bar.dart:107-260` in both expanded and `_isCollapsed == true` states: opaque `base.surface2` (`alpha: 1.0`) + `base.border` pills for `'Habits (x/y)'` `126-173`, `Stop` `184-216`, and `'Insights'` dashboard `233-257`, `surface2.computeLuminance()` check on `Icons.flag_rounded` `146`, and `base.text2` for `'Habits (x/y)'`, collapse chevron, `'Insights'`, and `chevron_right_rounded` across `light`/`dark`/`amoled`/`eink`/`matrix` × all 4 chromatic test colors `0xFF007AFF`, `0xFFFFCC00`, `0xFF34C759`, `0xFFFA2D48`), `CoachmarkTooltip` (`base.surface2` pill + `base.surface3` inner badge + `base.text` icon/label + `base.border` — never `Colors.white` on Light `#FFFFFF`), **both** `Stop` pills (`CheckpointsQuickBar` at `checkpoints_quick_bar.dart:184-216` when `_showCheckpointsOnHome == true` and the fallback pill at `note_kar_home.dart:5347-5366` when `_showCheckpointsOnHome == false`, each backed by **opaque `base.surface2` (`alpha: 1.0`)** + `base.border` + `base.red` across `light`/`dark`/`amoled`/`eink`/`matrix`, including `Dark + Amber` `3.67:1` and `Coral/Red` `0xFFFA2D48`), `SavedPulse` (`5217` / `feedback_widgets.dart:326-356` backed by **opaque `surface2` (`alpha: 1.0`)** + `border` + `momentColor` across `light`/`dark`/`amoled`/`eink`/`matrix`, asserting **all three** types: `type == 'single'` `p.blue` — including `3.47:1` on `Dark + Amber` `0xFFFFCC00` — `type == 'in'` `p.green` on `0xFF34C759` Emerald, and `type == 'out'` `p.orange` >= `3.88:1`), resting hint (`5406`), `ClockFace`, and `SystemUiOverlayStyle` maintain calibrated contrast.
   - **Light-theme `Toolbar` / `Glass` / `UndoToast` / `TopFadeBlur`, Translucency (`blur = true` / `m-translucency = true`) Guard & calibrated `base.accent` readability**: in Light theme on `0xFF007AFF` Work Blue (`lum < 0.45`), `Toolbar` `#FFFFFF` icons/labels (including the `isGoalActive` flag badge at `toolbar.dart:280-290` in `#FFFFFF` over `#3A3A3C` = `11.35:1`) render over dark `Glass` (`0xFF1C1C1E`) and dark icon wells (`0xFF3A3A3C`) (>= 10:1 contrast, never `#F7F7F9`/`#E5E5EA`), `TopFadeBlur` uses `Colors.black` scrim behind light status-bar icons, and `UndoToast` receives `_p` (`base`). In Light theme on `0xFFFFCC00` Amber (`lum > 0.45`), `DynamicHeaderCapsule`, `HomeCategoryPills`, `HomeMinimalToolbarCapsule`, `Toolbar` (`280-290`), and `_showAddCategoryDialog` (`1942-1978`) keep calibrated `base.accent` / `_p.accent` (never raw `0xFFFFCC00`). With **`blur = true` (`m-translucency = true`)** enabled, assert that `Glass`, `DynamicHeaderCapsule`, and `HomeMinimalToolbarCapsule` clamp surface opacity to **`1.0` (opaque)** whenever `p.bg != paletteFor(p.name).bg` across all 4 chromatic test colors (`0xFF007AFF`, `0xFFFFCC00`, `0xFF34C759`, `0xFFFA2D48`) × `light`/`dark`/`amoled` (`base.accent` `3.47:1`–`5.42:1`, `Toolbar:280-290` `11.35:1` / `17.01:1`, zero chromatic bleed), while retaining `0.68/0.72/0.75/0.78` translucent blur on neutral resting `base.bg`.
3. Ending the session via **all 5 exit paths** (home tap `'out'`, `_handleStopHabitSession`, `HistoryDialog.onEndLiveSession`, `_stopGoalSession`, and `_syncBackgroundLogs` `'out'`) restores `Scaffold.backgroundColor` to `paletteFor(theme).bg` (`#F2F2F7` / `#000000`), preserves `resolvedCategory` on non-habit `'Work'` `'out'` moments, and `_undoLast` on an `'out'` moment restores the full-color session backdrop.
4. Opting into `'accent_only'` preserves `base.bg` while modulating `accent` (preserving `d0b61c4`'s dark/AMOLED surface-safety coverage in `test/adaptive_palette_dark_mode_test.dart`).

---

## R2 — Core Structure & Stability Plan

### R2.1 High-Level Target Architecture

Move NoteKar from a monolithic stateful widget (`_NoteKarHomeState` holding 60+ fields and directly orchestrating storage, sensors, crypto, and 39 method channels) to a **4-layer offline-first architecture**:

```
┌─────────────────────────────────────────────────────────────────────────┐
│ 1. PRESENTATION LAYER (Screens, Sheets, Design System Components)       │
│    - Pure stateless/localized widgets + ValueListenableBuilder          │
│    - Zero direct SharedPreferences, Isar, or MethodChannel calls        │
├─────────────────────────────────────────────────────────────────────────┤
│ 2. STATE COORDINATORS / CONTROLLERS (ChangeNotifier / ValueNotifier)    │
│    - SettingsController (via SettingsProvider) -> ALL user preferences  │
│    - HomeSessionCoordinator (wired HomeSessionController) -> live timer │
│    - PrivacyLockCoordinator, GoalsCoordinator, ShortcutCoordinator      │
├─────────────────────────────────────────────────────────────────────────┤
│ 3. DOMAIN SERVICES & REPOSITORIES (Single Source of Truth)              │
│    - MomentRepository (reactive ValueNotifier/Stream<List<Moment>>)     │
│    - CategoryService, CheckpointService, GoalsService, VaultService     │
│    - PrefMigrator + PrefKeys (single compile-time key registry)         │
├─────────────────────────────────────────────────────────────────────────┤
│ 4. TYPED NATIVE PLATFORM BRIDGES (Android Kotlin IPC)                   │
│    - NativeFilesBridge, NativeAudioBridge, NativeWellbeingBridge,       │
│      NativeWidgetSyncBridge (replaces 39 inline MethodChannels)         │
└─────────────────────────────────────────────────────────────────────────┘
```

### R2.2 Concrete God-File Decomposition Plan

Verified line counts across `lib/` (196 non-l10n `.dart` files):

| Monolith File | Current Size (Total Lines) | Structural Smell | Concrete Decomposition Targets |
| :--- |---:|---|---|
| `lib/screens/note_kar_home.dart` | **5,628 lines** *(5,298 non-empty)* | **136 `setState`**, 60+ fields (`118-248`), duplicates `NoteKarApp` state (`3665, 3681, 3745, 3890`) | Extract: `HomeSessionCoordinator` (session start/pause/stop/habit-color/midnight rollover), `HomePrivacyLockController` (`_privacyUnlocked`, grace timer, biometric prompt), `HomeGoalCelebrationWatcher`, `HomeShortcutAndBackgroundBridge` (`_setupMethodChannelHandlers`, `_syncBackgroundLogs`), and split UI into `HomeClockCanvas`, `HomeTopOverlay`, `HomeBottomControls` with targeted `ListenableBuilder`s. Target: `< 1,200` lines. |
| `lib/dialogs/settings_dialog.dart` | **5,107 lines** *(4,928 non-empty)* | Houses main hub, route switches, search glue, and legacy inline sections | Extract `SettingsRouteRegistry` (map of section keys → page builders), `SettingsSearchCoordinator`, and move remaining inline sections into `lib/dialogs/settings/*_page.dart`. |
| `lib/dialogs/history_dialog.dart` | **4,645 lines** *(4,477 non-empty)* | Mixes timeline filtering, batch selection, gap merging, and list rendering | Extract `HistoryTimelineController` (`ValueNotifier` for filtered sections, selection set, search query) and `HistoryBatchActionBar` / `HistoryHeaderBar`. |
| `lib/dialogs/goals_sheet.dart` | **3,158 lines** *(3,070 non-empty)* | Mixes pacing math, milestone modals, and 158 raw styling literals | Extract `GoalEditorSheet` + `GoalPacingSummaryCard` + migrate to `NkCard` / `NkSheetScaffold`. |
| `lib/screens/welcome_screen.dart` | **2,919 lines** *(2,850 non-empty)* | Monolithic 4-step onboarding + inline previews + 142 styling literals | Split into `WelcomeStepPrivacy`, `WelcomeStepChronometer`, `WelcomeStepLock`, `WelcomeStepCategories` under `lib/screens/welcome/`. |
| `lib/widgets/history_calendar_view.dart` | **2,133 lines** *(2,075 non-empty)* | Combines month/day geometry math, drag gestures, and card rendering | Extract `CalendarDayLayoutCalculator` (pure Dart, unit-testable) + `CalendarTimelineBlockPainter`. |

### R2.3 Wiring Dead Abstractions & Resolving Preference Key Drift

Three existing abstractions in `lib/` currently have **0 external callers** (`PrefKeys.` = 0 refs; `HomeSessionController` = 0 callers outside lines 13–14; `SettingsProvider`/`SettingsController` = mounted in `main.dart:143-148` with 0 callers elsewhere):

1. **Eliminate the Dual Source of Truth (`NoteKarApp` ↔ `NoteKarHome` ↔ `SettingsController`)**:
   - Currently `_NoteKarHomeState` duplicates `_theme`, `_accentColor`, `_highContrast`, `_locale` (`128-145`) and manually mutates `NoteKarApp.of(context)` (`3665, 3681, 3745, 3890`).
   - **Action**: Route `NoteKarApp` (`lib/main.dart`), `NoteKarHome`, and all 34 `lib/dialogs/settings/*` pages to read/write **exclusively** through `SettingsProvider.of(context)` (`SettingsController`).
2. **Resolve All 9 Verified Preference Key & Default Mismatches** (via one-shot `PrefMigrator.migrateIfNeeded(SharedPreferences prefs)` run before `runApp` + canonical `PrefKeys` constants):

| Setting | `SettingsController` (`lib/utils/settings_controller.dart`) | `NoteKarHome` (`lib/screens/note_kar_home.dart`) | `PrefKeys` (`lib/constants/pref_keys.dart`) | Canonical Target Key & Migration Rule |
|---|---|---|---|---|
| Haptic Style | `'haptic_style'` (`:111`) | `'m-haptic-style'` (`:759`) | `PrefKeys.hapticIntensity = 'm-haptic-intensity'` (`:21`) | Standardize `PrefKeys.hapticStyle = 'm-haptic-style'`; migrate `'haptic_style'` & `'m-haptic-intensity'` if primary absent. |
| Clock Font | `'clock_font'` (`:120`) | `'m-clock-font'` (`:791`) | *(missing)* | Add `PrefKeys.clockFont = 'm-clock-font'`; fallback read `'clock_font'`. |
| Reduce Motion | `'reduce_motion'` (`:126`) | `'m-reduce-motion'` (`:756`) | *(missing)* | Add `PrefKeys.reduceMotion = 'm-reduce-motion'`; fallback read `'reduce_motion'`. |
| Acoustic Feedback | `'acoustic_feedback'` (`:128`) | `'m-acoustic-feedback'` (`:761`) | `PrefKeys.acousticFeedback = 'm-sound'` (`:19`) | Align `PrefKeys.acousticFeedback = 'm-acoustic-feedback'`; migrate `'acoustic_feedback'` & `'m-sound'`. |
| Large Text | `'large_text'` (`:131`) | `'m-large-text'` (`:778`) | *(missing)* | Add `PrefKeys.largeText = 'm-large-text'`; fallback read `'large_text'`. |
| Confirm Delete | `'confirm_delete'` default `true` (`:134`) | `'m-confirm-delete'` default `false` (`:781`) | *(missing)* | Add `PrefKeys.confirmDelete = 'm-confirm-delete'`; preserve existing `false` behavior for existing users, migrate `'confirm_delete'`. |
| Capture Mode | `'m-default-mode'` (`:109`) | `'m-mode'` (`:748`) vs `HomeSessionController` `'mode'` (`:59`) | `PrefKeys.mode = 'm-mode'` / `legacyMode = 'mode'` (`:26-27`) | Use `PrefKeys.mode = 'm-mode'`; migrate `'mode'` on boot (`HomeSessionController` must use `PrefKeys.mode`). |
| Adaptive Color | `'m-adaptive-color'` only (`:153, 449`) | Dual read `'m-adaptive-color' ?? 'adaptive_mode_color'` (`:782-785`) | `PrefKeys.adaptiveColor` / `legacyAdaptiveColor` (`:12-13`) | Use `PrefKeys.adaptiveColor` with `PrefMigrator` copy from `legacyAdaptiveColor`; remove dual writes in `ModesCategoriesSettingsPage:428-429`. |
| Pause Keys | *(not present)* | `'m-paused'` / `'m-paused-at'` (`:359-360, 1452-1453`) | `'m-session-is-paused'` / `'m-session-paused-at'` (`:35-36`) | **CRITICAL**: `PrefKeys` defines `'m-session-is-paused'`/`'m-session-paused-at'` while `NoteKarHome` & `HomeSessionController` use `'m-paused'`/`'m-paused-at'`. Standardize on `'m-paused'`/`'m-paused-at'` (since native Kotlin widgets/services may read them—verify `android/app/src/main/kotlin/` first!) and update `PrefKeys`. |

3. **Eliminate Scattered `SharedPreferences.getInstance()` (101 calls) & Raw String Keys (596 occurrences across 24 files; 139 unique keys)**:
   - Inject a pre-resolved `SharedPreferences` singleton from `main.dart` into `SettingsController`, `HomeSessionCoordinator`, `CategoryService`, `CheckpointService`, and `GoalsService`.
   - Enforce a CI rule blocking any new `SharedPreferences.getInstance()` or raw `'m-'`/`'notekar.'` string outside `lib/constants/pref_keys.dart` and `PrefMigrator`.

### R2.4 Centralize Native Platform Bridges & Remediate Silent `catch (_)` Blocks

1. **Centralize 39 `MethodChannel` Declarations**:
   - Create `lib/bridges/` containing typed wrappers around the 3+ Android channels (`notekar/files`, `notekar/audio`, `notekar/wellbeing`, plus widget sync channels):
     - `NativeFilesBridge` (vault SAF export/import, `FLAG_SECURE`, launcher alias icon switching, `openAppDetailsSettings`, widget updates)
     - `NativeAudioBridge` (M4A recording, playback, speech recognition)
     - `NativeWellbeingBridge` (`UsageStatsManager` queries, permission checks)
   - Every bridge method validates arguments, enforces `ByteData` slice bounds (Invariant 9), logs `PlatformException` via `AppLogger`, and exposes typed `Result` / fallback values—never silent `catch (_)`.
2. **Remediate 177 Silent `catch (_)` Blocks**:
   - Categorize into 3 tiers:
     - **Tier A (Data/Crypto/Persistence/IPC — e.g., `MomentRepository.initialize:65,73`, `CategoryService:181,200`, `CheckpointsQuickBar:75,84`)**: Replace `catch (_)` with `on Object catch (e, st) { AppLogger.warning('...', error: e, stackTrace: st); }` and return explicit fallback/error state.
     - **Tier B (Best-Effort Hardware/Haptics/Sensors)**: Replace with `AppLogger.debug` in debug builds so real failures are diagnosable without crashing UX.
     - **Tier C (Reactive `MomentRepository`)**: Expose `ValueListenable<List<Moment>>` from `MomentRepository` so `NoteKarHome`, `HistoryDialog`, and `CheckpointsDashboardScreen` stop manually duplicating `_entries.removeWhere / insert(0) / sort` across 10+ call sites (`note_kar_home.dart:3058-3064, 3092-3095, 3163-3166, 3190-3200`).

---

## R3 & R4 — Structured Tailwind-Style / OS-Like Design System & `BitChord` / `Artefact` Original Adaptations

> **Full Living Specification**: See [`DESIGN_SYSTEM.md`](./DESIGN_SYSTEM.md) for exact token tables, hex palettes, typography rules, breakpoint geometry, component APIs, and accessibility contracts.

### R3.1 High-Level Design Architecture & Reconciled Inconsistencies

NoteKar already contains a strong architectural seed (`Palette` in `lib/models/palette.dart`, `NkTokens` in `lib/theme/app_tokens.dart`, `lib/widgets/design_system/*`), but `lib/` currently suffers from **token bypass** and **self-contradictions**:

| Drift / Contradiction | Verified Location in `HEAD` | Concrete Resolution in `DESIGN_SYSTEM.md` & Code Plan |
|---|---|---|
| Competing Card/Row/Empty wrappers | `133` `SettingsGroup(` + `1` `HigGroupedCard(` vs `6` `NkCard`; `216` `SettingsRow`/`SettingsSwitchRow` + `7` `HigRow`/`HigSwitchRow` vs `4` `NkListTile`/`NkSwitchTile`; `8` `HIGEmptyState` vs `6` `NkEmptyState` | Unify onto `NkCard`, `NkListTile`/`NkSwitchTile`/`NkSubToggleRow`, `NkEmptyState`. Convert `SettingsGroup`/`Hig*` into thin `@Deprecated` shims during Phase 2, then delete in Phase 3. |
| `NkSwitchTile` platform regression | `lib/widgets/design_system/nk_list_tile.dart:283` uses Material `Switch.adaptive` while `SettingsSwitchRow` & `HigSwitchRow` use `NkIosSwitch` | Replace `Switch.adaptive` in `NkSwitchTile` with `NkIosSwitch` (`62×32` stretchable capsule). |
| Missing bundled `Inter` weights | `pubspec.yaml:50-60` only bundles `Inter-Regular.ttf` (400), `Inter-Bold.ttf` (700), `Inter-Italic.ttf`; UI requests `w500`, `w600`, `w800`, `w900` | Bundle `Inter-Medium.ttf` (500), `Inter-SemiBold.ttf` (600), `Inter-ExtraBold.ttf` (800) (or `Inter-VariableFont.ttf`) in `assets/fonts/` and declare in `pubspec.yaml`. |
| Dual incompatible typography scales | `lib/main.dart:267-322` (`TextTheme`: `bodyLarge` `16/w400/+0.15`) vs `lib/theme/app_tokens.dart:228-318` (`NkTypography`: `body` `17/w400/-0.3`) | Retire ad-hoc `main.dart` `TextTheme` numbers; generate `ThemeData.textTheme` directly from canonical `NkTokens.typography` (`1,478` numeric `fontSize:` literals / `1,530` total migrated incrementally). |
| `NkRadii` & Squircle contradictions | `03-apple-hig-ui-consistency.md:12` says `NkRadii.card` = `16pt`; `app_tokens.dart:118` sets `cardVal = 28.0`; `squircleCardBorder` / `squircleSheetBorder` (`app_tokens.dart:142-157`) return `RoundedRectangleBorder`! | Standardize: `rCardCompact = 16`, `rCard = 24`, `rSheet = 28`, `rDialog = 28`; fix `squircleCardBorder` & `squircleSheetBorder` to return `ContinuousSquircleBorder`; update `.agents/rules/03-apple-hig-ui-consistency.md` in Phase 1 (after Plan-Only phase). |
| Spacing & divider indent mismatch | `app_utils.dart:51-59` exports `spacing4..spacing64` (278 refs) alongside `NkSpacing`; `dividerIndent = 56.0` (`app_tokens.dart:68`) vs actual row inset `16 + 32 + 14 = 62.0` | Deprecate `spacing4..spacing64`; use `NkTokens.spacing`; fix `dividerIndent = 62.0` (`screenGutter 16 + iconBox 32 + iconGap 14`). |
| Spring curve split | `app_tokens.dart:196` `Cubic(0.25, 0.9, 0.35, 1.0)` vs `dynamic_header_capsule.dart:23` `Cubic(0.2, 0.9, 0.3, 1.0)` | Consolidate under `NkMotion.surface` vs `NkMotion.capsule` in `NkTokens`. |
| Hardcoded category colors | `lib/utils/category_service.dart:53-108` ignores `light` vs `amoled` contrast | Introduce `NkHabitTone(surfaceTint, borderTint, glyphColor, badgeBg)` resolved via `Palette.name`. |
| Missing responsive system | Only `12` `LayoutBuilder` calls; `note_kar_home.dart:5117-5118` uses `top + 144` / `bottom + 85`; `clock_face.dart:239` hardcodes `106/144` | Introduce `NkBreakpoints` / `NkLayout` (`Compact <600`, `Medium 600..839`, `Expanded >=840`, `readableMaxWidth = 720`, `sheetMaxWidth = 540`). |

### R3.2 Hotspot Migration Queue (Top 10 Drift Files in `lib/`)

Measured across all **207** `.dart` files in `lib/` (`BorderRadius` + `EdgeInsets` + `Color(0x` + `fontSize:`):

1. `lib/dialogs/goals_sheet.dart` — **158** (`R:41 E:55 C:0 F:62`) → Migrate to `NkSheetScaffold`, `NkCard`, `NkHabitTone`, `NkTokens.typography`
2. `lib/widgets/executive_dashboard_widgets.dart` — **148** (`R:43 E:43 C:2 F:60`) → Migrate to `NkCard`, `NkLayout` 2/3-col grid, `.tabular`
3. `lib/screens/welcome_screen.dart` — **142** (`R:38 E:39 C:3 F:62`) → Split into 4 steps + `NkPageScaffold`, `NkButton`
4. `lib/dialogs/manual_entry_dialog.dart` — **98** (`R:24 E:34 C:8 F:32`) → `NkSheetScaffold`, `NkCard`, `NkTokens`
5. `lib/dialogs/settings/life_audit_page.dart` — **96** (`R:25 E:23 C:0 F:48`) → `NkPageScaffold`, `NkCard`, responsive radar labels
6. `lib/dialogs/settings/update_center_page.dart` — **96** (`R:28 E:23 C:5 F:40`) → `NkCard`, semantic status `*Soft` tokens
7. `lib/dialogs/history_dialog.dart` — **89** (`R:18 E:32 C:2 F:37`) → `NkSheetScaffold`, `NkScrollEdgeFade`, `BorderRadius` cell rule
8. `lib/dialogs/projects_sheet.dart` — **88** (`R:23 E:30 C:1 F:34`) → `NkSheetScaffold`, `NkCard`, `NkEmptyState`
9. `lib/widgets/settings_widgets.dart` — **90** (`R:18 E:29 C:1 F:42`) → Thin compatibility delegates to `NkCard`/`NkListTile`/`NkSwitchTile`
10. `lib/widgets/history_calendar_view.dart` — **82** (`R:17 E:36 C:1 F:28`) → `NkLayout`, `NkHabitTone`, `NkTokens`

---

### R4 — Reference Analysis (`BitChord` & `Artefact`) → Original NoteKar Adaptations

#### R4.1 Why `BitChord` & `Artefact` Succeed on Android (Verified Mechanics)
- **`BitChord` (`kushagrasinghx/BitChord`, Jetpack Compose)**: Achieves iOS-grade smoothness on Android via: (1) mathematical cubic-Bezier corner smoothing (`ContinuousCornerShape.kt:37-232`, `GLASS_CORNER_SMOOTHING = 0.607f` with non-colliding `edgeSmoothing`); (2) optical font-weight downshifting and tracking compensation (`Theme.kt:50-178`); (3) strict settings geometry (`SettingsSheet.kt:2536-2543`, `TEXT_INSET = ROW_INSET + ICON_SIZE + ICON_GAP` + `SettingsSubRow` + `SearchableSettingsGroup`); (4) GPU-safe blur & scrim budgeting (`TopFadeBlur.kt:33-144` at `0.33f` scale; `BottomFadeScrim.kt:28-165` 16-stop `EaseInCubic` gradient with zero per-frame scroll blur + `FloatingBarsTapGuard` 8dp touch buffer; `LiquidGlass.kt` 3-tier fallback); and (5) `HeldContextMenu` (`HeldContextMenu.kt:85-180`) in-place lift.
- **`Artefact` (`Chethan616/Artefact`, Jetpack Compose)**: Achieves editorial calm and tablet/accessibility polish via: (1) separating vivid action hues (`Candy`) from `CardTone` Light-pastel / Dark-jewel surface pairs (`ClearTheme.kt:30-169`) plus automatic `highContrast` → solid `cleanAppearance` switch; (2) 3-tier ink discipline (`ink`, `inkSoft`, `inkFaint` restricted to glyphs/handles) and 12sp readable floor (`ClearTheme.kt:240-298`); (3) `ReadableWidth = 720.dp` and `PhoneMaxWidthDp = 600` (`Adaptive.kt:19-38`); (4) Skia performance rule (`Shapes.kt:6-21`: `Continuous` squircles on static/transform layers only, `RoundedRectangle` on rapidly scrolling list items); (5) `scrollEdgeFade` (`Surfaces.kt:340-364`) + `focusRing` (`Surfaces.kt:308-322`); and (6) `Fluid` vs `GlassMotion` separation + `ThrottledHaptics` (`35–90ms` debounce, `Haptics.kt:35-159`).

#### R4.2 Originality Matrix — Translating Principles Without Direct Pattern Reuse

NoteKar is **not** a music player (`BitChord`) and **not** a document desk (`Artefact`); it is an **air-gapped chronometer, session timer, and intentional habit/life-ledger**. Every adaptation below is redesigned for NoteKar's clock canvas, timeline ledger, and habit/settings architecture:

| # | Reference Principle (`BitChord` / `Artefact`) | Why Not Reused Directly | Original NoteKar Chronometer / Habit Adaptation |
|---|---|---|---|
| **1** | `BitChord` `FloatingBarsTapGuard` (8dp buffer) + `BottomFadeScrim` (16-stop `EaseInCubic` gradient) | `BitChord` guards a 3-tab audio mini-player bar; NoteKar has a full-screen tap-to-log chronometer canvas + bottom action capsule. | **`NkBottomBarTapGuard` + 16-stop `NkEdgeScrim`**: A `HitTestBehavior.opaque` `8pt` guard zone above `Toolbar` / `HomeMinimalToolbarCapsule` / `UndoToast` so near-miss thumb taps never trigger accidental `_logEntry()` logs, paired with a 16-stop `EaseInCubic` `pageColor` scrim inside `HistoryDialog`/`SettingsDialog` when blur is off (`AdaptiveEngine().isLowEnd`), preventing 8-bit gradient banding. |
| **2** | `Artefact` `scrollEdgeFade` (`BlendMode.DstIn` on scrollable edges) | `Artefact` uses it inside document folders; NoteKar uses long vertical timelines and 34-page settings sheets inside `AppSheet`. | **`NkScrollEdgeFade`**: Reusable `ShaderMask(BlendMode.dstIn)` wrapper inside `NkSheetScaffold` (`AppSheet`) driven by `ScrollMetricsNotification` (`extentBefore > 0` / `extentAfter > 0`), showing a clean progressive fade on `HistoryDialog`, `GoalsSheet`, and `SettingsDialog` whenever off-screen moments or settings exist. |
| **3** | `Artefact` `CardTone` (Light pastel vs Dark jewel pairs + `ink` / `inkSoft` / `inkFaint`) | `Artefact` styles document deck cards; NoteKar has live full-color session backdrops, `TimelineSessionCard` (`rainbowCards`), and `CheckpointsQuickBar` habit pills. | **`NkHabitTone` (`CategoryTone`)**: Replaces `category_service.dart:53-108` hardcoded hexes with theme-calibrated `(surfaceTint, borderTint, glyphColor, sessionBg, sessionInk)` resolved per `Palette.name` (`light`, `dark`, `amoled`, `eink`, `matrix`) + `highContrast`. Enforces `text3` (`inkFaint`) strictly for chevrons, handles, and placeholders—never body labels. |
| **4** | `BitChord` `SettingsSubRow` + `SearchableSettingsGroup` (`TEXT_INSET = 52dp`) | `BitChord` builds a single audio settings sheet; NoteKar has 34 settings sub-pages with nested horology/privacy toggles and `32pt` icon boxes. | **`NkSubToggleRow` + `NkSearchableCard`**: Dependent toggles (*Highlight Seconds* under *Show Seconds*, *Count on Save* under *Single Mode*, *Lock Delay* under *Privacy Lock*) drop icons/top dividers and couple `4pt` beneath their parent `NkSwitchTile`, while `dividerIndent` aligns pixel-perfectly at `62pt` (`16 + 32 + 14`). When settings search isolates a sub-row, `NkSearchableCard` auto-restores top padding and collapses empty groups. |
| **5** | `Artefact` `Shapes.kt` Skia squircle rule + `Fluid` vs `GlassMotion` + `ThrottledHaptics` | `Artefact` applies motion to document sheets and cards; NoteKar animates a live 1Hz/120Hz chronometer, `DynamicHeaderCapsule`, and high-frequency scrubbers (`SmartTrimSheet`). | **Performance-Aware Squircle Rule + `NkMotion` + `AppHaptics` Throttle**: Use `ContinuousSquircleBorder` on static/transform layers (`NkSheetScaffold`, `DynamicHeaderCapsule`, modal dialogs) and fast circular `BorderRadius` inside scrolling `ListView.builder` cells (`TimelineSessionCard`, `HistoryDialog`). Split `NkMotion.surface` (`Cubic(0.32, 0.72, 0, 1)`, zero overshoot) from `NkMotion.capsule` (overshoot on transform only, never opacity), and add a `40ms` debounce in `AppHaptics` (`app_utils.dart:76`) so rapid habit taps and trim detents never buzz-muddy. |
| **6** | `BitChord` `HeldContextMenu` + `Artefact` `focusRing` | `BitChord` lifts audio tracks; `Artefact` highlights document tiles. NoteKar long-presses timeline moments and habit chips via detached `AppleHigActionSheet`. | **`NkFocusRing` + `NkAnchoredContextOverlay`**: Add a `2pt` `p.accent` focus outline inside `PressableScale` for keyboard/Switch Access navigation, and upgrade long-presses on `TimelineSessionCard`, `TimelineSingleTile`, and `CheckpointsQuickBar` pills to an in-place `1.02x` lifted overlay with contextual horology actions (*Edit Note*, *Trim*, *Merge*, *Repeat Habit*, *Delete*) and soft backdrop dim. |

---

## R5 — Code, Formatting & Project-Management Professionalization Plan

### R5.1 Static Analysis Hardening (`analysis_options.yaml`)

Current `analysis_options.yaml` (`lines 1-36`) sets `strict-inference: false` and `deprecated_member_use: ignore` with zero extra lints beyond `package:flutter_lints/flutter.yaml`. Upgrade in two staged steps (Phase 4):
1. **Stage A (Immediate Safe Rules)**:
   - Enable `strict-inference: true` (after typing inferred dynamic collections).
   - Enable high-signal lints: `directives_ordering`, `prefer_single_quotes`, `unawaited_futures`, `avoid_print`, `sort_child_properties_last`, `use_super_parameters`, `avoid_redundant_argument_values`.
2. **Stage B (Deprecation Paydown)**:
   - Remove global `deprecated_member_use: ignore`; resolve existing deprecations in a single tracked PR (or temporarily scope `// ignore: deprecated_member_use` only to verified cross-version Flutter APIs) so new deprecated API usage fails `--fatal-infos --fatal-warnings`.

### R5.2 Deterministic Design-Hygiene & Structural CI Gate (`scripts/check_design_hygiene.ps1`)

Because `flutter analyze` cannot catch raw `fontSize: 13.5` or `SharedPreferences.getInstance()` sprawl, add a fast (<2s) deterministic PowerShell/Dart regex ratchet script checked in CI (`.github/workflows/ci.yml`) and `scripts/verify.ps1`. Each metric is tracked against **verified `HEAD` baselines** (strictly non-increasing; ratcheted down as Phases 1–3 land):

| Hygiene Guard | `HEAD` Baseline (`lib/`, 207 `.dart` files / 196 non-l10n) | Allowed Scope (Exemptions) | Phase 4 Target |
|---|---|---|---|
| Raw `fontSize:` (`fontSize:\s*\d` literals / total `fontSize:`) | **1,478** literals / **1,530** total | `lib/theme/app_tokens.dart`, `lib/widgets/clock_face.dart` (responsive dial) | **< 50** (zero outside clock/theme) |
| Raw `BorderRadius.circular(` | **876** | `lib/theme/app_tokens.dart` | **< 40** (tokens only) |
| Raw `EdgeInsets.` | **1,220** | `lib/theme/app_tokens.dart` | **< 150** |
| Raw `Color(0x` | **448** occurrences across **393** lines (**134** occurrences / 98 lines in `palette.dart` + **314** occurrences outside `palette.dart`) | `lib/models/palette.dart`, `lib/theme/` | **0** occurrences outside `palette.dart`/`theme/` |
| Legacy `SettingsGroup(` / `HigGroupedCard(` | **133** / **1** (`HigGroupedCard` class/refs: 3) | None after Phase 2 | **0** (all `NkCard`) |
| `NkTokens.` adoption *(increasing metric)* | **35** total occurrences (**34** external usages + `1` `NkTokens._()` in `app_tokens.dart:6`) | Core design-system consumers | Monotonically increasing as Top 10 hotspots migrate |
| `SharedPreferences.getInstance(` | **101** | `lib/main.dart`, bootstrap tests | **<= 2** |
| Raw `'m-'` / `'notekar.'` string pref keys | **596** occurrences across **24** files (**139** unique keys: `460` `'m-` + `136` `'notekar.`) | `lib/constants/pref_keys.dart`, `PrefMigrator` | **0** occurrences outside `PrefKeys`/`PrefMigrator` |
| Silent `catch (_)` blocks | **177** | Documented intentional ignore comments (`// ignore: empty_catches` / benign UI dispose) | **< 20** (zero in storage/crypto/IPC) |

### R5.3 Git Hooks & CI Pipeline Alignment

Currently `scripts/install-git-hook.ps1` (line 30) runs `flutter analyze` **without** `--fatal-infos --fatal-warnings`, while `lefthook.yml` (lines 9, 14), `scripts/verify.ps1` (line 18), and `.github/workflows/ci.yml` (line 96) all enforce `--fatal-infos --fatal-warnings`.
- **Concrete Fix**:
  1. Update `scripts/install-git-hook.ps1` pre-commit hook to run `flutter analyze --fatal-infos --fatal-warnings` + `scripts/check_design_hygiene.ps1` (or have `install-git-hook.ps1` delegate to `lefthook install` as the single hook manager).
  2. Add `pwsh ./scripts/check_design_hygiene.ps1` (or cross-platform Dart hygiene script `dart run tool/check_design_hygiene.dart`) into `.github/workflows/ci.yml` right after `Analyze (dart/flutter)` so Windows and Linux CI enforce identical rules.
  3. Add `-HygieneOnly` and `-Smoke` documentation alignment to `scripts/verify.ps1`.

### R5.4 Project-Management & Documentation Governance

Sync all stale repository docs to `HEAD` (`v8.0.1+26112001`, 76 test suites):
1. **`NOTEKAR_AUDIT.md`**: Update header from `7.5.14-E1+26110801` / `74 Test Suites (559 Tests)` (`lines 5-6, 16`) to `8.0.1+26112001` / `76 Test Suites`, reflect actual theme count (20 accents in `palette.dart:212-299`), and log the `NoteKarHome` decomposition roadmap.
2. **`NOTEKAR_TESTING_PLAN.md`**: Update `74 test suites` (`line 20`) → `76+ test suites`; replace stale hexes (`#F8FAFC`/`#151C2C`/`#121212` at `line 89`) with actual `palette.dart` values (`#F2F2F7`/`#1C1C1E`/`#2C2C2E`/`#141416`); add `home_session_full_color_test.dart` to Tier 3 (`line 67` currently cites `home_screen_test.dart` which does not test full-color home sessions).
3. **`NOTEKAR_PROTECTED_FEATURES.md`**: Update `74 existing test suites (559 tests)` (`line 14`) and `7 accent colors` (`line 99`) → `76 test suites` and `20 accent colors`.
4. **`NOTEKAR_IMPROVEMENT_PLAN.md`**: Updated alongside this plan to replace premature `"Implemented & Verified"` with verified `HEAD` adoption status and cross-links.
5. **Definition of Done (Every Future PR)**:
   - Uses `NkTokens`, `Palette`, `NkCard`/`NkListTile`/`NkSwitchTile`/`NkSheetScaffold` (zero new raw `BorderRadius.circular`, `fontSize:`, or `Color(0x`).
   - Uses `PrefKeys` + `SettingsController` (zero new `SharedPreferences.getInstance()`).
   - Passes `dart format --output=none --set-exit-if-changed lib/ test/`, `flutter analyze --fatal-infos --fatal-warnings`, `check_design_hygiene`, and `flutter test` across Light, Dark, and AMOLED themes.
