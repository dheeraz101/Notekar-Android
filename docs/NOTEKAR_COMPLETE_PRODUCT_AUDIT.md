# NoteKar Complete Product, UX, Engineering & Design Audit

**Audit date:** 6 December 2026  
**Repository snapshot:** version 8.0.1+26112001; `main` is 49 commits ahead of `origin/main` at inspection  
**Scope:** static source, repository, and documentation inspection; web research; local formatter/analyzer checks. No application changes, emulator/device run, network capture, or visual theme capture was performed.

## 1. Executive summary

NoteKar is not merely a journal. It is a locally stored time logger / life ledger that has accumulated journal notes, media, reminders, history, goals, habit/checkpoint tracking, sobriety tools, analytics, widgets, quick capture, overlays, and customization. Its strongest plausible product territory is **a private, low-friction time ledger that turns moments into a searchable personal history**. That is more distinctive than trying to out-feature Day One as a general-purpose multimedia diary.

The codebase has real strengths: offline-capable local persistence, typed moment data, broad history/search/filter workflows, export and migration code, an implemented vault format, native Android widgets/receivers, a first-party design system, accessibility preferences, substantial automated test inventory, and CI. The primary problem is not a lack of features. It is the growing distance between the product’s simple “capture a moment” promise and a very broad interface with numerous modes, dashboards, gamified/experimental concepts, settings pages, visual effects, and platform-specific affordances.

### Release-level concerns (verified statically)

1. **Privacy claims conflict with shipped code.** `android/app/src/main/AndroidManifest.xml` declares `INTERNET`; update, notice/bulletin, and image code uses remote endpoints. `SECURITY.md` incorrectly says production does not declare Internet permission. `PRIVACY_POLICY.md` does describe these requests in a section, but README language (“runs completely air-gapped,” “zero servers,” “zero cloud round-trips”) overstates the actual behavior. The right claim is “local-first; no journal-content telemetry; optional/feature-triggered network access,” only after a request inventory and endpoint disclosure are made accurate.
2. **Accent selection has a structurally fragile scrolling/animation implementation.** `_AccentColorExperience` owns a `SingleChildScrollView` but is itself hosted as a `SliverToBoxAdapter` in the parent settings `CustomScrollView`. The 820dp canvas and footer sit inside this nested scrollable. Its animation listener calls `setState` on every wave tick; accelerometer events also trigger state updates at up to 20Hz. This is a high-confidence source-level explanation for gesture/scroll contention and avoidable rebuild work, but the specific “cannot reach bottom” report was not reproduced on a device in this audit.
3. **Sensitive-data backup semantics need a single, tested truth.** Android enables backup and has divergent cloud-backup versus device-transfer rules. The XML comments say data is excluded from cloud backup but permitted for device transfer; root legal copy says system auto-backup may protect app data. These are not equivalent guarantees and should be validated against the merged manifest and actual Android restore behavior, including Isar files/media.
4. **Feature surface and copy undermine clarity.** “Liquid Accent Sanctuary,” “Living Species,” “sovereign,” “existential compass,” “god mode,” “peer comparison,” and “analytics” language creates a highly branded but sometimes theatrical, internally inconsistent experience. It can make a utility feel less trustworthy, obscure the next action, or make personal reflection feel evaluative.
5. **Audit execution was partly blocked by the local tool environment.** `dart format --output=none --set-exit-if-changed lib/ test/` completed over 323 files with 0 changed. `dart analyze --fatal-infos --fatal-warnings` completed with “No issues found.” Flutter CLI invocations (`flutter --version`, `flutter analyze`, and `flutter pub outdated`) hung before output and were stopped; the full `flutter test` suite was therefore not run. The device/emulator, visual light/dark/AMOLED, Android background/reboot, and performance scenarios were not tested. These are unknowns, not passes.

**Bottom line:** worth using today for a user who wants private, local timestamp logging and a detailed timeline, but not yet confidently positioned as a polished journaling product for the broader market. Stabilize the privacy story, capture/review/search fundamentals, restore/backup assurance, and the interaction surface before adding more feature concepts.

## 2. Method, evidence labels, and limitations

- **Verified statically:** directly observed in current source/configuration/docs.
- **Observed documentation:** statement exists in project copy but was not independently tested.
- **Risk / hypothesis:** plausible consequence that needs runtime reproduction or user research.
- **Recommendation:** proposed direction, not a claim about current behavior.

The repository contains many test files and existing plans, but the presence of tests is not evidence that all installed widgets, receivers, device vendors, or lifecycle paths work on real devices. No code was modified before the read-only inspection. The working tree already contained a modified `NkLiveNotificationHelper.kt` and two untracked workflow files; all were left untouched. The external directory `docs/` was absent. The requested reports are new, and narrow `.gitignore` exceptions were added so the requested deliverables are visible to Git despite existing global audit-document ignore patterns.

## 3. Current product assessment

### Product identity

The repository and UI describe a time logger / chronometer / life ledger more often than a conventional prose-first journal. `Moment` records have an id, timestamp, type (`single`, `in`, `out`), date, optional category and associated note/tags/media. Two-way IN/OUT records are paired into sessions, so the core data has a useful temporal model. The home clock, quick capture surfaces, timeline, day review, goals/checkpoints, and derived insights connect to that model.

### Value and differentiation

| Question | Assessment |
|---|---|
| Is it useful now? | Yes for users who want one-tap time/moment logging and local timeline review; less clearly for users expecting a calm, prose-first diary. |
| Strongest differentiator | A chronometer-centered capture model with paired time sessions, standalone moments, notes, and a life-ledger timeline, plus local-first operation. |
| Why choose it? | Fast timestamp capture, no account requirement, local records, configurable Android system surfaces, and broad retrospective views. |
| Main product gap | A clear hierarchy: capture now, make sense of a day, and reliably find/export a past moment. Too many adjacent modules compete for that promise. |
| Potential overreach | Excessive dashboards, streak/score/rank/badge language, “god mode,” peer comparison, many experimental panels, animated customization spectacle, and large settings taxonomy risk turning the organizing system into the product. |
| Positioning recommendation | “A private time-and-moment journal for people who want to remember where their day went—without an account.” Keep capture, timeline, search, and trustworthy export central. Describe it honestly as local-first, not air-gapped. |

