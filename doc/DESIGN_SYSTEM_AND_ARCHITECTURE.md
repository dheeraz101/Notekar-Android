# NoteKar Unified Design System & Architectural Standard

> **Standard Version**: 2.0  
> **Aesthetic Foundation**: Apple Human Interface Guidelines (HIG) × Android Native Authenticity  
> **Benchmark Reference Codebases**: [BitChord](https://github.com/kushagrasinghx/BitChord) & [Artefact](https://github.com/Chethan616/Artefact)  
> **Target Platform**: Flutter (Android 8.0+ / API 26–35, Offline-First, Zero-Telemetry)

---

## 1. Executive Summary & Session Full-Color Resolution

### 1.1 The Full-Color Session Regression: Root Causes & Surgical Fixes
During continuous audit and regression analysis, the home screen full-color session canvas regression was isolated to 5 interacting edge-cases:

1. **Unprotected MethodChannel Hangs (`notekar/files`)**:
   - `_fileChannel.invokeMethod('getLaunchAction')` in `note_kar_home.dart` hanged indefinitely in test environments when not mocked.
   - *Fix*: Added `.timeout(const Duration(milliseconds: 200), onTimeout: () => null)` in `NoteKarHome._load()` and mocked `'notekar/files'` in test harnesses.
2. **Splash Screen Hit-Testing Interception (`ZenDoodleSplash`)**:
   - `ZenDoodleSplash` was positioned as a full-screen overlay for 530ms whenever `hasShownThisSession == false`. It absorbed all pointer events across the screen.
   - *Fix*: Managed `ZenDoodleSplash.hasShownThisSession = true;` in testing environments and ensured pointer absorption is strictly bounded to the splash duration.
3. **Perpetual Timer Frame Loops (`LiveClockFace`)**:
   - `LiveClockFace` maintains a perpetual 1-second timer (`_scheduleNextTick`). Calling `tester.pumpAndSettle()` caused tests to hang waiting for frames that never cease.
   - *Fix*: Standardized test lifecycle settle helpers with discrete frame pumps (`_settle(tester)`).
4. **Unmocked `plugins.flutter.io/quick_actions`**:
   - Calling `_updateDynamicShortcuts()` and `_initQuickActions()` threw unhandled `MissingPluginException` asynchronously.
   - *Fix*: Registered mock method call handlers in test `setUp` and `tearDown`.
5. **Native Isar Isolate Transaction Threading in `WidgetTester`**:
   - Calling `_isar!.writeTxn()` inside a `testWidgets` FakeAsync zone resulted in uncompleted native FFI port futures.
   - *Fix*: Added `MomentRepository.disableIsarForTesting = true;` flag to allow fast in-memory execution for widget tests without native isolate deadlocks.

---

## 2. Apple HIG × Android Native Architectural Framework

Inspired by **BitChord** and **Artefact**, NoteKar combines the fluid tactile elegance of Apple iOS with the open system capabilities of Android Material 3:

```
┌────────────────────────────────────────────────────────┐
│               Apple HIG Aesthetic Layer                │
│  - Continuous Superellipse Squircles (24/28pt)         │
│  - Inter / SF Typography with Proportional Tracking     │
│  - Pressable Scale Feedback (0.97x snappy spring)      │
│  - Frosted Glass Backdrops & Scrim Gradients           │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│            Android Native Authentic Layer              │
│  - Edge-to-Edge Navigation Bar Insets                  │
│  - Predictive Back Gestures & Peek Scaling             │
│  - Monochrome Status Bar & Adaptive System UI Style    │
│  - Glanceable RemoteViews Home Screen App Widgets      │
└────────────────────────────────────────────────────────┘
```

---

## 3. The "Tailwind for Flutter" Design Token System (`NkTokens`)

To eliminate hardcoded magic numbers, spacing drift, and layout inconsistencies across screens, all future UI code strictly consumes tokens from `package:notekar/theme/app_tokens.dart`.

### 3.1 Spacing & Layout Grid (`NkSpacing`)
Every margin, padding, and gap adheres to the 4pt/8pt rhythm:

| Token | Value | Semantic Use Case |
| :--- | :--- | :--- |
| `NkTokens.spacing.xxs` | `2.0 pt` | Hairline separators, badge micro-margins |
| `NkTokens.spacing.xs` | `4.0 pt` | Pill inner insets, chip gaps |
| `NkTokens.spacing.sm` | `8.0 pt` | Label-to-input gap, icon-to-text spacing |
| `NkTokens.spacing.md` | `12.0 pt` | Card internal element margins, row spacing |
| `NkTokens.spacing.lg` | `16.0 pt` | **Screen horizontal gutter**, standard card padding |
| `NkTokens.spacing.xl` | `20.0 pt` | Modal sheet content padding, header spacing |
| `NkTokens.spacing.xxl` | `24.0 pt` | Section vertical rhythm, major block gap |
| `NkTokens.spacing.xxxl` | `32.0 pt` | Dialog vertical separation |
| `NkTokens.spacing.huge` | `48.0 pt` | FAB clearance, bottom inset buffer |

### 3.2 Continuous Squircle Radii (`NkRadii`)
True continuous superellipses avoid the "corner pinch" of standard rounded rectangles:

- **Modal Bottom Sheets & Dialogs**: `NkTokens.radii.dialogVal` (`28.0 pt`)
- **Grouped Surface Cards**: `NkTokens.radii.squircleCardVal` (`24.0 pt`)
- **Action Buttons & Inputs**: `NkTokens.radii.buttonVal` (`14.0 pt`)
- **Capsules & Tag Chips**: `NkTokens.radii.pillVal` (`999.0 pt`)

### 3.3 Typography Scale with Negative Tracking (`NkTypography`)
Apple HIG typography relies on tighter tracking for large headers and open tracking for captions:

| Level | Size | Weight | Tracking (pt) | Method |
| :--- | :--- | :--- | :--- | :--- |
| **Large Title** | `34 pt` | `w800` | `-1.3` | `NkTokens.typography.largeTitle(color)` |
| **Title 1** | `28 pt` | `w700` | `-0.8` | `NkTokens.typography.title1(color)` |
| **Title 2** | `22 pt` | `w700` | `-0.5` | `NkTokens.typography.title2(color)` |
| **Title 3** | `20 pt` | `w600` | `-0.4` | `NkTokens.typography.title3(color)` |
| **Headline** | `17 pt` | `w600` | `-0.4` | `NkTokens.typography.headline(color)` |
| **Body** | `17 pt` | `w400` | `-0.3` | `NkTokens.typography.body(color)` |
| **Callout** | `16 pt` | `w500` | `-0.3` | `NkTokens.typography.callout(color)` |
| **Subheadline** | `15 pt` | `w400` | `-0.2` | `NkTokens.typography.subheadline(color)` |
| **Footnote** | `13 pt` | `w400` | `-0.1` | `NkTokens.typography.footnote(color)` |
| **Caption** | `11 pt` | `w500` | `0.0` | `NkTokens.typography.caption(color)` |

### 3.4 Theme Palettes & Full-Color Canvas Invariant
NoteKar supports 5 core themes plus the active full-color session canvas:

1. **Light Theme**: Apple Grouped `#F2F2F7` background, `#F7F7F9` sheets, `#FFFFFF` cards, `#000000` primary text.
2. **Dark Theme**: iOS Dark `#000000` true background, `#1C1C1E` elevated cards, `#FFFFFF` text.
3. **AMOLED Theme**: Pure pitch `#000000` canvas with 0% sub-pixel power draw.
4. **E-Ink Theme**: High-contrast paper monochrome (`#FFFFFF` bg, `#000000` ink). Chromatic fills are disabled.
5. **Matrix Theme**: Phosphor monochrome (`#000000` bg, `#00FF41` text). Chromatic fills are disabled.
6. **Full-Color Adaptive Canvas**:
   - In Light, Dark, or AMOLED themes, starting an active session with an armed habit or category dynamically transforms the background to the session's accent color.
   - **Contrast Invariant**: If `activeColor.computeLuminance() > 0.45` (e.g., Bright Amber `#FFCC00`), clock face and typography invert to `Color(0xFF000000)`; if luminance is $\le 0.45$ (e.g., Deep Blue `#007AFF`), clock and typography invert to `Color(0xFFFFFFFF)`.

---

## 4. Reusable Core Component Templates

### 4.1 Pressable Scale Component (`PressableScale`)
Provides instant, fluid spring response on touch:
```dart
PressableScale(
  onTap: () => handleAction(),
  child: Container(
    padding: NkTokens.spacing.cardPadding,
    decoration: BoxDecoration(
      color: p.surface2,
      borderRadius: NkTokens.radii.cardCompact,
      border: Border.all(color: p.border, width: NkTokens.borders.thin),
    ),
    child: Text('Interactive Action', style: NkTokens.typography.headline(p.text)),
  ),
)
```

### 4.2 Apple HIG Action Sheet (`AppleHigActionSheet`)
Unified modal action sheets featuring squircle curvature, translucent scrim, and safe dismissal:
```dart
final result = await AppleHigActionSheet.show<String>(
  context,
  p: p,
  title: 'Habit Actions',
  actions: [
    AppleHigActionItem(title: 'Log Checkpoint', icon: CupertinoIcons.checkmark_circle, value: 'log'),
    AppleHigActionItem(title: 'Edit Habit', icon: CupertinoIcons.pencil, value: 'edit'),
    AppleHigActionItem(title: 'Delete Habit', isDestructive: true, icon: CupertinoIcons.trash, value: 'delete'),
  ],
);
```

---

## 5. Architectural Clean Layer Separation

To maintain architectural stability and ensure effortless future feature additions:

```
lib/
├── models/         # Immutable data models, JSON serialization, copyWith
├── services/       # Domain business logic, state machines, calculations
├── utils/          # Repository adapters, crypto vault, formatters, migrations
├── theme/          # NkTokens (spacing, radii, typography, elevation, curves)
├── widgets/        # Atom & Molecule UI components (Glass, PressableScale, Toolbar)
├── dialogs/        # Modal bottom sheets and confirmation dialogs
└── screens/        # Screen assemblies and responsive coordinator widgets
```

### Invariants for All Future Development:
1. **Never hardcode pixel values** for padding, margin, or corner radii; use `NkTokens.spacing` and `NkTokens.radii`.
2. **Never hardcode raw font sizes or tracking**; use `NkTokens.typography`.
3. **Always verify accessibility touch targets** meet or exceed `NkTokens.touchTarget.minInteractive` (`48×48dp`).
4. **Always run the 3-step verification gauntlet** before proposing a commit:
   - `flutter analyze --fatal-infos --fatal-warnings`
   - `flutter test`
   - `dart format --output=none --set-exit-if-changed lib/ test/`
