# Changelog

All notable changes to the NoteKar Android application are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [8.0.2] - 2026-12-07 (versionCode 26BR1207) [BR]

### What's New
- IOS 27 design system, Capture Alive, ocean accents, and Android hardening
- Add export preflight summary, last-export timestamp, and polish settings copy
- Unify Canonical Find model with diacritics folding, opt-in history, and parity tests
- Consolidate NkTypo/NkMotion, align NkRadii & NkLayout, wire ThemeData & Palette tokens
- Gate outbound HTTP behind NetworkGate opt-in
- Squircle surfaces, Glass ShapeBorder, and AppSheet 48dp header polish
- Wire default peek sheet and anchored context menu on TimelineSessionCard
- Wire session haptics/sound and forgotten timer sheet
- Add NkEmptyState widget with CustomPainter illustrations and tests
- Add NkCommunityTouches with ASCII day timeline, streak milestones, and midnight oil helper
- Add CategoryTemplatePack and 5 community-shaped starter packs
- Add OnboardingCoordinator 3-card flow and widget tests
- Add sessionTime prior weighting and rejectPrediction feedback
- Add SessionMergeAdvisor and unit tests
- Add on-device NkAnomalyDetector and unit tests
- Add NkLiveNotificationHelper for API 36+ Live Updates
- Add NkBubblePhysics edge-snap helper
- Add NativeBridge typed MethodChannel facade and unit tests
- Add DaySummaryStrip, ForgottenTimerSheet, and widget tests
- Add 7-category SettingsIA model and unit tests
- Add PredictiveBackPageTransitionsBuilder and bouncing Android scroll physics
- Add NkAnchoredContextMenu and NkMenuItem with widget tests
- Add NkPeekSheet and showNkPeekSheet with widget tests
- Add NkSoundService and com.notekar.notekar/sound channel
- Add NkIcons semantic icon registry and unit tests
- Add NkHaptics service and native Android haptics channel
- Add PrefService singleton wrapper and idempotent PrefMigrator
- Add NkTypo/NkMotion in nk_tokens.dart and fix squircle borders

### Improvements
- Cap glass/top-fade blur to 12.0 with opaque fallbacks and route haptics through NkHaptics
- Security(vault): harden PBKDF2 bounds, validate salt/nonce/tag lengths, add KATs
- Security(android): harden backup rules, splash icon, shortcuts, profile manifest, and update_service fail-closed
- Polish(home): add toolbar semantics, vector goal icon, darker sheet barrier, and deduplicate empty-home hint
- Polish(timeline): add 3.5pt category accent bar and remove duplicate goal duration
- Polish: fix 1 log grammar, widen matrix habit labels, add ShaderMask fade on filter chips
- Polish(ui): responsive home layout offsets and 48dp dialog header targets
- Align legacy wrappers with NkTokens and design system
- Ui(tokens): align NkTypo, NkSpacing, and design system primitives with NkTokens
- Wire NkBubblePhysics.computeEdgeSnapX and NkLiveNotificationHelper.buildSessionNotification in FloatingTimerService

### Bug Fixes
- Wrap _AccentColorExperience in SingleChildScrollView to prevent RenderFlex overflow
- Standardize dirty-only dismiss guard, predictive back, and 5+5 media cap
- Wave 2 core primitives polish
- Use RECEIVER_NOT_EXPORTED for dynamic UnlockReceiver
- Use safe-let for pendingSingleTap in FloatingTimerService
- Harden FloatingTimerService, reflection channel, and monthly alarm clamping
- Use PendingIntent for TileService API 34+ and guard QuickNoteActivity MediaRecorder
- Harden note_dialog, note_preview_sheet, and manual_entry_dialog
- Respect PopScope, guard mounted, fix search sheet overflow & date bounds
- Calibrate palette contrast, dispose notifiers/controller, add mounted guards
- Reset _writeQueue when Zone changes across FakeAsync tests
- V2 S-box/AAD + v1 fallback, quote-aware CSV & toLocal, halfOpen cooldown
- Lock MomentRepository init/caches and UniversalIntervalLedger overnight/overlap handling
- Serialize mutations, preserve corrupt JSON, wire onSaveMoment
- Use 16dp rounded corners in notekar_widget_background.xml
- Restore full-color canvas on habit selection & establish unified Apple HIG design system

## [8.0.1] - 2026-11-20 (versionCode 26BR1120) [BR]

### What's New
- **Routine / Habits Quick Filter (`USR-01`)**: 1-tap `'Routine'` filter pill directly on the primary horizontal filter bar in History dialog (`HistoryDialog`), isolating habit checkpoints instantly with full localization support.
- **Natural Forward-Time Scheduling (`USR-05`)**: Live session habit duration adjustments now naturally anchor the session start time and advance the end time forward (`_startPoint.add(duration)`), aligning with intuitive human expectations. Dynamic boundary guards eliminate Cupertino date picker assertion crashes.
- **Custom Habit Duration with iOS Time Picker (`USR-06`)**: Dedicated `+` custom duration pill at the end of the habit duration row, presenting an authentic Apple HIG bottom sheet with `CupertinoTimerPicker` for custom hours and minutes.
- **Quick 5m & 10m Habit Micro-Durations (`USR-08`)**: Integrated instant `5m` and `10m` quick duration chips at the beginning of the habit sheet duration row (`[5, 10, 15, 30, 45, 60, 90, 120]`).
- **Apple HIG Accessible Single Timestamp Button (`USR-07`)**: Elevated "Log as single timestamp" into a prominent, high-contrast `OutlinedButton.icon` with 48dp touch slop (`NkTouchTarget.minInteractive`) and `Icons.radio_button_checked_rounded`.
- **High-Density Asset Optimization (~4.8MB Direct Reduction) (`PERF-01`)**: Downsampled and optimized 8 uncompressed preset avatar JPEG images (reducing size from 4.44 MB to 237 KB, a 94.7% reduction) and the Diwali notice banner (reduced from 730 KB to 139 KB, an 81.0% reduction), cutting ~4.8 MB directly from the application package with zero decode stutter.
- **Resilient Multi-Hop In-App Updater (`USR-02`)**: Enhanced `UpdateService.downloadApk` with 10-hop redirect following for GitHub AWS S3 asset delivery, paired with multi-manifest checksum verification and ZIP binary magic-byte fallback validation.
- **Dual-Key Theme & Accent Persistence (`USR-03`)**: Implemented dual-key persistence (`m-theme`/`theme`, `m-accent-color`/`accent_color`, `m-high-contrast`/`high_contrast`) ensuring visual settings persist across updates, with synchronous live propagation across all open sheets and screens without restart.
- **Light Theme High-Contrast Specular Borders & Visibility (`USR-04`)**: Applied Apple HIG `#D1D1D6` border tokens and deep graphite `#1C1C1E` icon/text contrast across toolbar navigation capsules, glass components, and top pill toasts. Synchronized system status bar brightness to `!p.isDark` so top notifications and navigation controls never wash out on light canvases.

### Improvements & Bug Fixes
- **Apple HIG Sheet Curvature & Grab Handles**: Standardized custom habit duration and time picker bottom sheets on authentic 28pt continuous squircle curvature (`NkRadii.squircleSheet`) and iOS top grab handles.
- **Cupertino Time Picker Assertion Hardening**: Dynamically bounded `effectiveMin` and `effectiveMax` in `_pickTime` based on session anchor dates, eliminating assertion failures on extended sessions (> 60m).
- **In-App Updater Checksum Fallbacks**: Added fallback verification to `version.json` and local APK binary structure (`PK\x03\x04` header check) when GitHub releases omit `sha256.txt`.
- **Top Toast Visibility**: Ensured `showIosPillToast` renders deep graphite text and dark icons in light mode with subtle neutral depth shadows.
- **System Status Bar Brightness Synchronization**: Aligned `statusBarIconBrightness` and `statusBarBrightness` to strictly track theme luminance across home lifecycle resets and session state changes.
- Passed 605/605 automated tests across all 73+ repository test suites with 0 static analysis warnings.

## [8.0.0] - 2026-11-15 (versionCode 26SR1115) [Stable]