### Keep, simplify, defer

- **Keep and polish:** one-tap clock capture, paired IN/OUT sessions, note attachment, history, date/calendar navigation, search/filtering, undo/trash, local export/import, privacy lock, and direct Android shortcuts/widgets.
- **Simplify:** home insight density, settings discovery, category/mode selection, reminders, and terminology. Make detailed analytics opt-in and secondary to the timeline.
- **De-emphasize or make optional:** points/ranks/streak pressure, comparison, high-motion “living” decoration, and speculative “AI”/analytics framing unless user research demonstrates they aid real reflection.
- **Do not add by default:** cloud sync, social feed, more gamification, more dashboards, or AI analysis of intimate writing. These increase privacy and support burdens while not resolving core trust/retrieval needs.

## 4. Screen-by-screen / destination audit

This is a source-level audit of every current top-level screen family and each named destination family visible in the repository. It is not a visual pixel audit: screenshots/emulator could not be produced in this run.

| Screen / destination | Current implementation evidence | UX assessment and required direction |
|---|---|---|
| Home / chronometer (`lib/screens/note_kar_home.dart`, `lib/main.dart`) | Clock-centric primary surface, multiple home panels, menu/toolbar, several preferences, glass/clock widgets and sessions. | Strong brand anchor, but check first-action clarity and density. Make the primary capture affordance unmistakable; place mode and advanced controls behind a stable secondary action. Verify tap latency, TalkBack name/value, text scaling, landscape, and whether timer ticking rebuilds too much. |
| Welcome / onboarding (`lib/screens/welcome_screen.dart`, onboarding coordinator) | Multi-page welcome/personalization/setup and links to repository. | Ensure product explanation leads with actual use (“log a moment / see your day”) instead of grand abstractions. Make skip/back/resume and permission timing clear; defer nonessential permissions until a feature is used. |
| History (`lib/dialogs/history_dialog.dart`) | Docked `AppSheet`; scroll controller persistence; list/calendar modes; filters, advanced timeline filtering, consolidation, search entry, date selection, editing, deleting, goals, insights; saved compactness preference. | This is a substantial strength. It is a feature-dense navigable workspace presented as a sheet. Preserve state and make the sheet’s full-height/scroll behavior predictable. Separate “find” from “filter,” expose active filters and one-tap reset, keep date headers and previews readable, and test whether pinch-to-density conflicts with system zoom/accessibility. |
| Search (`lib/dialogs/search_dialogs.dart`, `lib/services/search_index_service.dart`, `smart_search_filter.dart`) | Dedicated search dialogs/services and smart chips. | Search needs one canonical entry point and disclosed scope (notes, tags, dates, categories, sessions, media). Verify empty query, Unicode, punctuation, long note, stale index, deleted/trash behavior, and filter composition. Distinguish “search within entry” from “find entries containing term.” |
| Settings root and search (`settings_dialog.dart`, `settings/settings_dashboard_page.dart`, `settings/settings_dialog_search.dart`) | Large settings dialog with nested page stack and `CustomScrollView`, sticky search, category routing and many named pages. | Search is valuable, but settings breadth and category overlap imply high discovery cost. Group around tasks (“Appearance,” “Capture,” “History,” “Privacy & data,” “Reminders,” “Integrations”) and use one source of truth for searchable labels. Audit each preference for immediate feedback, persistence, cancellation, and reset path. |
| Accent color (`settings/personalization_settings_page.dart`) | Animated aquarium, 20 palette entries represented as fish, fixed 820dp canvas, custom painter, accelerometer tilt, internal scroll view. | Novel but overbuilt for a color preference; many moving entities and physical-motion dependency make selection opaque to screen readers and reduce-motion/low-end guarantees. See Section 5. Replace the fish as the only selection mechanism with an accessible named swatch grid and live preview; keep animation optional and decorative. |
| Display, app icons, profile, categories/modes, logging, capture | Dedicated pages under `lib/dialogs/settings/`. | Numerous toggles and menus need consistent grouped-setting row semantics, clear current values, “what changes” descriptions, stable page titles/back, and reset affordances. Avoid duplicate controls spread across root, onboarding, and settings. |
| Reminders and reminder-message editor | `reminders_settings_page.dart`; reminder sync wiring in settings and native notification receiver/channel code. | High interruption cost; default to off, let user choose days/time and quiet copy, provide “skip today,” and preview exact notification. Explain notification and exact-alarm access before system sheet; gracefully fall back when denied. |
| Backup/import, vault password, restore, trash | `data_backup_settings_page.dart`, `backup_dialogs.dart`, `vault_password_dialog.dart`, `recently_deleted_dialog.dart`, repository recovery code. | Data safety is a core trust feature. Clearly separate plaintext export, encrypted vault, Android device transfer, Android cloud backup, and trash retention. Show last verified backup date, include attachment counts, require preflight validation, support dry-run/restore preview, and preserve source until import succeeds. |
| Note editor / big note / preview / manual entry | `note_dialog.dart`, `big_note_dialog.dart`, `note_preview_sheet.dart`, `manual_entry_dialog.dart`, merge and date/time dialogs. | Capture/edit is fragmented across entry points. Keep the same save/cancel semantics and ensure dirty-state protection, debounced autosave or explicit saved confirmation, markdown preview/edit parity, and keyboard-safe full-screen composition. Test long text, IME back, accidental dismissal, stale edits, and duplicate taps. |
| Calendar / day detail / timeline filters / insight sheets | `calendar_dialog.dart`, `day_detail_sheet.dart`, `timeline_filter_sheet.dart`, `history_calendar_view.dart`, history analytics cards. | Keep calendar as a route into real records, not a second organizing model. Explain whether displayed date uses local date or original event time; handle DST, timezone travel, midnight, and locale. Analytics should explain definitions and avoid presenting correlations as causal. |
| Goals, checkpoints, habits, projects, sobriety / urge surfing, daily wrap-up, reflection | Related dialogs, settings pages, checkpoint dashboard, goal/project services. | These can support intentional review, but the collection risks category proliferation and shame/medical overtones. Use neutral language, optional cadence, no streak-loss framing, and explicit “not medical advice” only where health-adjacent functionality exists. Make all metrics inspectable and dismissible. |
| Executive intelligence / life audit / device-health intro | `executive_intelligence_hub_screen.dart`, `life_audit_page.dart`, `device_health_intro_screen.dart`. | “Intelligence,” predictive, and risk terminology creates expectations that should be matched by validated, comprehensible calculations. Show definitions, data provenance and limits; avoid health or behavioral claims beyond evidence. |
| Shareable profile/stats/milestone, peer profile/scanner/comparison | `shareable_*` sheets and peer profile screens. | Sharing personal behavioral/time data is an explicit privacy boundary. Every share/export needs preview, data minimization, destination disclosure, and a clear no-share default. Avoid social comparison as the default interpretation of a private journal. |
| Official bulletins, update center, changelog, notices | `official_bulletins_sheet.dart`, `update_service.dart`, `notice_service.dart`, `changelog_dialog.dart`. | These create network access despite air-gap claims. Keep optional, explain remote requests and metadata, use bounded timeouts/cache, avoid making remote notices a core path, and ensure an offline failure leaves local logging unaffected. |
| Permissions, privacy lock, legal/about, diagnostics/help | Settings pages and `MainActivity` platform methods. | Use just-in-time permission asks and platform-specific rationale. Make “local storage” distinct from “encrypted at rest”; explain lock-screen notification previews, Android system backup scope, app-lock threat model, and where data lives. |
| App sheets, action sheets, dialogs, photo lightbox, context menus | `AppSheet`, `apple_hig_action_sheet.dart`, `nk_peek_sheet.dart`, `nk_anchored_context_menu.dart`, dialog family. | Shared primitives help consistency, but swipe-to-dismiss, drag-to-expand, Android back, predictive back, nested scrolling, keyboard insets, and Voice Access need one behavior contract. Verify one-hand reach and 48dp targets. |
| Android widgets (clock/moments, session, sobriety, life audit, instant camera) | Kotlin `*WidgetProvider.kt`, XML layout and `appwidget-provider` definitions. | Multiple widget families are useful capture points; source review cannot establish correct refresh or host resizing. Verify all sizes, configuration, process death, reboot, stale values, direct-boot expectations, and no dependence on a running Flutter isolate. |
| Notification / live notification / quick settings / bubble / share targets | `ReminderReceiver`, `NotificationActionReceiver`, `NkLiveNotificationHelper`, `FloatingTimerService`, `FloatingBubble*`, tiles, `ShareReceiverActivity`, `ProcessTextActivity`. | Powerful but high permission and lifecycle surface. Audit exported receivers and PendingIntent mutability/identity; test API-specific notification channels, denial, exact alarm revocation, boot reschedule, foreground-service limits, overlay denial, app update/reboot, and process kill. No device verification occurred. |

