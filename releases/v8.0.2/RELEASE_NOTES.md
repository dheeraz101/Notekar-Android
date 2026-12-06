## Notekar v8.0.2

Signed release - built automatically from the branch.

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

### Integrity

- **Build Tag**: 26BR1207 (version 8.0.2+26120701)
- **Automated Tests**: All unit & widget tests passing (0 failures, 0 lints)