### What's New
- **On-Device Offline Auto-Categorization Engine (`MAJ-01`)**: 100% air-gapped Naive Bayes classifier trained exclusively on local notes. Features Unicode-aware tokenization (`\p{L}`, `\p{M}`, `\p{N}`) preserving diacritics and matras across English, French, German, Spanish, Hindi/Devanagari, and CJK text without sending a single byte to external servers. Manual tags and hashtags always take precedence.
- **Universal Interval Ledger Boundary Healing (`MAJ-02`)**: Mathematical reconciliation of overlapping sessions ($Start_B < End_A$) in `UniversalIntervalLedger`, eliminating impossible chronological collisions and filtering zero-duration collapsed intervals without mutating raw timestamp moments.
- **Multi-Category Target Allocations (`MAJ-03`)**: Define composite focus targets spanning multiple categories simultaneously in Goals & Targets. Category editing in `CreateOrEditGoalView` preserves multi-category selection without data loss.
- **Habit Checkpoint Custom Frequencies & DST Immunity (`MAJ-14`)**: Choose specific active days of week (`1..7`) for routine habits. Day progression calculations use calendar-exact `DateTime(year, month, day - 1)`, eliminating Daylight Savings Time clock drift. Deserialization hardened against dynamic numbers.
- **Rune-Safe Full-Text Search with Fuzzy Matching (`MAJ-11`)**: Levenshtein distance 1 comparison comparing Unicode `Runes`, preventing surrogate-pair corruption when searching text containing non-BMP characters and emojis.
- **Sovereign Vault Cryptographic Hardening (`SEC-01` & `SEC-05`)**: Elevated key derivation to 200,000 PBKDF2-HMAC-SHA256 iterations for new sovereign `.notekar-vault` backups with backward-compatible 100k decryption. Enforced sandbox boundary path validation preventing `../` traversal in imported archives.
- **Apple HIG Design & 28pt Card Geometry Unification (`MIC-01`–`MIC-06`)**: Restored uniform 28pt rounded card radii (`NkTokens.radii.card = 28pt`) across all `SettingsGroup` containers and habit dashboard cards, eliminating Flutter `ContinuousRectangleBorder` squarish corner artifacts. Enforced 56.0pt inset dividers, 52pt button heights, OpenType tabular figures on live chronometers, and expanded all compact tap targets to meet or exceed the 48×48dp accessibility standard (`NkTouchTarget.minInteractive`).
- **Robust Intra-Dialog Scroll Memory & Dismissal Reset**: Specialized `_SettingsScrollController` and `_SettingsScrollPosition` providing synchronous dual-store restoration across in-dialog navigation tiers (e.g., Updates & Notices → What's New → Back) while cleanly resetting to top (`0.0`) on full dialog dismissal.
- **Android 15 Platform Authenticity & Hardening (`SEC-14`, `SEC-22`, `SEC-28`)**: Native C library 16KB memory page alignment verification, runtime exact alarm guards (`canScheduleExactAlarms()`), and internal broadcast receiver protection (`RECEIVER_NOT_EXPORTED`).
- **Midnight Background Maintenance & Compaction (`SEC-09` & `MAJ-16`)**: Integrated automated 30-day trash purging and Isar database compaction into background `Workmanager` midnight worker (`requiresBatteryNotLow: true`).

### Improvements & Bug Fixes
- **Dark Mode Session Surface Integrity**: Prevented active session colors from inverting Dark and AMOLED surfaces to white or canvas to neon blocks. Active session colors now modulate the interactive `accent` token cleanly.
- **System Status Bar Visibility**: Ensured status bar icon brightness strictly tracks the true theme canvas, preventing icons from turning black and invisible on dark session backdrops.
- **Streamlined 2-Way Session Controls**: Suppressed persistent bottom undo/stop toast during active 2-way live sessions. Transient moment save and session end toasts continue to auto-dismiss cleanly after 4.5 seconds.
- **Centered Stop Pill When Habits Disabled**: Rendered an accessible centered Stop pill with 48×48dp minimum touch slop (`NkTouchTarget.minInteractive`) directly below the intentional capsule when habits are disabled in settings.
- **Strongly-Typed Preferences Contract (`PrefKeys`)**: Centralized local storage keys into `lib/constants/pref_keys.dart` with compile-time checks and backward-compatibility fallbacks.
- **POSIX Developer Tooling**: Provided `scripts/verify.sh` and `scripts/test-all.sh` bash mirrors for macOS and Linux developers and CI environments.
- **Security & Contributing Standards**: Documented mandatory local verification quality gates in `CONTRIBUTING.md` and formal air-gap and cryptographic audit procedures in `SECURITY.md`.
- **Bottom Navigation Contrast Restoration**: Calculated background luminance (`p.bg.computeLuminance() < 0.45`) in navigation capsule decorations and action buttons, guaranteeing >= 4.5:1 WCAG contrast on active colored session backdrops.
- **Habit Checkpoints Theme Isolation**: Decoupled Checkpoints Insights dashboard canvas from active habit session palette, eliminating color bleed onto insights cards and calendar matrices.
- **Apple iOS Top Pill Toast Integration**: Converted habit checkpoint logging and live session commencement notifications from bottom snackbars to floating top pill toasts (`showIosPillToast`).
- **Routine Target Completion Alert**: Added completion chime (`AppSound.click()`), tactile haptic alert (`HapticFeedback.heavyImpact()`), and iOS top notification when a routine countdown reaches 00:00.
- **Official Bulletins Image Post Dismissal**: Added 1-tap "Cancel" dismissal action with Cupertino xmark icon on image bulletin posts, permanently dismissing them from the active bulletins list via `NoticeService.dismissNotice()`.
- **Apple HIG Minimalist Text Refinements**: Streamlined copy across Accent Color Sanctuary, App Icons dock header, Data Safety privacy nutrition labels, App Philosophy, and Upcoming Features.
- **Personal Profile Customizations**: Added personal customization controls including Personal Intent Mantra, Core Focus Domain horizontal selector, and Share Mantra on Profile Card toggle with overflow-safe layout.
- **Official Bulletins & Changelog Redesign**: Removed redundant zero-tracking guarantee box from bulletins, streamlined What's New with clean, focused cards, and provided a direct "View Previous Versions" action tile on Changelog.
- **Time-Awareness & Concurrency Segmented Control**: Upgraded logging concurrency configuration to an Apple HIG Cupertino sliding segmented control (`[ Auto-Pause | Parallel ]`).
- **Settings Dark Theme Search Bar Artifact Fix**: Eliminated the rectangular container clipping artifact behind the search pill in Dark theme (`#0B0F19`).
- **Guide & Help Content Deduplication**: Deduplicated redundant content between Guide and FAQ with Apple HIG squircle icon badges and Cupertino accordions.
- **Clean iOS Surface Aesthetics**: Removed neon `BoxShadow` color glow halos across header capsule dots, search chips, and timeline cards in favor of Apple HIG subtle neutral depth shadows.
- **Centralized Text Copy Catalog (`lib/l10n/app_strings.dart`)**: Consolidated canonical UI strings, action labels, and system guidance into a centralized repository for streamlined copy edits and localization readiness.
- Passed 589/589 automated tests across 75 test suites with 0 static analysis warnings.

## [7.5.15] - 2026-11-10 (versionCode 26BR1110) [Beta]

### What's New
- **On-Device Offline Auto-Categorization Engine (`MAJ-01`)**: 100% air-gapped Naive Bayes classifier trained exclusively on local notes. Features Unicode-aware tokenization (`\p{L}`, `\p{M}`, `\p{N}`) preserving diacritics and matras across English, French, German, Spanish, Hindi/Devanagari, and CJK text. Manual tags and hashtags always take precedence.
- **Universal Interval Ledger Boundary Healing (`MAJ-02`)**: Mathematical reconciliation of overlapping sessions ($Start_B < End_A$) in `UniversalIntervalLedger`, eliminating impossible chronological overlaps and filtering zero-duration collapsed intervals without mutating raw timestamp moments.
- **Multi-Category Target Allocations (`MAJ-03`)**: Define composite focus targets spanning multiple categories simultaneously in Goals & Targets. Category editing in `CreateOrEditGoalView` preserves multi-category selection without data loss.
- **Habit Checkpoint Custom Frequencies & DST Immunity (`MAJ-14`)**: Choose specific active days of week (`1..7`) for routine habits. Day progression calculations use calendar-exact `DateTime(year, month, day - 1)`, eliminating Daylight Savings Time clock drift. Deserialization hardened against dynamic numbers.
- **Rune-Safe Full-Text Search with Fuzzy Tolerance (`MAJ-11`)**: Levenshtein distance 1 comparison comparing Unicode `Runes` preventing surrogate-pair corruption when searching text containing non-BMP Unicode runes and emojis.
- **Sovereign Vault Cryptographic Hardening (`SEC-01` & `SEC-05`)**: Elevated key derivation to 200,000 PBKDF2-HMAC-SHA256 iterations for new sovereign `.notekar-vault` backups with backward-compatible 100k iteration decryption. Added sandbox boundary path validation preventing `../` traversal in imported archives.
- **Apple HIG Design & Squircle Token Unification (`MIC-01`–`MIC-06`)**: Standardized `SettingsGroup` on continuous superellipse squircles (`ContinuousSquircleBorder`), enforced 56.0pt inset dividers, 52pt button heights, OpenType tabular figures on all live session chronometers, and expanded all compact tap targets to meet or exceed the 48×48dp accessibility standard (`NkTouchTarget.minInteractive`).
- **Android 15 Platform Authenticity & Hardening (`SEC-14`, `SEC-22`, `SEC-28`)**: Native C library 16KB memory page alignment verification, runtime exact alarm guards (`canScheduleExactAlarms()`), and internal broadcast receiver protection (`RECEIVER_NOT_EXPORTED`).
- **Midnight Background Maintenance & Compaction (`SEC-09` & `MAJ-16`)**: Integrated automated 30-day trash purging and Isar database compaction into background `Workmanager` midnight worker (`requiresBatteryNotLow: true`).

### Improvements & Bug Fixes
- **Dark Mode Session Surface Integrity**: Prevented active session colors from inverting Dark and AMOLED surfaces to white or canvas to neon blocks. Active session colors now modulate the interactive `accent` token cleanly.
- **System Status Bar Visibility**: Ensured status bar icon brightness strictly tracks the true theme canvas, preventing icons from turning black and invisible on dark session backdrops.
- **Streamlined 2-Way Session Controls**: Suppressed persistent bottom undo/stop toast during active 2-way live sessions. Transient moment save and session end toasts continue to auto-dismiss cleanly after 4.5 seconds.
- **Centered Stop Pill When Habits Disabled**: Rendered an accessible centered Stop pill with 48×48dp minimum touch slop (`NkTouchTarget.minInteractive`) directly below the intentional capsule when habits are disabled in settings.
- **Strongly-Typed Preferences Contract (`PrefKeys`)**: Centralized local storage keys into `lib/constants/pref_keys.dart` with compile-time checks and backward-compatibility fallbacks.
- **POSIX Developer Tooling**: Provided `scripts/verify.sh` and `scripts/test-all.sh` bash mirrors for macOS and Linux developers and CI environments.
- **Security & Contributing Standards**: Documented mandatory local verification quality gates in `CONTRIBUTING.md` and formal air-gap and cryptographic audit procedures in `SECURITY.md`.
- **Bottom Navigation Contrast Restoration**: Calculated background luminance (`p.bg.computeLuminance() < 0.45`) in navigation capsule decorations and action buttons, guaranteeing >= 4.5:1 WCAG contrast on active colored session backdrops.
- **Habit Checkpoints Theme Isolation**: Decoupled Checkpoints Insights dashboard canvas from active habit session palette, eliminating color bleed onto insights cards and calendar matrices.
- **Apple iOS Top Pill Toast Integration**: Converted habit checkpoint logging and live session commencement notifications from bottom snackbars to floating top pill toasts (`showIosPillToast`).
- **Routine Target Completion Alert**: Added completion chime (`AppSound.click()`), tactile haptic alert (`HapticFeedback.heavyImpact()`), and iOS top notification when a routine countdown reaches 00:00.
- **Official Bulletins Image Post Dismissal**: Added 1-tap "Cancel" dismissal action with Cupertino xmark icon on image bulletin posts, permanently dismissing them from the active bulletins list via `NoticeService.dismissNotice()`.
- **Apple HIG Card Geometry Unification**: Restored uniform 28pt rounded card radii across all `SettingsGroup` containers and habit dashboard cards, eliminating the Flutter `ContinuousRectangleBorder` squarish corner artifact.
- **Apple HIG Minimalist Text Refinements**: Streamlined copy across Accent Color Sanctuary, App Icons dock header, Data Safety privacy nutrition labels, App Philosophy, and Upcoming Features.
- **Personal Profile Customizations**: Added personal customization controls including Personal Intent Mantra, Core Focus Domain horizontal selector, and Share Mantra on Profile Card toggle.
- **Official Bulletins & Changelog Redesign**: Removed redundant zero-tracking guarantee box from bulletins, streamlined What's New with clean, focused cards, and provided a direct "View Previous Versions" action tile on Changelog.
- **Time-Awareness & Concurrency Segmented Control**: Upgraded logging concurrency configuration to an Apple HIG Cupertino sliding segmented control (`[ Auto-Pause | Parallel ]`).
- **Settings Dark Theme Search Bar Artifact Fix**: Eliminated the rectangular container clipping artifact in Dark theme (`#0B0F19`).
- **Settings & History Dialog Scroll Reset**: Dialog scroll offsets now automatically reset to top (`0.0`) upon dismissal or closing.
- **Guide & Help Content Deduplication**: Deduplicated redundant content between Guide and FAQ with Apple HIG squircle icon badges and Cupertino accordions.
- **Clean iOS Surface Aesthetics**: Removed neon `BoxShadow` color glow halos across header capsule dots, search chips, and timeline cards in favor of Apple HIG subtle neutral depth shadows.
- **Centralized Text Copy Catalog (`lib/l10n/app_strings.dart`)**: Consolidated canonical UI strings, action labels, and system guidance into a centralized repository for streamlined copy edits and localization readiness.
- Added tactile selection clicks on mode/category pill toggles and distinct medium impact bursts on timer start/stop (`MIC-07`, `MIC-08`).
- Preserved scroll position per category key during timeline filter switching using `PageStorageKey` (`MIC-22`).
- Enforced bottom `SafeArea` on edge-to-edge transparent navigation bar across all bottom sheets (`MIC-23`).
- Added defensive `isNaN` guards in composite productivity score calculation (`MAJ-08`).
- Filtered collapsed zero-duration intervals in interval ledger collision resolution (`MAJ-02`).
- Added touch slop expansion (48×48dp) to batch trash action button in timeline multi-selection toolbar (`MIC-05`).
- Passed 583/583 automated tests across 75 test suites with 0 static analysis warnings.

## [7.5.14E1] - 2026-11-08 (versionCode 26ER1108)

### What's New
- Wire Diwali 2026 notice feed with bundled fallback and gallery save
- Audit repo cleanup and introduce full-screen Apple HIG Notice image post viewer with gallery save

### Bug Fixes
- Harden byte offset decoding, dynamic mime detection, and bundled fallback cascading

## [7.5.14] - 2026-11-08 (versionCode 26BR1108) [Beta]

### What's New
- **Classic iOS Custom Switch Toggles**: Restored authentic 62×32 custom switch toggle geometry from commit 7.5.11 with 34×28 pill thumb, +10px fluid mechanical stretch, drop shadow, and official Apple HIG '|' and 'O' accessibility indicators.
- **Habit Live Sessions & Reverse Countdown**: Set 15m, 30m, 45m, or custom duration targets and watch the chronometer count down in reverse. Features a prominent Stop control, automatic canvas reset to default on completion, and high-contrast text rendering across all themes.
- **Permanent Session Merging & Mode Switching**: Seamlessly merge individual timestamps into structured IN/OUT focus sessions directly from History. Merged sessions persist permanently in SQLite across sheet reloads, with instant reclassification to Work, Deep Focus, or General Mode without reverting.
- **Hierarchical Settings Navigation & Predictive Back**: Deeply nested settings subpages now remember their lineage. Swiping back or pressing the back arrow returns smoothly to the immediate parent category rather than popping all the way back to root settings.
- **Apple HIG & BitChord Precision Design Language**: Elevated visual harmony with continuous 60.7% squircle smoothing, positive SF Pro micro-typography tracking (+0.05 to +0.2), redesigned full-width Data Safety and App Permissions cards, and sleek minimal Content Rating badges.
- **1-Month Beta Milestone & Gated Experimental Builds**: Beta testers with 30 days of continuous testing receive an Apple HIG milestone notification unlocking cutting-edge Developer Experiments. Testers with God Mode can unlock builds instantly with one tap.
- **Timeline Markdown & Expandable Notes**: Express thoughts with bold, italic, code blocks, blockquotes, and bulleted lists formatted directly on timeline cards. Long notes feature a seamless "Show more / Show less" expansion toggle and debounced audio scrubbers.
- **Hardened Zero-Knowledge Vault (100k PBKDF2 Iterations)**: Vault key derivation upgraded to OWASP-standard 100,000 iterations for bulletproof on-device security. Note drafts auto-save continuously to prevent lost reflections, with dynamic app switcher obfuscation.

### Improvements & Bug Fixes
- **App Lock Switch Protection**: Bound switch alignment and colors strictly to verified controller state, preventing optimistic visual toggle stickiness when canceling PIN/biometric setup.
- **Habit Category Restorations**: Completed checkpoints display in their respective category colors rather than turning blue. Long-pressing the Habits title pill routes directly to Capture settings.
- **Factory Reset Streamlining**: Removed the redundant Zero-Knowledge notice container from all factory reset dialogs.
- **Performance & Vsync**: 120Hz Vsync Ticker parallax tilt smoothing with automatic background suspension for optimal battery endurance.

---

## [7.5.13] - 2026-11-07 (versionCode 26BR1107) [Beta]

### What's New
- **Classic iOS Custom Switch Toggles (Commit 9a166b26)**: Exact 62x32 track, 34x28 white pill thumb, fluid mechanical stretch (+10.0px), and Apple HIG Accessibility markings ('|' and 'O').
- **Hierarchical Settings Back-Navigation**: 3-tier navigation stack ensuring swipe-back and back buttons return to the immediate parent category rather than collapsing to root.
- **Apple HIG & BitChord Precision Architecture**: Continuous squircle tokens with 60.7% corner smoothing, positive SF Pro micro-typography tracking, and lifted pill segmented controls.
- **Routine Habit Checkpoints**: Universal deletion, inline editing, and dynamic custom category authoring with dedicated color palettes and emoji pickers.
- **Timeline Rich Markdown & Expandable Notes**: Formatted inline markdown rendering and 'Show more / Show less' expandable note cards.
- **Zero-Knowledge Vault 100k Hardening**: Upgraded key derivation to OWASP-standard 100,000 PBKDF2 iterations and note composer draft auto-saving.
- **Android 14/15 System Parity**: Predictive Back gesture support across modal sheets and Material You themed adaptive monochrome launcher icons.
- **Universal Ledger & Analytics Performance**: Duration-weighted time-slot bias with cross-midnight interval slicing and GPU heatmap CustomPainter.

### Improvements & Bug Fixes
- Fixed duplicate PopScope invocation on Android system back gestures, ensuring one-tier-at-a-time ascension.
- Hardened predictive edge-swipe touch-slop recognition threshold in PredictiveBackPeek.
- Reconciled controlled switch visual state when parent rejects state change.
- Added modal dismissal before official bulletins sheet navigation actions.
- Debounced audio player drag seeking to 50ms for smooth 120fps playhead tracking.
- Hardware-synced Vsync Ticker parallax tilt smoothing with lifecycle backgrounding pause.
- System overlay permission listener auto-recovering bubble service on resume from Android settings.
- Narrow-viewport RenderFlex overflow guards across display and profile settings pages.

---

## [7.5.12] - 2026-11-01 (versionCode 26BR1101) [BR]

> *Quick Settings Notification Tile, Floating Bubble Dismissal Target, Canvas Habit Creation, Inline Audio & Photo Previews, Sovereign App Permissions & Global Content Rating.*

### What's New
- **Quick Settings Notification Tile (FloatingBubbleTileService)**: Toggle the floating timer bubble on or off directly from Android's system status bar Quick Settings shade without needing to open the app.
- **Interactive Floating Bubble Dismissal (FloatingTimerService)**: Drag the floating bubble to the animated bottom screen '✕' drop-target to dismiss it instantly. Re-summon at any time via the Quick Settings Tile or home screen widget.
- **Custom Canvas Habit Creation (AddEditHabitSheet)**: Dedicated interactive bottom sheet to author custom habits directly on the canvas with emoji selector, custom interval cadences, and deletion confirmation safeguards.
- **Media Symmetry in Note Previews (NotePreviewSheet)**: Play back voice notes directly with the inline TimelineVoicePlayerPill and preview photo moments with TimelineMediaAttachmentCard without leaving the note preview modal.
- **Sovereign App Permissions Dashboard (AppPermissionsSettingsPage)**: Comprehensive live inspection of all 7 device capabilities (Microphone, Camera, Notifications, Overlay, Exact Alarms, Battery Exemption, and Usage Access) with Apple HIG decoupled typography and interactive Enable › / ✓ Granted action pills.
- **Global Content Rating Scorecard (ContentRatingSettingsPage)**: Certified IARC Everyone, ESRB Everyone, PEGI 3, and USK 0 compliance disclosures with a 0/5 mature topics scorecard using Apple soft-tinted squircle glyph badges (softIcon: true).
- **Data Safety Nutrition Card (DataSafetySettingsPage)**: Redesigned Google Play Store Disclosures card featuring 24pt continuous squircle curvature, whisper-thin borders, 20x20 circular checkmark badges, and 100% on-device local Isar encryption.

### Improvements & Polish
- **App Icons Preview Card**: Upgraded top instruction container to continuous 24pt squircles with responsive adaptive Wrap headers withstanding up to 200% system accessibility font scaling.
- **Touch Targets & Edge Insets**: Reinforced Checkpoints bar touch targets to the Apple HIG 44pt minimum and aligned all settings groups to a unified 16pt margin.
- **Pre-Commit Hook & Formatting**: 100% of Dart codebase formatted with dart format, maintaining zero analyzer issues across 422 passing automated tests.

## [7.5.11] - 2026-10-25 (versionCode 26BR1025) [BR]

> *App-Aware Floating Control Pill, Edge Line Handle Docking, Oceanic Fluid Sanctuary, Peer Horizon QR Pass & Camera Scanner.*

### What's New
- **App-Aware Floating Control Pill**: Overlay automatically hides while inside NoteKar and reappears seamlessly when the app is minimized or backgrounded.
- **Slim 5dp Vertical Edge Handle Docking**: Tapping "✕ Hide" docks the pill into a slim 5dp vertical handle touching the screen bezel (32dp touch area) with session-harmonized glow.
- **Tactile Gesture Restoration**: Tap edge line to spring back with overshoot bounce, or swipe inward (>12dp) to drag-out the circular orb with magnetic edge snapping.
- **Living Oceanic Fluid Sanctuary**: Borderless edge-to-edge wave flow transitioning directly from page background into water.
- **Crowned Queen Fish**: Selected accent is crowned Queen Fish at deep waters (1.38x scale) with a dorsal-aligned 3-pointed golden crown.
- **19 Companion Fish**: Varied depths, natural wave propulsion, theme-adaptive abyssal shadows, and 7 fixed-color riverbed rocks.
- **Minimal Sovereign QR Pass**: Redesigned Share Identity Card to present a clean, high-contrast Apple HIG QR pass with zero extraneous chronometer text.
- **Fullscreen Laser Scanner**: Continuous 60fps emerald laser sweep, dynamic reticle, and central success/failure checkmark HUD.
- **Peer Comparison Engine**: Side-by-side life clock benchmarking with single-peer persistence and replace safeguards.

### Improvements & Polish
- **Update Center Layout**: Cryptographic description now occupies full card width below build cache metrics for comfortable reading.
- **App Icons Page**: Added responsive Wrap header layout and launcher instructions, eliminating text clipping on small screens and large text scales.
- **Sandboxed Media Storage**: Captured photos in timeline are persisted to sandboxed app directory, fixing missing thumbnails in history sheet.
- **Resilient Database Healing**: Automated database self-healing checks to detect, recover, and safeguard against data corruption.

### Bug Fixes
- Fixed floating overlay flashing over NoteKar on startup.
- Fixed species counter collision on narrow viewports with ellipsis handling.
- Resolved history sheet photo thumbnail loading issue.
- Fixed `scripts/update-version.ps1` prerelease parsing and universal version string replacement.

---

## [7.5.10E1] - 2026-10-24 (versionCode 26ER1024) [ER]

> *Experimental Architecture, Hospital-Grade ECG Oscilloscope, Apple HIG Optical Previews & Performance Governor.*

### What's New
- **Hospital-Grade ECG Oscilloscope**: Real-time organic heartbeat pulse waveform in Network Monitor that transitions smoothly and flatlines upon disconnection.
- **Apple HIG Miniature Previews & Optical Carousels**: Interactive miniature live cards in Display Settings and touch-centered optical selection carousels for Accent Colors and App Icons with distance-based scaling and peripheral luminance dimming.
- **Universal Title Tap-to-Scroll**: Tap any page, modal, or sheet title anywhere across NoteKar to smoothly glide back to the top with tactile feedback.
- **External Link HTTPS Verification**: Intelligent departure confirmation modal validating HTTPS security certificates and warning on insecure HTTP links.
- **Low-End Adaptive Performance Governor**: Real-time hardware telemetry automatically disables complex canvas waveforms and optical transforms on lower-tier devices.
- **Habit Routine Checkpoints & Session Handover**: Bundle multi-phase daily habits into unified Two-Way chronometer sessions with milestone checkpoint sheets and swipeable note previews.

### Improvements & Polish
- **Network Monitor Ergonomics**: Redesigned stable pill, icon placement, and status copy for improved glanceability.
- **Display Preview Fidelity**: Real-time rendering of typography, contrast, and blur effects inside a miniature live card.
- **Device Health Simplification**: Consolidated device health metrics into a single readable sheet with Apple-style data privacy reassurance.
- **Factory Reset Transparency**: Apple HIG data-sovereignty disclosure affirming zero telemetry collection and irrecoverable deletion.

### Bug Fixes
- Fixed optical carousel center snapping and distance scaling calculations.
- Fixed waveform animation loop consistency and reset state on reconnect.
- Resolved app icon test keys, accessibility overflows, and scroll interactions.

---

## [7.5.10] - 2026-10-14 (versionCode 26BR1014) [BR]

> *Telegram Writing Suite, Headless Silent Share Intake, Sobriety Evolution & Apple HIG Precision.*

### What's New

- **Telegram-Style Writing Suite & Live Markdown Engine**:
    - **Keyboard-Docked Accessory Bar**: Rich formatting toolbar docked directly above the virtual keyboard with selection-aware token wrapping (Bold `**`, Italic `*`, Monospace `` ` ``, Strikethrough `~~`, Quote `>`, Checklist `- [ ]`, Bullet `•`).
    - **Live Writing Telemetry**: Real-time word count, character count, and calculated reading time estimates (<1 min, 2 min read) updating dynamically as you write.
    - **Tactile Undo & Redo Controls**: Single-tap undo and redo controls in the note composer powered by `UndoHistoryController`.
    - **Smart Hashtag Auto-Complete**: Inline `#` hashtag suggestions overlay with on-the-fly `TagService` sync across note dialogs and quick actions.
    - **Formatted Note Previews**: Note preview sheet now renders full Markdown formatting (headings, dividers, bold/italic, checklists, bullets, inline code) while completely stripping raw markup tokens like `***` and preserving multi-line paragraph layout.

- **Headless Silent Share Intake & Sandboxed Media**:
    - **Headless Share Receiver**: Added `ShareReceiverActivity` for background intake of images, web links, and plain text without launching or interrupting the main app window.
    - **Internal Storage Sandboxing**: Shared images are ingested and persisted directly into private internal storage (`notekar_media/images/`) with automatic timestamp logging.
    - **Departure Security Alerts**: External web links in note previews route through a native Apple HIG departure confirmation modal (`ExternalLinkConfirmSheet`) before launching the browser.

- **Sobriety Companion Overhaul & 365-Day Safeguard**:
    - **Apple HIG Home Streak Pill**: Redesigned `HomeSobrietyStreakCard` with a glass capsule surface, dynamic progress fill gradient, flame status emblem, active shield badges, and milestone countdown.
    - **Direct Settings Navigation**: Tap or long-press the home sobriety pill to navigate directly to Sobriety Companion settings with tactile haptic feedback.
    - **Reliable Streak Reset Engine**: Unshielded `#relapse` moments now reliably reset the sobriety streak immediately, with a corresponding instant-reset action on home widgets and quick note chips.
    - **365-Day End-of-Support Card**: Added an Apple HIG reassurance screen that triggers if the app build is over 365 days old, affirming 100% offline sovereignty and offering developer support links.
    - **Diagnostics Easter Egg**: Tapping the build number 7 times in Diagnostics unlocks a Developer Quest dialog leading to the End of Support view.

- **Unified Targets & Goals Engine (Griply Integration)**:
    - **Initiatives & Projects Unified**: Merged standalone project initiatives into the Targets & Goals engine with unified milestone tracking, Apple HIG gesture sheets, and daily reflections.
    - **Pacing & Validation**: Added horizontal scrollable timeframe pills, dynamic daily pacing allocations, and auto-scrolling form validation that highlights missing fields with Apple HIG red outlines.
    - **Session Handover**: Robust goal attribution on live sessions with mid-session target completion alerts.

- **Sensory Chronometer Craft & UI Polish**:
    - **Acoustic Undo Feedback**: Fixed duplicate audio clicks by delegating `UndoToast` directly to `_undoLast()`, ensuring exactly one crisp acoustic sound and haptic pulse on undo.
    - **Persistent Live Session Undo**: Kept the Undo button visible throughout 2-way sessions until explicitly closed or completed.
    - **Official Bulletins Apple Monochrome Theme**: Styled bulletin card headers and action buttons in high-contrast Apple monochrome black & white.
    - **Dedicated Daily Wrap-Up**: Converted the daily wrap-up sheet into a full-screen `DailyWrapupPage` with permanent day-sealing persistence.
    - **Streamlined History Sheet**: Removed the redundant Today's Insights card from the history sheet for a cleaner, distraction-free chronological timeline.

### Bug Fixes & Improvements

- **Instant Camera Widget**: Pointed widget preview to valid drawable resource.
- **Project Startup Deadlock**: Eliminated recursive auto-migration deadlock and offloaded engine initialization from the UI thread.
- **Collapsible Media**: Added independent collapse states for voice notes and photos in timeline and search views.
- **Cupertino Action Sheet**: Restored authentic iOS `CupertinoActionSheet` styling with detached frosted cards and standalone cancel buttons.

## [7.5.9] - 2026-10-11 (versionCode 26BR1011a) [BR]

> *Emergency Hotfix: Data Recovery Bridge, Update Lifecycle Controls & Widget Integrity.*

### What's New

- **Emergency Hive-to-Isar Data Recovery Bridge**:
    - Automated legacy database migration bridge in `MomentRepository.initialize()` that safely scans for legacy Hive boxes (`moments`, `moments_backup`, `trash_moments`), secure AES encryption keys, and auto-rolling snapshot backups.
    - Seamlessly imports all historical moments, active sessions, and soft-deleted trash items into Isar without data loss or corruption on upgrade.
    - Non-destructive migration preserving existing Hive binary boxes alongside Isar for redundant rollback safety.
    - Guaranteed zero-data-loss transition for all users updating from legacy Hive builds.

- **Update Lifecycle Controls & Package Management**:
    - Added "Auto-Download Updates" background switch with SHA-256 integrity verification.
    - Interactive Apple HIG "Update Ready" notification dialog prompting users when an update package is downloaded and ready to install.
    - One-tap direct routing to the Update Center dialog and a 24-hour "Remind Later" snooze mechanism.
    - Added manual "Delete Downloaded Update" button in the Update Center allowing users to delete downloaded APKs directly without installing.
    - Automatic purging of obsolete or mismatched APK files whenever a newer update release is detected.

- **Home Screen Widget & Notification Quick Note Modes Restored**:
    - Fixed Android Kotlin `QuickNoteActivity` and `NoteKarWidgetProvider` mode parsing.
    - Replaced rigid hardcoded two-mode fallback with resilient dynamic parsing of SharedPreferences `custom_modes` (`Set<String>` and JSON string list).
    - Guaranteed `"All"` mode is positioned at index 0 followed by all user-configured custom modes.

- **Smart Mode Reset on App Close**:
    - Added an opt-in toggle in Modes Settings: "Reset to All Mode on App Close".
    - Automatically resets the active category to `"All"` when the app closes and reopens.
    - Strictly guarded by `_sessionStart == null` to ensure running or active recording sessions are never interrupted or reset.

- **Settings Polish & Trash Bin Relocation**:
    - Relocated the Trash Bin permanently into the "Logging Controls" card in Logging Settings directly below "Backup & Export".
    - Added permanent state indicator displaying active item count or "Empty".
    - Fixed title header alignment in `RecentlyDeletedDialog` (`showLargeTitle: false`).
    - Configured Settings search to route Trash Bin queries directly into the Logging Settings page.

## [7.5.8] - 2026-10-11 (versionCode 26BR1011) [BR]

> *Multimodal Life Ledger, Native Isar DB & Apple HIG Precision.*

### What's New

- **Native Isar Storage Engine Evolution**:
    - Complete migration of database engine from Hive to compiled native Isar database (`@collection`, `moment.g.dart`).
    - Lightning-fast indexed queries: O(1) instantaneous ID lookups, typed queries, and binary date slicing replacing linear table scans.
    - Resilient in-memory database fallback ensuring flawless operations across testing, desktop, and CI environments.
    - Background isolate offloading for timeline calculations and Intelligence Hub analytics (`analyzeAsync`), maintaining 120 FPS UI scrolling.

- **Multimodal Life Ledger (Photos, Voice Notes & Lightbox)**:
    - Added Twitter/X style photo attachments (`TimelineMediaAttachmentCard`) directly to moments and sessions.
    - Integrated interactive pinch-to-zoom full-screen lightbox (`PhotoLightboxDialog`) for crystal-clear image previews.
    - Embedded high-fidelity voice notes with native audio recorder/player, interactive waveform scrubbers, and 1.0x / 1.5x / 2.0x playback speed toggles.
    - Sandboxed relative media storage (`MediaStorageService`) with automatic lifecycle file purges and zero data leakage.
    - Added ephemeral in-session photo collapse overrides and dedicated "Media" moment filter in the history calendar view.

- **Targets & Goals Engine Overhaul**:
    - Added Twitter/X style live character countdown ring (0–9 chars) with dynamic state transitions (accent -> amber -> red) for goal titles.
    - Dynamic daily target pacing allocation for Month and Year goals synchronized with total target hours.
    - Mid-session milestone celebrations: triggers instant confetti animation and audio celebrations when a goal target is reached during an active session.
    - Session timespan mode for retroactive goal logging with surplus hours celebration and attribution badges.
    - Redesigned 20dp Apple HIG goal cards with 3-metric statistics grid and pacing histogram.

- **Apple HIG Startup Acceleration & Performance Overhaul**:
    - Re-architected splash screen (`ZenDoodleSplash`) to Apple HIG minimalism with a 350ms duration, smooth cubic ease-out fade, and theme-adaptive canvas.
    - Purged 1.1MB of heavy unused doodle wallpaper assets from the binary bundle.
    - Instant cold boot: `runApp()` mounts immediately without blocking preloads.
    - 98% memory reduction on avatar raster decodes via strict `cacheWidth` and `cacheHeight` constraints.
    - Gated 20px blur shader behind `AdaptiveEngine().supportsBlur` to guarantee buttery-smooth 60–120 FPS on all hardware tiers.
    - Deferred search index building (`SearchIndexService.buildIndex`) to idle microtasks.

- **Personal Profile, 3D Avatars & Holographic Pass**:
    - Introduced 12 curated 3D Angry Birds character portraits (Red, Chuck, Bomb, Stella, Pig, Blues, Terence, Matilda) and 16 Apple emoji presets on vibrant system gradients.
    - Added full-screen interactive photo lightbox when tapping user profile avatars.
    - Support for gapless animated GIF profile avatars.
    - Introduced Apple Wallet-style holographic Memento Mori Pass card export with metallic sheen and one-tap save.
    - Dynamic collapsible settings header animating the user avatar smoothly into the top navigation bar on scroll.
    - Exclusive "Member" badge text pill displayed for users who have unlocked God Mode.

- **History, Timeline & Rest Sovereignty**:
    - Sovereign untracked gap claiming: eliminates false-positive time conflicts and minute-boundary collisions when filling gaps.
    - Fixed interval editing lock for untracked gaps to preserve chronological ledger fidelity.
    - Enforced native Cupertino confirmation dialog on swipe-to-delete actions to prevent accidental data loss.
    - Multi-track interval reconstruction preserving active `isOngoing` session status across multiple moments.
    - Feature parity across History and Calendar views, including live session termination directly from calendar cards.

- **System Diagnostics & Apple HIG Controls**:
    - Redesigned Update Center with iOS-style single-pass progress indicator, stage percentage, and clean copy.
    - Overhauled Device Health Adaptive Performance card with frame-budget gauge, 24-bar hardware frequency visualizer, and authentic Apple HIG copy.
    - Transparent zero-telemetry disclosures and live activity line in Network Monitor.
    - 1:1 aligned tap delay slider width constraints to match indicator tick lines.
    - Beta languages marked with refined yellow underline indicator beneath checkmark.
    - Unified Notification Consistency System with canonical priority channels (`High`, `Default`, `Low`).
    - Static long-press app shortcuts manifest (`shortcuts.xml`) for instant launcher access before Dart initialization.

### Improvements

- **Domain-Driven Settings Architecture**:
    - Streamlined settings hierarchy with native Material and Cupertino icons.
    - Direct root-level toggles for Reduce Motion, Haptics, and 24-Hour Format.
    - Relocated advanced diagnostic tools, circuit breakers, and JSON log exporters into dedicated safeguard hubs.
- **Android System Hardening & IPC**:
    - Unified NotificationConsistencyManager eliminating conflicting channels across Android 8+.
    - Ephemeral intent queue widget IPC eliminating SharedPreferences desynchronization.
    - Daily midnight analytics backup via WorkManager triggered during idle/unmetered states.
    - Comprehensive repository hygiene and streamlined documentation.

### Bug Fixes

- **Ledger & Time Tracking**:
    - Resolved untracked gap false-positive conflict errors and millisecond collisions.
    - Prevented null check crash when terminating live rest sessions.
    - Preserved `isOngoing` session status across multiple sequential in-moments.
    - Fixed live session in-memory update lag and 0m tracking bounds.
- **UI & Interaction**:
    - Fixed pull-to-refresh sliver in Commits page with ClipRect and holding delay to eliminate spinner bleed.
    - Fixed sticky undo toast pill dismissal on home screen.
    - Prevented premature goal completion for all-category bounded targets.
    - Fixed tap delay slider tick mark misalignments.
- **System & Engine**:
    - Resolved Isar desktop core initialization and test directory isolation issues.
    - Resolved isolate unsendable context exceptions during background timeline rendering.
    - Fixed CI runner NDK version pin crash and ensured Linux Isar binaries in automated workflows.

## [7.5.7] - 2026-10-04 (Build tag 26BR1004) [BR]

> *High-Performance Engine, Concurrency & Fault Isolation.*

### What's New

- **Dart 3 Concurrency Engine & Isolate Offloading**:
    - Heavy analytical computations across Life Audit (`LifeAuditService.calculateAsync`) and Executive Dashboard metrics (`DashboardMetricsService.calculateAsync`) are now offloaded to background worker threads via `Isolate.run`.
    - Guarantees buttery-smooth UI scrolling even with tens of thousands of historical moments and notes.
    - Zero-copy data passing across isolate boundaries for maximum battery and memory efficiency.
- **High-Performance Inverted Search Indexer**:
    - Replaced linear O(N) scans with dedicated in-memory inverted token index (`SearchIndexService`), prefix trie for hashtag autocomplete, and fast candidate relevance ranking.
    - Sub-millisecond search across notes, hashtags, and categories with automatic multi-token set intersections.
    - Integrated seamlessly into Note Search and Settings Search with instant query feedback.
- **Storage Engine Evolution & Secondary Indexing**:
    - `MomentRepository` upgraded with in-memory secondary indices (`_momentIdIndex`) for O(1) instantaneous ID lookups.
    - Binary range slicing (`getMomentsBetween`) executes date range filtering in O(log N) without full linear dataset iterations.
    - Full backward compatibility with existing local database storage.
- **Circuit Breaker Fault Isolation & Self-Healing**:
    - Implemented automated 3-strike circuit breaker mechanism (`CircuitBreakerService`) protecting Digital Wellbeing, analytics, and platform channels from cascading exceptions.
    - Added manual trip/reset controls in **Settings → God Mode** and live system status indicators in **Settings → Diagnostics**.
- **Guaranteed OS Daily Maintenance Scheduler**:
    - Android native `AlarmManager` midnight maintenance trigger (`ACTION_DAILY_MAINTENANCE`) in `ReminderReceiver.kt`.
    - Automatically creates rolling daily safety snapshots, purges expired trash (30+ days), and compacts database storage while the user sleeps.
- **Life Audit in History Actions & Scroll Preservation**:
    - Direct router access to Life Audit & Horizon ledger directly from the History action sheet.
    - `PageStorageKey` integration prevents scroll position resets when toggling filters or collapsing sheets.

### Improvements

- **Native State Controller Decoupling**:
    - Decoupled state management from UI trees into `SettingsController` with `InheritedNotifier` for surgical, single-source-of-truth re-renders.
    - Synchronized Kotlin background service pause state with Flutter foreground listeners and SharedPreferences.
- **Apple HIG Design & Geometry Polish**:
    - Unified 28pt continuous squircle radii across all surface cards, sheets, and dialogs.
    - Expanded history cards and standardized Apple Human Interface Guidelines iconography.

### Bug Fixes

- **State & Channel De-sync Fixes**:
    - Fixed overlay toggle persistence across app restarts.
    - Resolved foreground-to-background pause state desynchronization.
    - Resolved layout overflow edge cases in two-way timeline views.


## [7.5.6] - 2026-10-02 (versionCode 26BR1002) [BR]

> *Sovereign Goals, Activity Tags & Sensory Precision.*

### What's New

- **Flagship Apple HIG Goals Engine & Session Attribution**:
    - Redesigned goal cards into full-width cards with category accent borders, enlarged 38x38 tactile hit targets, and live active session pulse with 1-tap stop.
    - Added daily investment pacing indicators and flexible `GoalTimeframe.custom` deadline date picker.
    - Timeline session attribution pills: sessions recorded under active categories display goal badges in the Life Ledger.
    - Enforced strict 9-character crisp goal title limit across creation, storage, and rendering.
    - Dynamic Two-Way mode center pill swipe gesture and bounce animation to switch active goals on the fly.
    - Automatic note composer prompt on `Log OUT` so reflections can be captured seamlessly.
- **Activity Quick-Tags Engine & Tagged Notes**:
    - Introduced 15 research-backed daily human activity tags with native Cupertino glyphs.
    - Dedicated **Settings → Activity Tags** management page.
    - Raw `#hashtags` in note bodies are automatically parsed into elegant Apple HIG glyph pills in timeline view mode.
    - Moved `+ Tag` shortcut to the front of NoteDialog carousel for 1-tap categorization.
- **Motivation Quick-Logging & Widget Previews**:
    - Interactive quick-logging dialog in `QuickNoteActivity` with activity tag chips and note input.
    - Configurable setting in **Settings → Logging** (`notif_log_action`) to toggle between instant popup dialog and silent logging.
    - Upgraded launcher widget picker previews to photorealistic, antialiased assets (`drawable-nodpi`) showing authentic Bebas Neue numerals and progress rings.

### Improvements

- **Distraction-Free Canvas & Launch Polish**:
    - Unified header rhythm card: merged Today's Momentum card and circadian bar into a single minimal card inside `DynamicHeaderCapsule`.
    - Removed redundant floating clock complication from home canvas.
    - Eliminated startup personalization dialog popup for an instant, distraction-free app entry.
    - Eliminated duplicate splash screen on Android 12+ by setting `windowSplashScreenAnimatedIcon` to transparent.
    - Replaced Android `QuickNoteActivity` window theme with `Theme.NoteKar.TranslucentDialog` to eliminate square background clipping on older Android versions.

### Bug Fixes

- **Platform Reliability & AOT Build Optimizations**:
    - Resolved Kotlin runtime exception in `MainActivity.kt` when querying `FlutterSharedPreferences` for notification logging actions.
    - Replaced dynamic `IconData` constructors with compile-time constant `CupertinoIcons` lookup tables in `ActivityTag` and settings, enabling Flutter Ahead-of-Time (AOT) tree-shaking and reducing binary footprint.
    - Fixed single-mode goal session start where the initial tap failed to trigger a session.
    - All 236 automated unit and sensory tests passing with 100% pass rate and zero lints.

## [7.5.5] - 2026-09-27 (versionCode 26BR0927) [BR]

> *Dynamic Momentum, Digital Wellbeing & Data Resilience.*

### What's New

- **Dynamic Momentum Capsule**:
    - Re-architected home screen canvas hierarchy by moving Today's Momentum into the top `DynamicHeaderCapsule`, preserving pure, distraction-free minimalism.
    - Smooth Apple spring expansion reveals live tracked duration, conscious moment count, streak flame, banked grace shields, session recording status, and 1-tap navigation into the Executive Intelligence Hub.
- **Android Digital Wellbeing & Intentionality Reality Delta**:
    - Native offline integration with Android `UsageStatsManager` (`PACKAGE_USAGE_STATS`) using a 100% private, zero-telemetry architecture.
    - Automatic Smart Buckets classification (Productivity, Social, Entertainment, System) using native `ApplicationInfo.category`.
    - Opt-in **Intentionality Reality Delta** dashboard inside Executive Intelligence Hub contrasting intentional focus hours against raw device screen time.
- **Flagship Apple HIG Goals Engine & Sensory Polish**:
    - Rebuilt goals system featuring pacing indicators, Cupertino segmented controls, and 1-tap session launching.
    - WhatsApp-style dark mode doodle wallpaper splash screen with authentic NoteKar center badge and instant dismiss.
    - Acoustic swipe-to-delete sound effect, refined bottom note composer, and independent goals navigation.
    - Implemented 4 strategic retention pillars for lock screen awareness, ambient pulse, and deficit targets.
- **Automated Corrupted-Box Data Safety Net**:
    - Database corruption now creates emergency timestamped local file snapshots before recovery, eliminating silent data loss.
    - Restored Streak Guardian grace-day logic: relapses no longer permanently lock out earned shields; grace days reset cleanly for new streaks.

### Improvements

- **Architectural God-Class Deconstruction**:
    - Modularized monolithic `settings_dialog.dart` and `note_kar_home.dart` into isolated lifecycle delegates (`home_reset_lifecycle.dart`, `home_backup_lifecycle.dart`, `home_sobriety_streak_card.dart`, `home_minimal_toolbar_capsule.dart`).
    - Introduced `NkTokens` design tokens establishing systematic visual hierarchy, typography, radii, and elevation shadows.
- **Platform Security & Broadcast Protection**:
    - Secured exported Android broadcast receivers with signature-level permissions (`android:protectionLevel="signature"`), preventing unauthorized intent spoofing.

### Bug Fixes

- **Analytics Duration & Midnight Boundaries**:
    - Purged fabricated 15-minute durations assigned to single taps; true cross-boundary sessions and gap intervals are faithfully recorded.
    - Fixed 12:00 PM noon time formatting bug in risk radar (previously displayed as "12 AM").
- **Release Verification & Pre-Push Hook**:
    - Bound bulletin `maxVersion` to `appVersion` and installed automated pre-push test hook.
    - All 234 automated unit and widget test suites passing with zero lints and 100% offline privacy.

## [7.5.4] - 2026-09-25 (versionCode 26BR0925) [BR]

> *Personal Identity, Life Horizons & Mindful Continuity.*

### What's New

- **Personal Profile & Identity System**:
    - Introduced a dedicated Personal Profile system with custom avatar personalization, user alias, and real-time state synchronization across Settings and navigation surfaces.
    - Added the **Memento Mori Life Horizon Card**: an interactive visualization displaying elapsed lifespan percentage, total weeks lived, seasons remaining, and target mortality horizons.
    - Dedicated system-grade Cupertino bottom sheet for Date of Birth selection, adhering to modular OS-level picker paradigms.
    - High-fidelity **Shareable Life Horizon Card**: social milestone card formatted with elegant typography, concise metrics, and privacy-first local graphic rendering.
- **Adaptive Startup Mode & "Last Used" Memory**:
    - Added **Last Used** startup mode alongside Single and Two-Way options in Capture Settings.
    - Seamlessly remembers and restores the exact active logging mode from your previous session across cold launches, with full background IPC session protection.
    - Integrated startup mode indexing in Settings Search (with dedicated "Remember Last Mode" quick access) and comprehensive documentation in Help & Guides.
- **Habit Strength Decay & Streak Guardian Rest Neutrality**:
    - Engineered scientifically grounded exponential habit strength decay with a 12-day half-life model ($H(t) = H_0 \cdot 2^{-t / 12}$), accurately reflecting psychological automaticity retention.
    - Introduced vacation and sabbath rest day neutrality in Streak Guardian, preventing punitive streak breaks during planned recovery periods.
- **Universal Migration Engine**:
    - Added dedicated, standalone **Migrate from Other Apps** card in Backup & Export with Apple HIG copy.
    - High-speed offline parsers for Loop Habit Tracker CSV exports and HabitKit JSON archives, featuring automatic category mapping, duplicate deduplication, and dry-run validation.
- **Hardware & Device Health Diagnostics**:
    - Added live hardware telemetry card displaying real-time memory pressure, display refresh rate (e.g. 60Hz / 120Hz ProMotion), device thermal envelope, and battery health state.

### Improvements

- **Visual Optics & Modal Sheet Geometry**:
    - Resolved nested double corner radius visual anomalies across modal sheets and the extended note dialog.
    - Enhanced theme card border contrast with high-visibility hairline strokes across Light, Dark, and AMOLED palettes.
    - Replaced the 24-hour time format switch with a responsive 2-card Cupertino visual segment selector.
- **Avatar Precision & Copy Refinements**:
    - Fixed image clipping in circular avatar frames to eliminate awkward empty corner padding.
    - Shortened and elevated metrics copy across social share cards and mortality horizons to prevent text ellipsis clipping.
    - Unified Help & Guides catalog with instant search answer resolution for all newly introduced capabilities.

### Bug Fixes

- **Profile State & UI Assertions**:
    - Fixed instant avatar preview reactivity, ensuring uploaded avatars reflect immediately across all surfaces without requiring dialog reloads.
    - Added boundary assertion guards for Memento Mori horizon age sliders to prevent invalid range errors.
- **Session Continuity & Storage Resilience**:
    - Resolved edge-case storage crashes and IPC state synchronization during rapid two-way toggle switches.
    - Hardened backup import parser and dry-run validator to recognize and restore `'last-used'` startup configurations.
    - All 215 automated unit and widget test suites passing with zero lints and 100% offline privacy.

## [7.5.3] - 2026-09-23 (versionCode 26BR0923) [BR]

> *Harmonized Dark Surface Hierarchy, Liquid Glass Optics & Swiss Horology Haptics.*

### What's New

- **Apple HIG Dark Theme Harmony & Surface Layering**:
    - Established strict monotonic Apple HIG Gray surface hierarchy: OLED Canvas (`bg` `#000000`) →
      Modal Sheets / Headers (`surface` `#1C1C1E`) → Elevated Cards (`surface2` `#2C2C2E`) →
      Controls / Input Fills (`surface3` `#3A3A3C`) → Hairline Borders (`border` `#48484A`).
    - Harmonized pinned timeline filter header with modal sheet background, eliminating dark-on-dark
      contrast mismatch.
    - Synchronized `Glass` base surface tint with theme palette for physical translucency.
    - Added crisp 0.6px Apple hairline separators to `SettingsGroupCard`, `SettingsSearchBox`, and
      timeline cards, eliminating visual boundary ambiguity.
    - Elevated active segment pills in `SettingsSegmentedControl`, `ManualEntryDialog`, and
      `UrgeSurfingDialog` with luminous fill and ambient shadow.
- **Auto-Collapsing Dynamic Header Capsule**:
    - Smooth 320ms spring physics curve (`spring(stiffness: 300, damping: 28)`) auto-collapsing the
      dynamic header capsule back to its resting 32px pill on clock canvas touch or timeline scroll.
    - Provides a completely distraction-free, 100% immersive clock canvas.
- **Swiss Horology Detent Haptic Feedback**:
    - Integrated subtle micro-tactile crown click (`HapticFeedback.selectionClick()`) when swiping
      between Single and Two-Way logging modes right as the swipe passes the 50% threshold.
    - Simulates the precision tactile resistance of a high-end mechanical timepiece crown clicking
      into place.
- **Smart Timeline Gap "Claim as Rest" Quick-Action**:
    - Empty timeline voids $\ge 15$ minutes now display an inline one-tap "Rest" quick-claim button
      on gap cards.
    - Seamlessly converts unaccounted void intervals into conscious restorative moments with
      optimistic card morphing and instant undo support.
- **Complication Ambient Radial Glow**:
    - Soft, diffused 8% radial ambient glow radiating from behind the active complication pill,
      dynamically matching the chromatic hue of the active category mode.
- **Liquid Glass Optics & BitChord Aesthetics**:
    - Pure Apple HIG Liquid Glass styling with TopFadeBlur gradients and BitChord visual harmony.

### Improvements

- **Manual Entry & Retrospective Session Parity**:
    - Comprehensive support for manual retrospective entry across both Single and Two-Way session
      modes.
    - Inline custom category mode creation with live color picking and immediate state selection.
    - Eliminated yellow underline text decoration artifacts across Cupertino time pickers.
    - Fixed end-button lifecycle state handling during active session transitions.

### Bug Fixes

- **Rendering Pipeline & GPU Hardening**:
    - Hardened Android GPU rendering pipeline, eliminating startup green screen glitches and texture
      allocation races.
- **Surface Contrast & Border Visibility**:
    - Resolved card boundary clipping and dark color overlapping across settings pages, popups, and
      dialogs.
    - High-contrast border alignment across AMOLED, Dark, and Light themes.
- **Session History Reliability**:
    - Hardened state continuity across session switches and timeline date navigation.
    - All 201 automated unit and widget test suites passing with zero lints and 100% offline
      security.

## [7.5.2] - 2026-09-16 (versionCode 26BR0916) [BR]

> *Elegance in every touch: Plus notes, resilient launcher widgets, and distraction-free
timekeeping.*

### What's New

- **Plus Notes & Long-Form Journaling**:
    - Dedicated long-form writing canvas ("Plus Note") with dedicated top-left `Plus` button on the
      note sheet.
    - Zero character lockout on extended notes and thoughts.
    - Historical note editing parity: Fixed note retrieval in timeline session cards (`noteMoment`
      resolution) so existing notes can be viewed and edited without data loss.
- **Customizable Quick Hashtags**:
    - Quick hashtag pills (`#workout`, `#deepwork`, `#meeting`, etc.) can now be customized directly
      via long press on any tag chip in the note sheet.
    - Dynamic persistence and automatic indexing in Search Notes.
- **Pure 12-Hour Distraction-Free Clock**:
    - Clean digits on the home screen clock face without visual clutter from AM/PM labels in 12-hour
      mode.
    - Explicit `AM` and `PM` tags preserved in History timeline cards, interval rows, and Search
      Notes.
    - Polished settings subtitle copy: *"Show time in 24-hour format instead of 12-hour AM/PM across
      timeline and history"*.
- **Crisp Single Tactile Touch**:
    - Unified single-burst haptic clicks across all interactive elements, completely eliminating
      accidental double-burst vibration feedback.

### Improvements

- **Streamlined 5-Page Welcome Onboarding**:
    - Condensed the 15-page welcome sheet into 5 essential, high-impact pages: Welcome, Language,
      Features, Permissions, and Security.
    - Consolidated device permissions into a unified Permissions & System Reliability hub covering
      Notifications, Battery Optimization Exemption, and Direct OTA Updates.
- **Settings Update Center "Rm -rf Cache"**:
    - Renamed the auto-delete installer package toggle to `"Rm -rf Cache"` for clarity.
    - Added full search indexing in Settings search, and updated Guides and Help FAQ sections.

### Bug Fixes

- **Sobriety & Life Audit Home Screen Widgets**:
    - Resolved `android.view.InflateException: Class not allowed to be inflated android.view.View`
      by replacing disallowed `<View>` spacer elements with `<FrameLayout>` in widget layouts.
    - Fixed compact mode evaluation bug (`minWidth in 1..199`) that caused widgets to collapse to
      empty on initial placement.
    - Gracefully handle zero/disabled states: Sobriety displays a clean setup prompt when disabled,
      and Life Audit prompts to log the first moment when daily count is 0.
    - Routed widget body clicks directly to their respective settings pages (`Sobriety Tracker` and
      `Life Audit`).
    - Routed Sobriety widget "RESET STREAK" button to the in-app confirmation screen with shield
      protections rather than blindly logging a moment.
    - Protected widget updates with comprehensive error handling to guarantee launcher stability.

## [7.5.1] - 2026-09-12 (versionCode 26BR0912) [BR]

> *Elegance is when the inside is as beautiful as the outside.* This release brings absolute harmony
> to NoteKar: universal Light, Dark, and AMOLED themes across every sheet and dialog, dedicated Mode
> workspaces, rich Android Home Screen widgets, tactile depleting undo progress, and silky 120Hz
> motion decoupling.

### What's New

- **Universal Light, Dark & AMOLED Harmony**:
    - **Deep Cupertino Parity**: Every popup, Apple-style Cupertino action sheet, alert dialog,
      date/time picker, and text input now dynamically resolves to the user's active theme.
    - **AMOLED True Pitch Black**: Contrast-perfect pure `#000000` dark surfaces with razor-sharp
      borders and zero light bleed.
    - **Adaptive Toast & Notice Pills**: Translucent white surfaces in Light mode, elevated dark
      sheets in Dark mode, and pitch-black tactile capsules in AMOLED mode.

- **Dedicated Modes & Category Workspaces**:
    - **Dedicated Mode Pages**: Selecting any logging mode transitions smoothly into its own
      dedicated settings page with native back chevron and gesture pop.
    - **Ergonomic 15-Character Limit**: Enforces concise, legible mode titles across home pills,
      session cards, and notifications.
    - **Protected Mode Lifecycle**: Safe deletion workflow featuring an Apple-grade destructive
      confirmation dialog relocated to the bottom of individual mode pages.
    - **Persistent Selection**: Active mode stays synchronized across cold boots and app updates
      with
      zero-friction 1-tap logging.

- **Dedicated Android Home Widgets & Dynamic Notification**:
    - **3 Dedicated Home Screen Widgets**: Quick Capture & Active Mode, Sobriety & Habit Companion,
      and Life Audit Conscious Balance meters with native launcher preview drawables.
    - **Dynamic Persistent Notification**: Displays real-time session state (`🟢 IN • <Category>` or
      `⚪ Ready`), elapsed check-in time, and daily moment counts with quick-action toggles.

- **120Hz Fluid Motion & Ergonomic Safety Zone**:
    - **Decoupled Accelerometer Engine**: Motion listeners are isolated strictly to animated
      chronometer glyphs using `RepaintBoundary`, eliminating root rebuilds for stutter-free 120Hz
      scrolling.
    - **Ghost Tap Prevention**: Ergonomic bounding box deadens status bar, top insights, and bottom
      navigation toolbar, preventing accidental touches while maintaining full edge-to-edge reach.
    - **Jitter-Free Navigation**: Seamless transition from History sheet to Search Notes without
      modal barrier stutter or frame drops.

- **80/20 Search Notes & #Hashtag Filters**:
    - **80/20 Content Hero Layout**: 80% dominant note content paired with 20% contextual metadata
      capsules (`SINGLE` vs `2-WAY` mode badges, in/out timestamps, and elapsed duration).
    - **Dynamic #Hashtag Pill Bar**: Automatically parses hashtags from notes into a horizontal
      Apple-grade filter bar for one-tap tag isolation.
    - **Depleting Animated Undo Pill**: 3500ms smooth depleting accent progress bar with instant
      single-tap restoration for edited or added notes.

## [7.5.0] - 2026-09-08 (versionCode 26PR0908a) [PR]

> *NoteKar has revisioned itself.* A sovereign tool does not merely log time; it honors the truth of
> human history. This Priority Update hardens our zero-tracking notice architecture across 7
> languages, calibrates existential boundaries to eliminate phantom void calculations, and unifies
> modal navigation into an unbroken flow.

### What's New

- **Hardened Official Bulletins & Zero-Tracking Notice Architecture**:
    - **7-Language Localization Parity**: App notices, advisories, and system notifications now
      resolve natively in 7 languages (English, Hindi with Devanagari numerals, Spanish, German,
      French, Japanese, Russian).
    - **Hierarchical Priority Categories**: Explicit categorizations for Critical Advisories,
      Security Advisories (with dedicated shield branding), Release Bulletins, and Curated Tips.
    - **Offline-First Tactile Feedback**: Eliminated intrusive blocking dialogs; network offline
      states now trigger an elegant, non-blocking Apple-style iOS pill toast (`showIosPillToast`).
    - **Silent Background Freshness Sync**: Stale bulletins (> 4 hours) sync quietly in the
      background without UI interruption; corrupted local caches automatically self-heal and restore
      defaults.
    - **Context-Aware Smart Actions**: Bulletin action buttons dynamically adapt their title and
      iconography ("View Release", "Open Life Audit", "Go to Settings", "Open History") with strict
      6-second timeout guards.

- **Life Ledger History Calibration**:
    - **Boundary-Anchored Wastage Engine**: Life Audit existential void hours and waking loss
      metrics are strictly bounded to the user's recorded tracking span, completely eliminating
      edge-case phantom void hours on new or variable-history accounts.
    - **Symmetrical Cost of Void Layout**: Equalized dimensions and visual weight for "Waking Days
      Lost" and "Earth Days Lost" subcards with harmonized inner padding.
    - **Collision-Proof Typography**: Refined header spacing and text containers to guarantee clean
      negative space and zero text clipping across all screen sizes.

- **Universal Settings Navigation & Flow Unification**:
    - **Seamless Settings Navigation**: Integrated Official Bulletins directly into the Settings
      category stack with natural back-button routing.
    - **Universal Modal Back Handlers**: Added explicit `onBack` handlers to all modal dialogs,
      secondary inspection sheets, Milestone Peak celebrations, and reset workflows.

- **CI/CD Automation & Security Hardening**:
    - Hardened automated GitHub Actions release workflow with deterministic fallback regex,
      guaranteeing automated VirusTotal anti-malware verification links are permanently injected
      into every published release note.

## [7.4.0] - 2026-09-08 (versionCode 26PR0908) [PR]

> *NoteKar has revisioned itself.* Moving beyond a minimalist clicker, NoteKar elevates into an
> existential compass: accounting for finite human conscious hours, confronting the cost of the
> unaccounted void, and perfecting sensory chronometer craft.

### What's New

- **Life Audit & Time Wastage Engine ("The Cost of the Void")**:
    - Uncompromising daily 24-hour partition
      architecture ($24\text{h} = \text{Sleep} + \text{Logistics} + \text{Conscious Window}$).
    - Multi-horizon existential audit across 6 temporal windows: Today, Weekly (7d), Monthly (30d),
      Half-Quarterly (45d), Half-Yearly (180d), and Planetary Yearly (365d).
    - Visceral mortality metrics: Conscious Waking Days Lost, Earth (24h) Days Lost, and
      intentionality ratios.
    - Interactive partition sliders with soft haptic feedback and dynamic color-coded horizon bars.
    - Day-by-day historical ledger with void intensity badges and Seneca's Stoic reality colophon.
    - Executive Dashboard Life Audit card with auto-scaling `FittedBox` metrics and collision-proof
      headers.

- **Vertically Centered Clock & Authentic Bebas Neue Chronometer**:
    - Home clock is now mathematically and optically centered within the usable viewport between the
      top insights pill and the bottom toolbar, eliminating artificial vertical bias.
    - Replaced artificial matrix transforms with genuine, bundled open-source *Bebas Neue* tall
      typography (100% offline, zero network dependencies).
    - Naturally tall, commanding numerals (144pt scale) with tabular figures for both the home clock
      and active Two-Way session countdown timers.

- **Seamless Two-Way Session Continuity**:
    - Switching between Single mode and Two-Way mode mid-session seamlessly preserves active
      stopwatch timers and elapsed session state without reset or dropped timestamps.

- **WhatsApp-Grade Zero-Lag Note Input**:
    - Overhauled note input mechanics with sentence capitalization, composition truncation handling,
      and isolated character indicator state updates, eliminating typing lag and dialog re-renders.

- **Intelligent Onboarding Architecture & Tour Migration**:
    - Removed Feature Tours from Help & Guides / About settings to maintain an uncluttered surface.
    - Integrated all feature tours into the unified welcome flow for new users.
    - Added standalone unseen card presentation for existing users updating the app, presenting only
      newly introduced features dismissible with a single "Done" tap.

- **Full Multilingual Localization (7 Locales)**:
    - Added complete offline translation dictionaries and dynamic string pattern resolvers across
      English (`en`), Hindi (`hi`), Spanish (`es`), French (`fr`), German (`de`), Japanese (`ja`),
      and Russian (`ru`).
    - Terse, overflow-proof typography across compact cards and Devanagari numerals for Hindi.

## [7.3.3] - 2026-09-06 (versionCode 26BR0906b) [BR]

### What's New

- **True Bed of Red Physical Swipe Geometry (`SwipeableCardBed`)**:
    - Re-engineered swipe-to-delete mechanics across `TimelineSessionCard` and `TimelineSingleTile`
      with a dedicated physical background bed.
    - The solid red ground conforms precisely to the card's 16pt (sessions) and 12pt (singles)
      corner radius, eliminating straight-line gap cutouts during drag gestures.
    - Paired with tactile haptic resistance and the floating Dynamic Island countdown capsule for
      instant 5-second undos.

- **Apple Keynote What's New Redesign**:
    - Standardized all What's New hero keynote cards and major innovation cards to flush settings
      group container widths.
    - Re-proportioned keynote pill badges, release edition labels, and metadata chips to eliminate
      horizontal text overflows across all display scales.
    - Integrated Steve Jobs design colophon celebrating craft, tactile feedback, and sensory
      restraint.

- **Sovereign Bulletins Notice Center & Offline Verification**:
    - Coupled Official Bulletins and Advisories visibility directly to the App Notices master toggle
      in Notification & Updates settings.
    - Introduced a deliberate 1-second Cupertino activity indicator on manual checks paired with
      socket-level DNS verification for immediate offline detection.

### Improvements & Polish

- **Elevated App Philosophy**: Refined the About page philosophy card with clean typographical
  hierarchy, removing redundant subtitles.
- **Minimal Reset Aesthetics**: Replaced verbose warning banners on the Reset Data page with a
  minimal, elegant icon and concise description.
- **Search & Guides Refresh**: Re-indexed settings search keywords and updated in-app help
  documentation to cover new sovereign features.

### Bug Fixes

- Resolved edge-case layout overflows on What's New hero pill badges on compact Android screens.
- Fixed background cutout clipping when dragging connected session interval cards.

## [7.3.2] - 2026-09-06 (versionCode 26BR0906a) [BR]

### What's New

- **Redesigned Compact History Mode (Life Ledger High-Density View)**:
    - Introduced an ultra-dense, distraction-free timeline layout for power users who log extensive
      daily moments.
    - Scaled row margins down to `2.5px`, reduced card padding to `11×8px`, and shrank timeline node
      markers to `6px`, comfortably presenting 2x to 3x more entries on screen without vertical
      scrolling fatigue.
    - **Intelligent Note Footprint**: In compact mode, empty note placeholder boxes are
      automatically
      suppressed to reclaim ~40px per item, while maintaining seamless 1-tap card selection to
      inspect
      or attach notes.
    - Scaled duration connector badges (`9.5pt`) and start/end time markers (`12pt`) with tabular
      numerical figures for perfect vertical scanning alignment.

- **Unified Apple HIG Dialog Architecture (`CupertinoAlertDialog`)**:
    - Re-engineered all multi-choice confirmation dialogs across NoteKar to native iOS
      `CupertinoAlertDialog` presented via `showCupertinoDialog`, matching the Sovereign God Mode
      standard.
    - **Zero Truncation Guarantee**: Action buttons automatically wrap or stack vertically according
      to Apple Human Interface Guidelines, completely eliminating truncated button labels (such as
      *"
      Turn Off & Enable"*, *"Restore All Moments"*, or *"Delete Permanently"*).
    - Standardized across External Navigation alerts, Network Warnings, Trash Bin management, Data
      Backup deletion, Feature Conflicts, System Error reporting, and Day-of-Week schedulers.
    - **External Navigation Security Alert**: Replaced modal bottom sheet with a native Cupertino
      security alert displaying domain verification badges, monospace destination links, and offline
      privacy reassurances.
    - **Network Warning Alert**: Modernized data warning modal with interactive animated circular
      toggles and explicit download size indicators.

### Improvements & Polish

- Refined day section header spacing in `HistoryDialog` when compact history is toggled, matching
  timeline density.
- Enhanced haptic feedback patterns across all confirmation dialogs (`NotekarHaptics.selection`).
- Full automated test suite coverage for compact timeline cards, empty note omission logic, and
  Cupertino alert rendering.

## [7.3.1] - 2026-09-06 (versionCode 26BR0906) [BR]

### What's New

- **Life Ledger Timeline (Redesigned History)**:
    - Reimagined chronological history into a continuous Life Ledger, automatically pairing Two-Way
      `IN` and `OUT` punches into unified interval session cards with emerald start nodes, crimson
      end
      nodes, and hairline connector rails.
    - **1-Tap Inline Live Session Termination**: Active sessions now display a pulsing green `LIVE`
      duration pill alongside an immediate red `End` button to conclude tracking directly inside
      history with zero friction.
    - Sequential `00`-`99` Devanagari and Arabic numbering badges for single moments with optional
      daily reset.
- **Executive Intelligence Hub (Redesigned Dashboard)**:
    - **Grounded Daily Rhythm Chart**: Hourly activity bar charts anchored to a solid bottom
      baseline
      with tabular weekday labels for intuitive circadian habit visualization.
    - **90-Day Activity Heatmap Matrix**: Rolling quarterly activity intensity grid displaying habit
      streaks, milestone badges, and daily density tiers.
    - **Responsive Time-Scope Intelligence**: Dynamic switching between `Today`, `Week`, `Month`,
      and
      `All` with smooth animated chart updates and time-of-day circadian bias calculations.
- **Precision Apple HIG Calendar Picker (`MomentCalendarDialog`)**:
    - Re-engineered day cells using stacked coordinate geometry, permanently locking day number
      baselines so dates with event activity dots never shift or jitter upward.
    - Direct 1-tap presentation from the history calendar chip with fluid scale and fade
      transitions.
- **Interactive Feature Tours & Help Guides**:
    - Added dedicated standalone welcome tour pages for both the Life Ledger Timeline and Executive
      Intelligence Hub with realistic interactive mockups.
    - Added Interactive Feature Tours section to Help & Guides settings with direct tour launching.
    - Deep keyword indexing across Settings Search with direct navigation routes.

### Improvements & Polish

- **Dashboard Hero Activity Card**: Re-aligned pace and trend badges beneath total moments to ensure
  lengthy metrics (e.g., *"Active tracking (10001 logs)"*, *"+50% vs last week"*) display completely
  without horizontal clipping.
- **Global Session Pairing**: Re-architected `buildTimelineDaySections` to pair sessions globally
  across the entire database before date grouping, flawlessly handling sessions spanning across
  midnight.

### Bug Fixes

- Fixed calendar icon chip in History to immediately launch `MomentCalendarDialog` on first tap
  instead of defaulting to an empty date filter.
- Resolved edge cases where ending a live session in an older date section could decouple subsequent
  session boundaries.

## [7.3.0] - 2026-08-30 (versionCode 26PR0830) [PR]

### What's New

- **Sovereign God Mode Suite**:
    - Secret VIP credential authorization unlocking sovereign theme palettes (*God Mode Pink*,
      *Cyber
      Void*), Chrono Focus tactile challenge, and a 2D physics gravity sandbox.
    - Undeletable Sovereign History moment card and exclusive VIP gold profile badge.
    - Native iOS-style revocation dialog allowing users to safely relock secret perks and clean
      history anytime.
- **Apple HIG Dynamic Island Pill Toasts**:
    - Modernized feedback notifications into fluid, top-floating capsule pill banners with frosted
      translucency, high-contrast glyphs, and contextual tactile haptics.
- **Zero-Wake Offline Battery Architecture**:
    - Converted routine reminder alarms to Doze-compliant non-waking RTC alarms and wrapped animated
      elements in isolated repaint boundaries, reducing background battery draw to near-zero.
- **Complete Historical Changelog Database**:
    - Integrated full offline release archive within NoteKar alongside dynamic GitHub releases
      synchronization.

### Improvements & Polish

- Streamlined R8 and ProGuard compiler rules with build caching, resulting in faster startup and
  smaller APK footprints.
- Restored 100% offline built-in multilingual translations across 7 supported languages.

### Bug Fixes

- Safeguarded database initialization when revoking God Mode to prevent preference
  desynchronization.
- Eliminated nested modal sheet collisions in What's New, Changelog, and Language Center dialogs.

## [7.2.0] - 2026-08-23 (versionCode 26PR0823) [PR]

### What's New

- **Deep Linking & Custom URL Schemes (`notekar://`)**: Deep link directly into NoteKar via NFC
  tags, browser shortcuts, or automators (`notekar://log?type=single&note=Coffee`, `notekar://in`,
  `notekar://out`, `notekar://note?text=Idea`, `notekar://open?page=history`, `notekar://reflect`).
- **Android Global Text Selection (`ACTION_PROCESS_TEXT`)**: Highlight text anywhere in Android (
  Chrome, WhatsApp, Kindle, Books, Twitter) and tap **"Log in NoteKar"** to capture quotes and
  reading notes offline with zero friction.
- **Android Share Target (`ACTION_SEND` text/plain)**: Share text snippets, links, and reading notes
  from external apps directly into NoteKar moments.
- **Obsidian & Logseq Markdown Live Sync**: Export pristine Markdown journal files with timestamps,
  type indicators, session durations, and telemetry tables.
- **Calendar Sessions Exporter (RFC 5545 `.ics`)**: Convert tracked Two-Way IN/OUT intervals into
  standard `.ics` calendar events for 1-tap import into Google Calendar, Samsung Calendar, Outlook,
  and Proton.
- **Tasker / MacroDroid Automation Broadcast API**: Trigger background offline logging via
  `app.notekar.notekar.ACTION_LOG_MOMENT` with `--es type single|in|out|note` and `--es note "..."`.
- **"Integrations & Automation" Settings Hub**: Interactive syntax documentation, copyable command
  snippets, live test buttons, and export controls under Settings, fully indexed in search.
- **Hourly Time Reflection & Mindfulness**: Standalone mindful breathing prompts, audio chime, and
  active daytime schedule.
- **Zero-Wake Battery Optimization**: Doze-compliant RTC non-waking alarms and isolated repaint
  boundaries.

### Improvements & Polish

- Full search index integration with direct navigation deep links for URL schemes, markdown sync,
  calendar export, and Tasker broadcast commands.
- Localized across all 7 supported offline languages (English, French, Spanish, Hindi, German,
  Japanese, and Russian).
- Use iOS Cupertino wheel time picker, rename message row, and simplify editor sheet.
- Refine Test Alert action & standardize interval picker bottom sheet.
- Refine Time Reflection settings, layout alignment & Apple HIG picker.
- Restructure localization into clean ARB files and modular helpers.

### Bug Fixes

- Resolve test alarm infinite loop and eliminate top notification banner.
- Dismiss activity cleanly on locked device.

## [7.1.0] - 2026-08-21 (versionCode 26PR0821) [PR]

### What's New

- Add localized numerals, currency symbols & redesign upcoming language sheet
- Add French localization, dynamic pattern translation & upcoming languages catalog

### Improvements

- Refine version card and installation date formatting
- Standardize toolbar button icon containers & fix settings description placement
- Fixed issues and added complete language support

### Bug Fixes

- Preserve Apple HIG typography in English and normalize home toolbar buttons

## [7.0.0] - 2026-08-16 (versionCode 26SR0816) [SR]

### What's New

- **Apple HIG & iOS UI Redesign**: Replaced bottom SnackBars with top-floating iOS Dynamic Island
  capsule pill notifications paired with tactile haptics.
- **Modernized App Icon Suite**: 6 custom branded logo editions (*Default Classic*, *Amethyst
  Nebula*, *Midnight Glass*, *Solar Emerald*, *Nordic Frost*, *Sunset Gold*) with enlarged icon
  gallery grid.
- **Sobriety Milestones & Native Share Sheet**: Export milestone cards directly to native Android
  share chooser with one-shot celebration confetti particles and zero-delay sheet mechanics.
- **Full-Length Search Notes**: Display complete recorded notes by default in Search Notes (sorted
  newest first) with isolated search navigation.
- **2-Digit Single Numbering & Directional Badges**: Added 2-digit numbering mode (`01`, `02`...),
  daily reset, and `IN`/`OUT` directional indicator badges.
- **Local Backups Manager**: Added complete local database backup manager with individual Restore
  and Delete options.
- **Grouped Developer Options**: Consolidated Diagnostics, Device Health, Network Monitor, and
  Commits under Advanced settings.

### Improvements

- Applied Apple HIG 38pt sheet top corner radiuses (`radius: 38`), drag grabber handles (`36x5pt`),
  and rubberband spring dismiss physics across modal sheets.
- Standardized all loading spinners with high-fidelity `CupertinoActivityIndicator` spinners (in
  Backup, Diagnostics, and inline inside Update Center action buttons).
- Added Apple Health `IosActivityRingPainter` circular glowing activity progress arcs for sobriety
  counters.
- Standardized tactile haptic feedback (`selectionClick`, `mediumImpact`, `heavyImpact`) across all
  interactive cards, switches, chips, and buttons.

### Bug Fixes

- Resolved version upgrade trigger for standalone welcome cards and What's New hero sheet.
- Fixed search notes navigation collisions and isolated header search routing.
- Fixed Android Share Sheet image preview rendering and removed export SnackBars.
- Fixed VirusTotal safety report caching and network monitor title expansion.

## [6.0.9] - 2026-08-16 (versionCode 26BE0816) [BR]

### What's New

- Redesign App Icons page and introduce branded edition names
- Add App Icons selection page and standalone upgrade card
- Modernize app icon suite and add Amethyst Nebula bonus edition

### Improvements

- Update guides, search index, reset routines, and diagnostics telemetry
- Remove tick icon overlay from selected app logo options
- Fixed v6.0.8(26BE0815a) BR

### Bug Fixes

- Polish app icon applying modal and adopt enlarged icon-only gallery grid
- Restore Download & Install and action buttons in Update Center

## [6.0.8] - 2026-08-15 (versionCode 26BE0815a) [BR]

### What's New

- Export milestone card image, one-shot confetti, and home card layout polish
- Dynamic iOS calendar selection, logging card counts, and channel-based build numbers
- Add 2-digit single numbering, daily reset, count on save, and iOS calendar style

### Improvements

- Simplify milestone celebration button labels
- Eliminate milestone dialog open delay and upgrade confetti dynamics

### Bug Fixes

- Fix android sharesheet image preview and remove export snackbar

## [6.0.7] - 2026-08-15 (Build 26BE0815) [BR]

### What's New

- **2-Digit Single Moment Numbering (`00`-`99`)**: Sequential number badge for single moments with
  automatic rollover back to `00`.
- **Daily Reset for Single Moments**: Optional setting to automatically reset sequence counting back
  to `00` each new calendar day while preserving full history.
- **Count on Save Pulse Feedback**: Real-time main screen indicator displaying saved moment count (
  `00 saved`, `01 saved`...).
- **Dynamic iOS-Style Calendar Picker**: Calendar date selector with iOS Red selected date
  highlight, event dots for days with logs, and single-letter weekday headers.
- **Milestone Peak Card Image Export**: High-resolution PNG image generation with native Android
  `FileProvider` and centered `CupertinoActivityIndicator` spinner.
- **Research-Calibrated Celebration Confetti**: 85-particle multi-tier celebration explosion (
  glitter, ribbons, hero streamers) with 3D paper flutter and gravity dynamics.
- **Meaningful Build Numbers Scheme**: Standardized `YY<CHANNEL>MMDD[suffix]` build format with
  automated same-day suffix incrementing.

### Improvements & Polish

- Streamline Home Sobriety Streak Card layout to prevent text truncation across all screen sizes.
- Optimize Milestone Unlock celebration dialog launch with zero perceptible lag (220ms
  easeOutCubic).
- Replace all legacy `CircularProgressIndicator` instances with native `CupertinoActivityIndicator`.

## [6.0.6] - 2026-08-12 (versionCode 36) [BR]

### What's New

- Complete Apple HIG & iOS UI/UX redesign upgrade
- Add iOS dynamic pill toast notification for note copy action
- Display all notes in full length by default in Search Notes page
- Instant trash bin updates, milestone share menu, What's New hero card & backup options

### Bug Fixes

- Isolate search notes navigation, instant trash updates & milestone share menu

## [6.0.5] - 2026-08-12 (versionCode 35) [BR]

### What's New

- Consolidate HIG design tokens and add IN/OUT directional arrow icons

## [6.0.4] - 2026-08-12 (versionCode 34) [BR]

### What's New

- Add streak counter spring animation, HIG shimmer loader, and shield activation moment
- Implement Apple-level UX/UI audit redesign & home refactor

### Bug Fixes

- Remove trash bin icon from Recently Deleted card on logging page
- Dynamic dividers, offline commits cache, haptics & trash bin relocation

## [6.0.3] - 2026-08-12 (versionCode 33) [BR]

### What's New

- Tier 1 & 2 HIG design system & elastic bouncing scroll upgrades
- Apple HIG inset hairline dividers, activity ring & heavy taptic feedback

### Improvements

- Circular Checkbox in Network Warning Dialog, System Update Date Formatting

## [6.0.2] - 2026-08-11 (versionCode 32) [BR]

### What's New

- Code uprgade In

### Improvements

- Fix(network)
- Align empty state labels with Apple HIG punctuation guidelines
- Apply apple HIG visual squircle badges and punctuation minimalism
- Industry-standard performance, security, storage & accessibility audit upgrades

### Bug Fixes

- Eliminate 5ms coachmark tooltip flash on app launch
- High-contrast settings icons, apple spring callout tooltip & instant sobriety toggle
- Dynamic upgrade walkthrough cards for existing users

## [6.0.1] - 2026-08-10 (versionCode 31) [BR]

### What's New

- 3-phase major update with urge surfing, risk radar, apple hig & gamification

### Improvements

- Readme file formatting fixed

## [6.0.0] - 2026-07-31 (versionCode 30) [SB]

### What's New

- **Duolingo-Style Milestone Map**: A vertical progress trail showing milestone peaks that light up
  as progress advances. Tap peaks to read neuroscience recovery details.
- **Local Backups Manager**: A dashboard inside settings allowing instant backup restoration, local
  file management, swipe-to-delete, and quick local backups.
- **Streak Shields (Streak Freeze)**: Safety-net mechanic preventing binary reset frustration by
  allowing users to protect their progress.
- **Device Privacy & App Lock**: Screen content obfuscation in app switcher and biometric/PIN protection.
- **Apple HIG Visuals**: Floating speech-bubble onboarding tooltip, high-resolution iOS emoji
  parsing, native Cupertino chevrons/icons, and aligned bottom navigation bar button heights.
- **Device Security**: App-switcher content obfuscation, screenshot blocking, and in-app App Lock.
- **Insights Dashboard**: Success rate percentages, active streak shield counts, and trigger
  breakdown metrics.

### Bug Fixes

- Resolved certificate validation errors on GitHub commits fetch, keyboard-overlap styling in note
  compose dialog, and home-screen flicker during factory reset.

## [5.1.9] - 2026-07-31 (versionCode 29) [BR]

### What's New

- Add onboarding coachmark, streak freeze shields, and success rate dashboard
- Implement loss-aversion copy, iOS emoji parser, and Cupertino icons
- Overhaul settings search, sobriety theme icons, and resolve network issues
- Implement search note history, Apple HIG cards, CupertinoIcons navigation, and gamified streak
  indicators

### Improvements

- Constrain note dialog viewport when keyboard is active to push relapse switch below fold
- Constrain note dialog keyboard-height and preserve static input height
- Refine note dialog dynamic height and match settings switch toggle
- Optimize keyboard focus times and redesign note editor dialog
- Fix readme formatting

## [5.1.8] - 2026-07-30 (versionCode 28) [BR]

### What's New

- Redesign sobriety widget

### Improvements

- Updated yabp links
- Better empty state in the settings search bar and a recent results as well
- Long url issues fixed
- Introduced ExternalLinkConfirmSheet to showcase a warning banner, security promises, and a
  selectable destination URL card.
- Added iOS-style confirmation popup dialog for external link navigation in note_kar_home.dart. -
  Added standard SettingsBetaNote with learn
- Phase 20 : of refactor changes
- Phase 19 : of refactor changes
- Phase 18 : of refactor changes
- Phase 17.5 : of refactor changes
- Phase 17 : of refactor changes
- Phase 15 : of refactor changes
- Phase 14 : of refactor changes
- Phase 13 : of refactor changes
- Phase 12 : of refactor changes
- Phase 11 : of refactor changes
- Phase 10 : of refactor changes
- Phase 9 : of refactor changes
- Phase 8 : of refactor changes
- Phase 7 : of refactor changes
- Phase 6 : of refactor changes
- Phase 5 : of refactor changes
- Phase 4 : of refactor changes
- Phase 3 : of refactor changes
- Phase 2 : of refactor changes
- Phase 1 : of refactor changes

## [5.1.7] - 2026-07-29 (versionCode 27) [BR]

### Improvements

- Fixed the Download system #4 App download

## [5.1.6] - 2026-07-29 (versionCode 26) [BR]

### What's New

- Align home streak card and integrate onboarding walkthrough
- Implement iOS-style date-time picker and clean copy text
- Add 21 research-backed milestones, 10 psychological themes, custom start date picker, and pill
  progress card redesign

### Improvements

- Added more language support to the app
- Refine Solo Leveling milestone progression hierarchy
-
    - Wired up the "Note on Click" setting to open the note compose dialog on single taps instead of
      executing a direct instant log.

## [5.1.5] - 2026-07-29 (versionCode 25) [BR]

### Improvements

- Optimize startup speed, enable R8 minification, and upgrade type safety
- Rename persistent control and format beta note, performance(commits): cache and optimize commits
  list with repaint boundary and column layout, feat(analytics): fallback card for empty intelligent
  insights
- Complete feedback proxy removal and settings polish

### Bug Fixes

- Keep cached commits on network failure, improve empty state, add inline refresh spinner, and
  remove RepaintBoundary on items to fix scrolling freezes

## [5.1.4] - 2026-07-25 (versionCode 24) [Beta]

### What's New

- Implement inline button spinner, success/failed states and compile-time API key injection
- Implement offline check, iOS spinner overlay, and automated crash reporting
- Add Email Support tile and Beta dialog Feedback link
- Implement secure template-structured in-app feedback system

### Improvements

- Format beta popup feedback redirect link and remove underline

## [5.1.3] - 2026-07-25 (versionCode 23) [Beta]

### What's New

- Add network monitor welcome card, FAQs, and fix upgrader walkthrough checks
- Implement mobile data update warning & network monitor page
- Upgrade widget layout and settings search index
- Index app version, safety, and privacy in search database

### Improvements

- Remove extra margins/padding to match standard settings card widths
- Integrate Network Monitor natively as a settings dialog subpage
- Wrap NetworkMonitor root in Material and align card dimensions
- Update NetworkMonitor with clear pill button & dynamic translucency
- Wrap network monitor in Material to resolve double yellow underlines

## [5.1.2] - 2026-07-25 (versionCode 22) [Beta]

### Added

- Feat: Device app lock and screen content obfuscation for local privacy
- Feat: Persistent low-priority status bar drawer control panel for lock screen checking
- Feat: Apple-style cryptographic upgrade onboarding/release presentation screens
- Feat: Native Quick Settings Status Bar tile to compose notes or check status instantly
- Feat: Dynamic home launcher shortcuts for fast background check-in/out commands
- Feat: App switcher screen content obfuscation and dynamic screenshot blocking
- Optimize: Repaint boundary layout caches for optimized scrolling speeds on long lists

## [5.1.1] - 2026-07-24 (versionCode 21) [Beta]

### Changed

- Style: overhaul beta popup and settings notes to conform to Apple's minimalist HIG (left-aligned
  typography, icon-less layout)
- Optimize: expand button touch targets to HIG compliance (44x44 sheet headers, wider compact delete
  buttons, and 40px search clear targets)
- Feat: map Logging and Dashboard sub-pages in Settings search index, and add comprehensive
  widget/dashboard Help FAQs and Guides
- Fix: remove redundant backslash escapes in markdown RegExp
- Fix: remove old unresolved widget references and clean static update bindings
- Feat: implement 2x2 action widget layout, live history updates, and custom quick note dialog
- Fix: resolve widget inflation crash and align dashboard insights layout
- Style: remove subtitle from Dashboard settings card row
- Feat: restructure widget with split actions dock/view-point and organize Dashboard page
- Feat: implement widget live action status suffixes and dedicated insights Dashboard sub-page
- Feat: implement GitHub activity heatmap, intelligent insights, and gap alerts
- Feat: implement native background widget logging, quick note dialog, and update client
  enhancements

## [5.1.0] - 2026-07-24 (versionCode 20) [Security]

### Changed

- Chore: integrate VS Code formatting on save, Lefthook configuration, and pre-commit hooks
- Fix: resolve settings dialog type selection sync lag and align code formatting/lints with CI
  requirements
- Feat: introduce App Lock with custom PIN, improve build pipeline, and polish release workflow
- Optimize downloader with parallel HTTP range requests, redirect appCacheDir to externalCacheDir,
  and redesign build cache cards

## [5.0.0] - 2026-07-23 (versionCode 19) [Stable]

### Added

- **Windows-Style Updates Classification System**: Automatically classifies update packages into
  Feature, Security, or Beta updates with matching colors, channel badges, and layout designs.
- **Native Markdown Text Renderer (`MarkdownText`)**: Formats headers, bullet lists, bold text,
  horizontal rules, custom code tags, and hyperlinks inside release notes natively using the app
  color palette.
- **Double Action Buttons**: The update checker card now supports downloading/installing packages
  and re-checking update status simultaneously.
- **Background reminders & UI refinements**: Added premium iOS Cupertino Activity Indicators, a
  3-second transparent overlay when toggling release tracks, and focus listeners for composer icons.
- **Track Switch Downgrades explanation guide** inside the Help FAQ section.
- **Polished track select numbered list** on the Build Choose subpage with baseline-aligned number
  columns.
- **Build automation**: Automated PowerShell version calculations for Major (`-stable`), Minor (
  `-security`), and Patch (`-beta`) increments across core config files.

### Fixed

- Fixed 404 download errors on Beta APK downloads by tracking branch release tagNames.
- Fixed VirusTotal pipeline size limit failures (HTTP 413) on universal APK files up to 650MB.
- Fixed Perl regex syntax compilation warnings inside release formatters.
- Fixed update classification heuristical conflict warnings inside release note headers.

## [4.0.9] - 2026-07-23 (versionCode 18) [Beta]

### Added

- Custom Markdown Text Renderer (`MarkdownText`) in settings for rich rendering of headers, lists,
  code, bold text, and hyperlinks.
- Double Action Buttons on the update checking card, supporting both "Install Now" and "Check for
  updates".
- Track Switch Downgrades explanation guide to the Help FAQ section.
- Polished numbering list inside the Build Choose page with baseline-aligned number columns.

### Fixed

- Resolved 404 download errors on Beta APK downloads by tracking tagNames in the update checker.
- Resolved VirusTotal pipeline size limit failures by fetching custom large-file upload URLs.
- Resolved Perl delimiter syntax warnings on release note generation scripts.
- Resolved update classification heuristic conflicts with markdown headers inside release bodies.
- Fixed version string layouts on the up-to-date panel to display version name alongside build
  codes.

## [4.0.8] - 2026-07-23 (versionCode 17) [Beta]

### Added

- Windows-Style Update Classification System dividing updates into Feature, Priority, and Beta
  tracks with custom layouts.
- Dynamic Build Channel Badges displaying local build channel track status (Stable Release, Beta
  Release, or Priority Release).
- Dynamic editing suffix icon in the reminder message editor toggling between edit and checkmark
  controls.
- 3-second transparent overlay modal with Cupertino Activity Indicators when switching release
  tracks.
- Upgraded version management scripts supporting automatic calculation increments via `-stable`,
  `-beta`, or `-priority` switches.

## [4.0.7] - 2026-07-23 (versionCode 16)

### Added

- Integrated update installer downloading, verifying MD5 hashes, and installing releases in-app.
- Offline commits caching saving commit logs for offline viewing, warning users when loading
  offline.
- Dynamic VirusTotal reports showing clean scan ratios, scan execution dates, and verification color
  banners.
- Sleek Apple iOS 26 style CupertinoActivityIndicator widgets replacing CircularProgressIndicators.
- Settings search indexing support for track selection, security reports, and commits caches.
- Dynamic 999-to-32 radius card transitions inside the changelog sheet.

## [4.0.6] - 2026-07-22 (versionCode 15)

### Added

- Reliable Background Reminders using Android's native alarm system for offline notifications.
- New full-screen Onboarding setup guide for permissions and preferences.
- Quick setup flow for existing users to configure Reminders and exact alarm permissions.
- Improved Apple-inspired Reminder Message Editor with history support.
- Enhanced Factory Reset with a clear step-by-step safety process.
- Auto-Start settings shortcuts for Xiaomi, Oppo, Vivo, Samsung, and Huawei devices.

## [4.0.5] - 2026-07-22 (versionCode 14)

### Added

- Dedicated Language settings page supporting English, Hindi, and Spanish localization options.
- Onboarding welcome sheet language selector for quick initial language selection.
- Recently Deleted moments view (Trash Bin) with individual restore, restore all, and empty trash
  controls.
- 30-day auto-purge policy banner for Recently Deleted moments.
- Standard SettingsBetaNote card and Beta disclaimer popup on the Language settings page.

### Fixed

- Optimum contrast-adjusted accent colors dynamically matching selected Light/Dark/AMOLED themes.
- Snappy category transitions (180ms) and synchronized header title fades.
- Hardened Factory Reset and Clear Data logic covering preferences, active/trash databases, and
  locales.
- Minimal neutral-colored Check for Updates card matching the overall app style.
- Localized settings search results indexing and matching for Spanish and Hindi keywords.
- Localized Guides and Help FAQ items to match the user's selected interface language.

---

## [4.0.4] - 2026-07-20 (versionCode 13)

### Added

- Native Android rebuild powered by Flutter.
- Offline-first local database persistence via local storage engine.
- Compatibility with standard Android OS Auto Backup (Google Drive system backup).
- Tap delay configuration controls (0s - 60s) to prevent accidental double taps.
- Dual operating modes: Two-Way (IN/OUT session tracking) and Single (one-shot timestamping).
- Data export features to CSV and JSON formats.
- Privacy-first permission controls (Internet for release checks & bug notices; Notifications for
  reminders).
- Sleek 8pt grid visual design system with macOS/iOS inspired dark, light, and AMOLED theme options.

---

## [3.2.7] - 2026-06-10

### Added

- Web PWA release with IndexedDB persistence.
- Offline Service Worker caching.