### Current screen inventory

Top-level `lib/screens/`: `note_kar_home`, `welcome_screen`, `checkpoints_dashboard_screen`, `device_health_intro_screen`, `executive_intelligence_hub_screen`, `end_of_support_screen`; plus `screens/home/` lifecycle helpers and sheets. Shared `lib/dialogs/` contains 40+ destination/sheet/dialog files; `lib/dialogs/settings/` contains 30+ settings pages. The inventory was confirmed by file discovery; not every implementation was individually exercised. The full file inventory is represented by these directories in the repository rather than duplicating every filename here: [`lib/screens/`](../lib/screens), [`lib/dialogs/`](../lib/dialogs), [`lib/widgets/`](../lib/widgets), [`lib/services/`](../lib/services), [`android/app/src/main/kotlin/app/notekar/notekar/`](../android/app/src/main/kotlin/app/notekar/notekar).

## 5. Accent page: cause analysis and redesign

### Confirmed structure

- The page is a `StatelessWidget` that returns `_AccentColorExperience` for the Accent Color category.
- The page body returns a `SingleChildScrollView` around a column containing hero, active color, instruction row, fixed 820dp `CustomPaint` aquarium, explanatory footer, and 24dp tail padding.
- The settings category host itself is a docked `AppSheet` whose body is a fixed-height container (nominally 75% of screen, capped at 680dp) containing an `AnimatedSwitcher`; settings content uses a parent `CustomScrollView` with slivers and puts the Accent Color page inside `SliverToBoxAdapter`.
- `AppSheet` adds system bottom padding when configured to remove its own default padding; it also uses `viewInsets.bottom` for keyboard space. Thus a simple missing system bottom inset is not established by source inspection.
- `_waveController` listener calls `_onFrameTick`; that mutates every fish/ripple and calls `setState()` each tick. The accelerometer stream samples every 50ms and can also call `setState()`.

### Root-cause assessment

The nested scrollable inside a sliver scrollable makes two viewports/gesture recognizers participate where one should own vertical movement. It also complicates scroll extent calculations because the inner scroll view is placed inside a `SliverToBoxAdapter`. Meanwhile the 820dp fixed canvas is considerably taller than many visible sheet viewports, so users must traverse a long decorative region before reaching the explanation/footer. Per-frame parent `setState` rebuilds the scroll subtree during drag and fling. This combination is the most evidence-backed code-level cause of poor bottom reach / apparent sticky scrolling and jank. It is **not** a proven single-line bug until reproduced on the target device, font scale, navigation mode, and sheet expansion state.

### Redesign

