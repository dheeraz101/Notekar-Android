# NoteKar Design System Direction

This is a product-level refinement proposal based on the current Flutter implementation and existing project tokens. It is not a replacement for [`DESIGN_SYSTEM.md`](../DESIGN_SYSTEM.md) or [`doc/DESIGN_SYSTEM_AND_ARCHITECTURE.md`](../doc/DESIGN_SYSTEM_AND_ARCHITECTURE.md); reconcile those sources before migrating code.

## Product principle

**A calm, private time-and-moment journal.** The interface should make it effortless to record now and rewarding to understand later. Apple-inspired qualities mean clarity, purposeful space, considered motion, and coherent hierarchy—not copying iOS controls. Keep Android system navigation, back behavior, touch conventions, widgets, notifications, and dynamic color expectations intact.

## Information hierarchy

1. **Capture:** clock/timestamp action, always reachable; optional context comes after saving.
2. **Today:** what has happened, active session, and one concise review affordance.
3. **History:** chronological records with predictable date navigation.
4. **Find:** one searchable index for text, category, date, tag and record type.
5. **Settings:** grouped by the user’s task, not internal implementation subsystem.

Do not add persistent navigation destinations until research validates their use. If three or more destinations are proven important, use Android Material `NavigationBar` semantics and preserve independent navigation state.

## Typography

- Keep Inter as the bundled product family; use Android system fallback for unsupported glyphs and ensure localized fonts render correctly.
- Define semantic styles once: display (home clock only), page title, section title, body, supporting body, label, caption. Do not set bespoke sizes/letter spacing throughout each screen.
- Body copy should remain comfortably readable (target 16sp where possible); captions must not carry essential instructions. Support system font scaling with wrapping and vertical growth.
- Use tabular numerals for changing clocks, durations, counts and aligned metrics; do not force tabular numerals on prose.
- Avoid all-caps instructions as the main description. Sentence case, direct verbs, and short labels are preferred.

## Spacing and geometry

- Use a 4dp base grid; common steps 4, 8, 12, 16, 20, 24 and 32dp.
- Screen gutters: 16dp compact phone; adaptive gutters for larger width.
- Cards: 16dp internal horizontal padding and consistent 16dp corner treatment from the canonical token system.
- Sheets: one canonical top radius and safe-area policy; use 24–28dp only where existing shape token and visual QA support it.
- Controls: minimum 48×48dp interactive area. Smaller visual icon is allowed inside the target, not a smaller hit box.
- Avoid stacks of nested rounded cards. Every border, shadow, blur and elevation must communicate grouping or hierarchy.

## Color and theme behavior

- Keep semantic roles (background, surface, elevated surface, primary text, secondary text, divider, primary action, destructive, success, warning, focus) rather than selecting colors ad hoc.
- Accent is a highlight for active selection and primary action—not every icon, border, glow and data point at once.
- Provide light, dark and AMOLED variants through the same roles. In AMOLED, use true/near-black backgrounds where intended while preserving card separation and focus indication.
- Never encode state by hue alone. Pair selected colors with checkmark/outline and spoken name; pair status with icon/text.
- Verify contrast for every accent on each theme; do not permit arbitrary accents to become text color without contrast correction.
- If dynamic Android system colors are offered, make it a separate choice and preview the effect; do not silently override a user-selected accent.

## Surfaces and materials

- Prefer opaque surfaces for settings, editors, history rows and forms.
- Use translucency/blur only for small overlays where seeing context beneath is useful. Respect reduced transparency, provide a solid fallback, and profile GPU/battery on lower-end devices.
- Keep long-form text on stable, high-contrast surfaces. Never place note content over animation or moving media.
- Standardize modal vs navigation intent: a sheet is a brief task or choice; history/settings subpages that need deep browsing should behave like a coordinated full-height route within the app shell.

## Motion, haptics and gesture

- Short transitions (about 150–250ms) for tap feedback, selection and navigation; use consistent easing from existing tokens.
- Avoid perpetual animation in writing, settings, and history. Pause decorative animation when offstage; honor system reduce-motion plus in-app control.
- Haptics confirm selection or completed action only. Never use a strong haptic for routine browsing.
- Gestures supplement visible actions. Every swipe, long-press, pinch or edge gesture has an explicit accessible alternative and must not steal Android back or scroll behavior.
- For sheets, coordinate drag-to-expand with child scrolling; only one vertical scroll owner per content region.

## Component contracts

| Component | Required contract |
|---|---|
| Primary capture button | Label conveys action; 48dp+ target; idempotent rapid taps; immediate local feedback; works with screen reader and keyboard. |
| Timeline row | Timestamp + type/category + optional note/media preview; stable key; explicit overflow alternative to swipe; selection not color-only. |
| Search field | Scope placeholder, clear action, live query state, keyboard behavior, empty/loading/error results, filter reset. |
| Setting row | One action per row; title, optional concise consequence/current value; switch only for binary state; full row hit target; no hidden explanatory jargon. |
| Sheet | Grabber semantics if draggable; clear close/back; safe area; coordinated scroll; keyboard insets; content remains reachable. |
| Color swatch | At least 48dp target; visible and semantic name; selected marker; high contrast outline; preview independent of color perception. |
| Empty state | Explain what is absent and why; one relevant next action; no guilt copy or decorative illustration dominating. |
| Destructive action | Specific consequence, explicit confirmation when irreversible, undo where possible, never rely on swipe alone. |

## Copy style

- Prefer “Log a moment,” “Add a note,” “Find entries,” “Pause reminders,” “Export a backup.”
- Avoid pseudo-scientific promises (“intelligence,” “risk radar,” “predictive” insights) unless metric definitions, limits and evidence are shown.
- Avoid status/gamification language that grades a person’s private behavior. No guilt, urgency, streak-loss or coercive permission copy.
- State privacy accurately: “Your entries are stored on this device. Some optional update and notice screens connect to public services.” Replace the latter only after endpoint inventory confirms it.

## Accessibility and QA checklist

- TalkBack role/name/value/hint; logical traversal; headings and dates marked; announcements for save/error/selection.
- 48dp touch target and spacing; visible focus; keyboard and switch/Voice Access operation.
- Text scale 1.0, 1.3 and 2.0; narrow width, landscape and split/multi-window; no clipped essential labels.
- Contrast checked in light/dark/AMOLED for normal and disabled states; color never sole encoding.
- Reduced motion and reduced transparency both use respectful fallbacks; decorative animations pause when not visible.
- Test gesture navigation and three-button navigation, system bars, keyboard, predictive back, RTL and long localized strings.
- Screenshot compare home, history, editor, settings, accent picker and permission/error/empty states in all three themes.