1. Make the host `CustomScrollView` the sole vertical scroll owner. Refactor the page into a sliver body (or a plain `Column` without its own scroll view) while retaining the shared settings container and parent scroll controller.
2. Replace the 820dp canvas with a compact swatch grid grouped by hue or a simple grid; each swatch must have a 48x48dp semantic target, accessible name, selected state, and non-color-only check indicator.
3. Put a live, static preview above the grid (surface, text, primary action, widget accent) and apply on selection with a clear confirmation/undo. Label color name and current state in semantics.
4. If aquarium motion is retained, make it a bounded optional preview below controls, pause offstage/inactive, honor system reduced motion, avoid accelerometer permission/collection until explicitly enabled, and repaint only the `CustomPainter` using a `Listenable`/`repaint` rather than rebuilding the settings tree.
5. Keep bottom content safe with `SafeArea(bottom: true)` or padding tied to the actual viewport’s `MediaQuery.padding.bottom`; ensure keyboard insets and large text do not clip the apply/close interaction.
6. Acceptance: reach last option and footer with both gesture and 3-button navigation, expanded and collapsed sheet, 1.0/1.3/2.0 font scale, landscape/small screen, reduced motion on/off, TalkBack focus, light/dark/AMOLED; no nested vertical scroll and no frame-rate regression during a 10-second preview.

## 6. History sheet audit

### What is working in its design

The implementation has persistent scroll state, a list/calendar view switch, compact density, date selection, filtering, category consolidation, in/out session grouping, notes/media/checkpoints, editing and deletion, goal and insights navigation, empty-state actions, plus a `PopScope` path for nested navigation. This is a strong foundation and substantially more than a static list.

### Gaps / proposals

- **Information hierarchy:** multiple top controls (goals, search, more, view mode, consolidation, filter chips) compete. Put the primary search affordance beside title; make view mode and filters one clearly named “View”/“Filter” tool group; show active filter count and a single reset action.
- **History retrieval:** keep “all moments” default chronological. Add optional date headings that remain easy to scan and a simple “On this day” entry point only if it does not introduce notification pressure. Search should accept query + date + type/tag in one composed state.
- **Previews:** show timestamp, category/session context, first note lines, and media indicator with truncation, not a stack of equally prominent cards. Keep decorative card treatments subordinate to scannable chronology.
- **Gestures:** make swipe actions discoverable and reversible (edit/archive/delete with confirmation/undo); do not make pinch-to-density the only route to compact mode. Pinch gesture should not preempt calendar zoom or system magnification.
- **Sheet behavior:** avoid the ambiguity of a browse-heavy history experience living entirely in a transient modal. Consider a full-height route-style destination with native Android back and a persistent top bar; retain a quick sheet entry only if users benefit from it.
- **Empty/error/loading:** distinct empty database, no matching filters, no indexed notes, corruption/recovery, and permission/attachment unavailable states. Explain the next action and preserve filters when editing then returning.
- **A11y:** ensure each card has one meaningful combined semantic label, swipe actions have accessible alternatives, date headings are headings, controls meet minimum target, and large text expands instead of ellipsizing key labels.

## 7. iOS-inspired patterns translated for Android

Use Apple’s principles (clarity, deference, depth, consistency) rather than literal UIKit imitation. The app already uses Inter, Cupertino icons, rounded cards/sheets, haptics, and custom transitions; refine restraint and platform semantics.

| Reference design | Current NoteKar implementation | Gap | Proposed improvement / requirements |
|---|---|---|---|
| Navigation bars: clear title, contextual leading/trailing actions, stable hierarchy | Custom `AppSheet` header and large titles; custom nested settings stack | Dense tool clusters and sheet used for substantial browsing | Establish one title/action contract: back/close at leading edge, no more than two high-value actions, dynamic large title only for long lists. Android back/predictive back must mirror toolbar back. |
| Tab bars: persistent top-level destination navigation, not action buttons | Home is clock-first; history/settings arrive through sheets/menus | Top-level structure is hard to infer, especially as feature count rises | Test a small bottom navigation only if user research validates 3–4 persistent destinations (Capture, History, Insights, Settings). On Android use Material `NavigationBar`, support back stack/state preservation, and do not imitate iOS translucent tab bar blindly. |
| Resizable sheets with detents and grabber | Custom `AppSheet`, docked and draggable, with nested route content | Custom drag and nested scroll interaction may conflict; static sizing in settings | Use Android modal bottom sheet semantics with explicit half/expanded states where valuable, `DraggableScrollableSheet`/coordinated controller, grabber semantics, and predictable scroll-to-expand behavior. Full-page tasks should be routes. Apple’s HIG explicitly recommends detents/grabber and warns sheets are temporary rather than navigation containers ([HIG: Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets)). |
| Search field integrated near content or as a dedicated search route | History has search action; settings has dedicated settings search; separate note search dialogs | Search experiences fragmented by scope and unclear from UI | Build one global “Find” destination with recent queries and scopes, plus contextual history filters. Search-as-you-type, clear button, keyboard focus on direct search, and preserve origin after dismissing. ([HIG: Search fields](https://developer.apple.com/design/human-interface-guidelines/search-fields), [HIG: Searching](https://developer.apple.com/design/human-interface-guidelines/searching)). |
| Grouped settings, concise labels and secondary descriptions | Numerous settings pages and rows; several explanatory paragraphs | Taxonomy and terminology have grown; some descriptions are promotional/verbose | Maintain grouped sections, concise title + optional one-line consequence, explicit current value, and consistent switch/row placement. Keep irreversible data actions separate. |
| Lists: scannable rows, appropriate separators, clear selection | Timeline cards, grouped session cards, calendar view, custom density | Many card styles and custom gestures raise scanning/reliability cost | Establish 2–3 timeline row templates with consistent timestamp, title/preview, category, attachment and overflow. Use separators and color sparingly; expose actions by context menu and explicit controls. ([HIG: Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables)). |
| Context menus and swipe actions as secondary, discoverable actions | `nk_anchored_context_menu`, swipeable cards and long press helpers | Gesture-heavy actions may lack visible alternatives | Every swipe/long press action must have an accessible explicit menu alternative, haptic subtlety, and undo for deletion. Avoid hiding primary editing in gestures. |
| Typography: semantic scale and adaptable text | Inter font and extensive custom typography/tokens | Existing `largeText` wraps with `MediaQuery`; many custom small label styles exist | Enforce semantic TextTheme styles, dynamic scaling (no hardcoded `textScaleFactor` suppression), tabular figures on clock/stats, contrast checks for `text3`, and localization expansion. |
| Blur/material depth: use hierarchy and preserve legibility | `Glass`, blur and translucent surfaces widely configurable | Blur can cost GPU/battery and reduce contrast; broad use makes every surface compete | Reserve blur for a small number of overlays/navigation surfaces; honor reduce-transparency, use opaque fallback, profile low-end, AMOLED, and ensure text contrast over dynamic content. |
| Motion: purposeful state transition and user control | animated home, sheets, aquarium and transitions with reduceMotion preferences | Several continuous animations can distract and compete with scrolling | Motion should confirm selection, explain spatial change, or provide feedback; no ambient animation in reading/editor by default. Honor system setting and stop offscreen. |
| Notifications / widgets: system-native, glanceable and user-controlled | Extensive native widgets, notifications, tiles, overlay/bubble service | Their value and lifecycle cannot be inferred from code compilation; high permission footprint | Keep content generic on lock screen, make widgets intentionally stale-tolerant, offer settings links, request permissions in-context, and document OEM restrictions; validate on supported API/device matrix. |

## 8. Feature/workflow lifecycle findings

| Workflow | Evidence / state boundary | Audit verdict and edge cases to verify |
|---|---|---|
| Moment capture | Home and several native capture entry points; persisted by `MomentRepository`; IN/OUT and single semantics | Strong core. Verify duplicate taps, clock drift/future timestamp rules, paired-session gaps across midnight, activity category changes mid-session, process death, and transaction failure feedback. |
| Note/media editing | Multiple note editors, previews, media storage, markdown, note/tag update callbacks | Fragmented surface; ensure draft is not lost on sheet drag/back, attachment cleanup occurs only after successful save, and broken file path is surfaced without crashing. |
| History review | Memoized timeline items, calendar, filters, persisted scroll/density | Strong function, overloaded interaction. Verify preserved scroll after filter, edit, calendar switch, nested goals, delete/undo, and empty search. |
| Search | Separate search index/filter services | Verify whether query hits note contents vs tags/category and whether index reconciles after rename/restore/import. Large dataset and Unicode normalization not tested. |
| Reminders | Flutter settings and `ReminderReceiver`/alarm integration | Static declarations exist; no proof of delivery timing. Check exact-alarm denied/revoked, notification permission denied, reboot, timezone/DST, device idle, force-stop (alarms do not restart a force-stopped package), and duplicate schedules. |
| Widgets | Several providers with own XML size constraints | Static existence only. Verify cross-process preference consistency, update trigger after capture/edit/delete, resizing, launcher differences, no isolate dependency, and bitmap/RemoteViews limits. Android’s docs state periodic updates have a 30-minute minimum and recommend balancing update cost ([App widgets](https://developer.android.com/develop/ui/views/appwidgets/advanced)). |
| Notification actions/live timer | Native services/channels/actions and foreground service | Must remain compliant with Android 13 notification permission and current FGS rules; a foreground service still requires notification behavior even where notification permission is denied ([Android notification permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission)). Verify channels, action `PendingIntent` identity and security, API 33+ runtime permission, and API 34+ special-use FGS declaration policy. |
| Floating bubble | Overlay and foreground service permissions, tile/receiver/service files | Cannot assume Android “bubble” API equals custom overlay. Verify overlay settings return, OEM kill, FGS startup background restrictions, accessibility/drag targets, orientation, multi-window, and guaranteed stop path. Use only as opt-in. |
| Export/import/recovery | JSON/CSV/vault code, migration services, Isar repository; vault constants include 100,000 PBKDF2 iterations, 16-byte salt, 12-byte nonce, 32-byte key, 16-byte tag | Cryptographic parameters are statically consistent with stated floor/format. However implementation is custom pure-Dart AES/GCM/PBKDF2 code: requires independent known-answer vectors, tamper tests, malformed-size and iteration DoS bounds, and formal review before making a “zero knowledge” or strong cryptographic assurance. Import permits iteration values >=1 per code, so malformed/weak foreign vault parameters are accepted for decryption; validate format lengths and cap work. |
| Lifecycle/settings | App initialization starts preferences, media, adaptive/device health, workmanager, repository; Android channels | Multiple asynchronous startup services can fail independently. Verify one failed optional initializer never blocks capture; permission revocation while resumed; lock re-auth on resume; and settings persistence errors are shown. |

## 9. Productivity, psychology, and genuine user feedback

### Behavioral audit

- **Capture friction:** tap-on-clock and native quick surfaces are differentiators; preserve an instant “timestamp only” path. Do not force category, mood, title, prompt, or streak decision before saving. Add note and category afterward as optional enrichment.
- **Consistency:** reminders and streaks can help some people and shame others. Let users choose cadence, quiet hours and “not today”; do not reset a visible score after a missed day. Support irregular, event-driven journaling as valid.
- **Decision load:** current surface contains many settings and product modes. Defaults should support one clear capture and one clear review path. Hide complexity progressively, not behind a maze of category-specific settings.
- **Review value:** history/calendar, tags, full-text search and export directly support future retrieval; prioritize these over prediction/gamification. Always let users understand why a day/session/insight appears.
- **Psychological safety:** private writing should not be graded, compared, or turned into diagnostic conclusions. Analytics should be local, optional and descriptive. No manipulative streak loss, artificial urgency, or guilt copy.
- **Accessibility:** support screen reader, external keyboard, switch/Voice Access, large text, high contrast, reduced motion/transparency, motor-friendly targets and color-independent state.

### Research evidence (anecdotal signals, not representative studies)

Community posts and app reviews were used only to identify recurring *questions* worth validating, not to claim prevalence:

- Reddit users ask for a low-friction, minimalist writing surface and export/search that will remain useful over years; the thread also includes explicit concern that managing a journaling system can become work ([r/digitaljournaling: choosing a format](https://www.reddit.com/r/digitaljournaling/comments/1s09fll/which_format_or_app_to_store_my_journals/), [r/iosapps: minimalist journal discussion](https://www.reddit.com/r/iosapps/comments/1t4qacl/i_spent_8_years_rebuilding_my_minimalist/)).
- A user in a journal-app community reported a data-loss/account-access experience and asked about restoration; this illustrates why recoverability and export tests matter, but is one account and not evidence of a platform-wide failure ([r/journal_it: restore data](https://www.reddit.com/r/journal_it/comments/1u1349e/plz_help_me_to_restore_my_data/)).
- The Google Play Day One listing includes a review complaining that mobile search cannot locate a phrase *within the opened note*, and another review describing editor-selection/formatting pain (with developer response on the latter). Treat these as specific UX reports, not proof of overall quality ([Day One Google Play reviews](https://play.google.com/store/apps/details?id=com.dayoneapp.dayone)).
- Reddit posters explicitly request tags/date/word search, backups, privacy, and cross-device writing; these are qualitative signals only ([r/digitaljournaling: app recommendations](https://www.reddit.com/r/digitaljournaling/comments/1xx1038/i_want_to_switch_to_a_digital_journal/), [r/digitaljournaling: free journal app](https://www.reddit.com/r/digitaljournaling/comments/1sfvq2y/can_someone_recommend_a_free_and_decent/)).

**Product hypothesis:** Notekar should compete on capture-to-retrieval continuity (timestamp → context → later search), not on a larger feature count. Validate through 5–8 moderated sessions, including users who abandoned journaling, observing first capture, retrieval of a past event, export/restore confidence, and reminder opt-in choices.

## 10. Competitor comparison and positioning

| Product | Relevant public strengths | Trade-off / competitor evidence | NoteKar opportunity |
|---|---|---|---|
| Apple Journal | Suggestions, multiple journals, share-sheet capture, home-screen shortcuts, audio, date/calendar review, search/filter/bookmark; privacy/settings controls are documented by Apple ([write and capture](https://support.apple.com/guide/iphone/write-in-your-journal-iph9824e83ce/ios), [search entries](https://support.apple.com/en-euro/guide/iphone/iph6257be047/26/ios), [settings](https://support.apple.com/en-mide/guide/iphone/iphf965002cf/ios)). | Apple-device ecosystem and suggestions depend on platform/service conditions; less focused on Android chronometer/session logging. | Beat it on Android capture speed, transparent local storage, data portability, and time-session context—not imitation of suggestions. |
| Day One | Mature journaling identity, rich media, templates/prompts, search/tag/calendar, lock, exports, cross-platform and optional encryption/backup options per its product listing ([official app page](https://dayoneapp.com/), [Play listing](https://play.google.com/store/apps/details?id=com.dayoneapp.dayone)). | Feature tiers and sync/backup model create cost/trust choices; Google Play review evidence reports specific mobile search/editor gaps. | Focus more tightly on rapid time logging and offline local-first operation with honest backup wording. Avoid claiming superiority in broad journaling/media without testing. |
| Google Keep | Extremely quick capture, lists, labels, reminders, shared notes and searchable content; official help documents filtering by labels, types, URLs, images, and colors ([Keep search help](https://support.google.com/keep/answer/2888263?co=GENIE.Platform%3DDesktop&hl=en)). | General-purpose sticky-note model, not an intentional chronological journal or paired time log. | Offer a chronology, IN/OUT session semantics, optional reflection and durable export while keeping the rapid capture threshold low. |
| NoteKar | Clock-centered time/moment capture, typed moment model, local repository and many Android entry points. | Product identity obscured by extensive side modules, elaborate branding and privacy copy contradiction. | Make time-aware personal history the product spine; maintain an explicit offline-network map and a recoverable, portable data story. |

No competitor was installed or hands-on tested in this audit. Feature comparison is based on official product/help pages and current Play listing, not interaction benchmarking.

## 11. Technical architecture, performance, and Android integration

### Architecture / maintainability

- Flutter UI is organized into `screens/`, `dialogs/`, `widgets/`, `services/`, `utils/`, `models/`, `controllers/`, and generated localization. Persistence centers on Isar with SharedPreferences, legacy Hive migration, trash database, media store, and native method channels.
- Positives: repository abstraction exists; migrations/recovery are explicit; domain models sanitize/validate some fields; services centralize settings and media; design tokens/components exist; many targeted tests exist.
- Risks: navigation/state is heavily callback-driven across a very large `SettingsDialog` and home widget; duplicate preference keys/migration bridges can drift. The app has many custom one-off components and product subsystems. Consider inventories/contracts, not a wholesale architecture rewrite.
- `MomentRepository.initialize()` catches native DB opening failure and attempts recovery/quarantine. This is valuable but a corruption recovery path must be tested with snapshots and proven non-destructive. Audit should verify successful rollback/atomic replacement and user-visible recovery summary.
- Dependencies include `hive`, `isar`, Flutter localization, sensors, device info, quick actions, crypto, secure storage, HTTP, intl, image picker, workmanager, qr, scanner, plus dev generator/build tools. No license metadata review was completed; do not state compliance. `flutter pub outdated` did not return due CLI hang.

### Performance risks (source-based, not profiled)

- Accent page performs whole-subtree `setState` from an animation tick and accelerometer events; custom painter builds a sampled wave path across width and animates 20 fish. This is the clearest avoidable continuous work hotspot.
- Home clock/timer and live notification are expected to update frequently; verify only the digits/affected surface rebuild, using profile-mode frame timings on 60/90/120Hz devices.
- Widespread blur/glass/custom painter surfaces may increase GPU and memory cost; profile low-end hardware, reduce-motion/transparency path, and heat/battery during idle.
- Timeline correctly uses `CustomScrollView`/sliver structure in history; verify stable keys and avoid rebuilding whole cached timeline on every note change.
- Workmanager periodic analytics backup should be inspected for actual necessity, cadence and wakeup cost; user-facing copy says analytics are on-device, but background registration itself must be visible/controllable if it performs recurring work.

### Android manifest and platform

Main manifest declares `INTERNET`, `RECORD_AUDIO`, `CAMERA`, `VIBRATE`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, `WAKE_LOCK`, `REQUEST_INSTALL_PACKAGES`, `SYSTEM_ALERT_WINDOW`, foreground service and special-use FGS, legacy storage through API 28, and package usage stats. This is a broad permission set. CAMERA/audio are plausible for capture, overlay for bubble, usage stats for wellbeing, install packages for in-app update, and exact alarm for reminders; each should have an in-app feature mapping, optionality, revocation/fallback test, and store-policy review. In particular, justify `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` and `REQUEST_INSTALL_PACKAGES` narrowly, and distinguish exact vs inexact reminder need.

The source declares boot receivers and non/exported internal components; dynamic receivers are in `MainActivity` and must be individually checked for Android 13+ flags. A broad `rg` scan was not enough to certify all registrations. Inspect merged manifests in release build, not only source manifest. Android 13+ requires runtime notification permission for non-exempt notifications; fresh installs targeting modern APIs may not get exact-alarm access automatically; exact alarms should be limited to genuinely exact user-facing requirements ([notification permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission), [exact alarms](https://developer.android.com/develop/background-work/services/alarms), [Android 14 exact-alarm change](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms)).

Widgets are RemoteViews-based Kotlin providers and have size-specific XML metadata. Android home widgets are host-controlled, resized differently across launchers, and periodic updates are constrained; source existence does not prove timely refresh. Test updates on user action and app data changes, make UI flexible across size buckets, and avoid excessive full updates ([advanced widget update guidance](https://developer.android.com/develop/ui/views/appwidgets/advanced), [widget overview/resizing](https://developer.android.com/develop/ui/views/appwidgets/overview)).

Floating overlay and special-use foreground service need a clear user value and lifecycle assurance. Users can deny overlay; Android limits some background service starts; force-stop and OEM power managers affect scheduling. There is no source-only basis to claim a guarantee across reboot, process kill, and vendors.

### Security / privacy / legal documentation

- **Network behavior:** Main manifest’s INTERNET permission contradicts `SECURITY.md`’s explicit claim that it is absent. Update metadata, notices/bulletins and remote images are identifiable request flows in code. Website links and user-opened note links are distinct from app-initiated fetches. Produce a data-flow table with endpoint, trigger, payload/metadata, cache, and opt-out before calling the app air-gapped.
- **Backup:** `allowBackup=true`; `backup_rules.xml` includes shared preferences and excludes Flutter preference files, while `data_extraction_rules.xml` includes files in device transfer but only preferences for cloud backup. Comments claim DB/key private/local, but verify actual Isar/media storage domains and Android-version behavior. Data loss risk is high if users believe device transfer includes their records when it does not.
- **Vault:** static constants are PBKDF2-HMAC-SHA256 100,000; 16-byte salt; AES-256-GCM; 32-byte key; 12-byte nonce; 16-byte tag. Parameters match project’s declared baseline. Do not call it “zero-knowledge” because it is a local export format and no cloud protocol exists here. Custom cryptographic primitives merit independent audit and well-known test vectors.
- **Lock/security:** Android app lock/channel and Flutter secure storage are present; verify lock on process resume, notification redaction, backup exclusion, biometric fallback, app task snapshots, and PIN rate limiting.
- **Legal:** `PRIVACY_POLICY.md` acknowledges GitHub release metadata/bulletin access, while README calls it fully offline and SECURITY says no INTERNET permission. `TERMS.md` says local backups, but Android auto-backup can be enabled. Clarify these scopes, retention, data deletion (uninstall vs export/trash), third-party endpoints, and no recovery guarantee. Legal copy should receive counsel review; this audit is not legal advice.
- **License / repository:** MIT license, contribution guide, code of conduct, issue/PR templates, CI, CodeQL and dependency review workflows exist. README is long, uses superlative/product-theory language, shows many feature claims and privacy assertions needing verification; some encoding in terminal renders mojibake (could be terminal encoding, inspect actual bytes before calling file corruption). `doc/` and root already have multiple overlapping audit/plan/design documents—consolidate after verifying canonical ownership, do not delete them during this audit. `.gitignore` excludes `*AUDIT*.md`; exceptions were added for the three requested `docs/NOTEKAR_*.md` deliverables.

## 12. Confirmed issues vs risks

### Confirmed (static)

- Manifest contains `android.permission.INTERNET`; `SECURITY.md` says production manifest has no Internet permission.
- Actual code contains user-facing HTTP calls to update/release metadata, bulletins/notices and remote images; privacy wording does not provide one unified endpoint/data inventory.
- Accent page nests a `SingleChildScrollView` under the parent settings `CustomScrollView`/`SliverToBoxAdapter`; uses fixed 820dp canvas; updates parent state each animation tick and on accelerometer samples.
- System backup is enabled and includes different domains for cloud backup and device transfer; the actual inclusion of database/media must be verified against generated/merged manifests and runtime.
- Project test files and CI list formatter, analyzer, tests, Kotlin compile, debug APK build, but those checks were not run as CI here.
- Local source-only verification: direct `dart format` processed 323 files, changed 0; direct `dart analyze --fatal-infos --fatal-warnings` reported no issues. Flutter wrapper checks hung before output; test suite not run.

### Risks that require runtime evidence

- Accent sheet bottom reach under gesture vs three-button nav; scroll recognizer conflict, text scale, keyboard, orientation and content clipping.
- Reminder delivery after denied/revoked exact alarm, notification permission denied, reboot, Doze, app force-stop, OEM task killers and timezone changes.
- Widget refresh correctness, configuration and resizing across Pixel/Samsung/third-party launchers and process suspension.
- Bubble overlay start/stop, permissions, API-level FGS restrictions, process death and reboot.
- Isar recovery success, backup/restore inclusion and attachments across Android upgrade/device transfer.
- Full a11y, contrast, reduced motion and visual consistency across light/dark/AMOLED.
- Cold startup, time-to-first-capture, large timeline scroll, battery/heat from continuous animation/workmanager, and long-entry handling.

## 13. Design system recommendations

See [`NOTEKAR_DESIGN_SYSTEM.md`](NOTEKAR_DESIGN_SYSTEM.md) for implementation-ready direction. Summary:

1. Define canonical content hierarchy: **Capture → Today → History → Find → Settings**.
2. Use a semantic type scale, dynamic type, tabular numerals only for changing time/quantitative values, and cap display typography in dense utility rows.
3. Use a spacing grid based on 4dp increments, consistent 16dp screen gutters, 16dp cards and 24–28dp sheet tops only where supported by shape tokens.
4. Use neutral surfaces; reserve accent for selected/current/primary action. Require contrast independent of hue and a check/label for selections.
5. Consolidate row/card templates and touch-target wrappers. Primary targets 48dp; compact toolbar exceptions only with surrounding hit area.
6. Default to opaque/translucent-lite backgrounds; blur is an opt-in accent rather than universal surface treatment.
7. Use short transitions (roughly 150–250ms) for state changes; no perpetual movement in reading/writing flows; honor system and in-app reduced motion/transparency.
8. Every component needs states: default, pressed, focused, selected, disabled, loading, empty, error, and high text scale; semantic label/value/hint/role.

## 14. Prioritized roadmap

Detailed task IDs, owners-by-discipline, files, risks, complexity, dependencies, and acceptance criteria are in [`NOTEKAR_IMPROVEMENT_ROADMAP.md`](NOTEKAR_IMPROVEMENT_ROADMAP.md). First priorities:

1. **P0:** reconcile network/privacy/backup claims with actual app behavior; determine exact set of user data backed up/transferred; define threat model and cryptographic verification; execute full CI/test gate and a supported-device smoke matrix.
2. **P1:** make accent color page one-scroll-owner, accessible, compact and low-rebuild; simplify capture/history/search architecture; unify navigation and settings taxonomy.
3. **P1:** deliver tested reminder/widget/overlay lifecycle behavior and graceful permission-denied states.
4. **P2:** redesign hierarchy/copy and restraint in visual effects; create reliable, indexed historical search; improve export/restore experience.
5. **P3:** validate product hypotheses with users before introducing more automation, AI, social comparison or gamification.

## 15. Testing and acceptance gate

Do not claim feature correctness from compilation alone. Use the existing project gate and add targeted cases before fixing/expanding a feature:

- `dart format --output=none --set-exit-if-changed lib/ test/`
- `flutter analyze --fatal-infos --fatal-warnings`
- `flutter test`
- `.\scripts\verify.ps1` and Kotlin compile/debug build after relevant changes (not run in this audit).
- Widget/UI: viewport sizes 320dp width to tablet, font scales 1.0/1.3/2.0, landscape, keyboard, gesture and 3-button navigation, Android back/predictive back, TalkBack, Voice Access, high contrast, reduced motion/transparency; light/dark/AMOLED screenshots.
- Storage: fresh install, upgrade fixture from each supported schema era, interrupted write, corrupt primary and snapshot recovery, duplicate import, backup/restore to second device, delete/trash/restore, attachment orphan checks.
- Android integration: API 26/28/31/33/34/35/36; notification denial; exact alarm allowed/denied/revoked; reboot; Doze; battery optimization; app process death and force-stop; overlay denied; widget resize/reconfigure; launcher variation; install/update rollback.
- Performance: profile release/profile build for startup-to-first-capture, 10-minute idle, 60/120Hz home clock and accent preview, history scroll at 1k/10k entries, memory after media previews, and battery use of recurring work.

## 16. Long-term vision

NoteKar should become the most trustworthy way on Android to turn small moments into a useful account of how a day unfolded. The product loop is intentionally small: capture in one gesture, add meaning only when wanted, find the record later, and retain/export it confidently. The premium quality comes from calm hierarchy, predictable Android behavior, durable data ownership, honest privacy boundaries, and fast retrieval—not from a larger number of screens, awards, animations, or AI claims.

## Sources

- Apple HIG: [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets), [Search fields](https://developer.apple.com/design/human-interface-guidelines/search-fields), [Searching](https://developer.apple.com/design/human-interface-guidelines/searching), [Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables), [Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars).
- Apple Journal: [Write and capture](https://support.apple.com/guide/iphone/write-in-your-journal-iph9824e83ce/ios), [Search entries](https://support.apple.com/en-euro/guide/iphone/iph6257be047/26/ios), [Settings and suggestions privacy](https://support.apple.com/en-mide/guide/iphone/iphf965002cf/ios).
- Android: [Notification runtime permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission), [Exact alarms](https://developer.android.com/develop/background-work/services/alarms), [Android 14 exact alarm change](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms), [Widget update guidance](https://developer.android.com/develop/ui/views/appwidgets/advanced), [Widget sizing](https://developer.android.com/develop/ui/views/appwidgets/overview).
- Competitors: [Day One product](https://dayoneapp.com/), [Day One Play listing/reviews](https://play.google.com/store/apps/details?id=com.dayoneapp.dayone), [Google Keep search](https://support.google.com/keep/answer/2888263?co=GENIE.Platform%3DDesktop&hl=en).
- Community examples (anecdotal): [search/export/minimalism discussion](https://www.reddit.com/r/digitaljournaling/comments/1s09fll/which_format_or_app_to_store_my_journals/), [minimal journal discussion](https://www.reddit.com/r/iosapps/comments/1t4qacl/i_spent_8_years_rebuilding_my_minimalist/), [restore question](https://www.reddit.com/r/journal_it/comments/1u1349e/plz_help_me_to_restore_my_data/), [switching and privacy discussion](https://www.reddit.com/r/digitaljournaling/comments/1xx1038/i_want_to_switch_to_a_digital_journal/).
