# EchoBug — UI/UX Modernization Plan

> **Status:** Analysis + Design Exploration complete. **Direction SELECTED (2026-07-16).**
> Chosen direction: **"EchoBug Signature" — Hybrid of A (M3 Expressive, base) + B (Studio Dark, audio
> identity) + G (Accessibility-first, rules)**, polished equally in **light and dark**. See
> [§9.9](#99-chosen-direction--echobug-signature-locked) for the concrete system and
> [§16](#16-decisions-locked--defaults) for the full decision log. Phases 0–8 are now finalized and
> ordered; implementation has **not** started (analysis/planning deliverable only).
>
> **Document type:** Source of truth for all future UI work. Every UI change MUST be checked against
> this plan first (see [§18](#18-implementation-rules)).
>
> **Scope:** Presentation layer only (`lib/presentation/**`, `lib/core/theme/**`). **No** changes to
> domain, data, services, DI, routing behavior, persistence, or the audio pipeline.
>
> **Prepared by:** UI modernization analysis pass. Last updated: 2026-07-16.
>
> **Companion:** [ui-visual-design-briefs.md](ui-visual-design-briefs.md) — AI-image-generator prompts for
> all 7 directions + per-screen high-fidelity mockup prompts for the selected direction. **Generate and
> approve visual concepts there before implementation begins.**

---

## Table of contents

1. [Executive summary](#1-executive-summary)
2. [Architecture understanding](#2-architecture-understanding)
3. [Current UI assessment](#3-current-ui-assessment)
4. [Screen-by-screen review](#4-screen-by-screen-review)
5. [Component review](#5-component-review)
6. [Performance review](#6-performance-review)
7. [Accessibility review](#7-accessibility-review)
8. [Design principles](#8-design-principles)
9. [Design exploration — 7 directions](#9-design-exploration--7-directions)
10. [Per-screen layout concepts (wireframes)](#10-per-screen-layout-concepts-wireframes)
11. [Reusable component strategy](#11-reusable-component-strategy)
12. [Design-system recommendations (tokens)](#12-design-system-recommendations-tokens)
13. [Implementation phases](#13-implementation-phases)
14. [Regression risks](#14-regression-risks)
15. [Testing checklist](#15-testing-checklist)
16. [Decisions locked + defaults](#16-decisions-locked--defaults)
17. [Acceptance criteria](#17-acceptance-criteria)
18. [Implementation rules](#18-implementation-rules)
19. [Future enhancements](#19-future-enhancements)

---

## 1. Executive summary

EchoBug is a **well-architected, offline-first audio-processing app** (Clean Architecture + Riverpod +
go_router + Hive CE + FFmpeg). The engineering foundation is strong; the **UI is functional but
visually generic** — essentially stock Material 3 with a single seed color.

**What is already good (build on it, do not disturb):**

- Clean Architecture with clear layer separation (`core / data / domain / presentation / services`).
- **Colors are 100% theme-driven** — zero hardcoded `Color(0x…)` / `Colors.*` in the presentation layer.
- **All ~97 spacer `SizedBox`es use the `Spacing` scale** — real design-token discipline already exists.
- Screens read `Theme.of(context).textTheme` (43 references) instead of inlining text styles.
- State/UI separation is clean; the audio-preview and dataset-batch controllers show mature lifecycle
  management (cancellation tokens, `ref.onDispose`, debounced draft auto-save).

**The real modernization opportunity is not "fix sloppy code" — it is:**

1. **A thin, generic theme.** `AppTheme` only customizes 4 components (`AppBar`, `Card`, `FilledButton`,
   `InputDecoration`). Everything else (`NavigationBar`, sliders, switches, `SegmentedButton`,
   `ListTile`, dialogs, snackbars, chips, other button types) and **all typography** falls back to raw
   M3 defaults with the default font. There is no radius, elevation, icon-size, or typography token layer.
2. **Zero motion.** No `AnimationController`, `Animated*`, `Hero`, `TweenAnimationBuilder`, or
   `CustomPainter` anywhere. The app is completely static — no transitions, no progress animation, no
   micro-interactions. The active-stage icon in Processing doesn't even spin.
3. **Zero responsiveness.** No `LayoutBuilder`, `MediaQuery`, `NavigationRail`, or breakpoints. The
   shell is explicitly "mobile-only" despite the SRS calling for a desktop two-pane / `NavigationRail`.
4. **Inconsistency across sibling screens.** Progress % typography differs (`headlineSmall` vs
   `displaySmall` vs `headlineSmall`); list styling differs (Home uses Cards, Profiles/History use plain
   `ListTile`s with different padding); cancel affordance differs (`TextButton` vs `OutlinedButton` vs
   none); state ownership differs (`Notifier` vs `setState`).
5. **Duplicated UI primitives + one dead screen.** Cover-art picker exists in **3** implementations;
   `LabeledSlider`/`FieldLabel`/`ProfileDropdown`/progress-header are duplicated; **`ProfileEditorScreen`
   is entirely dead code** (never imported/routed/tested) and contains a real double-cover-picker bug.
6. **Accessibility gaps.** Progress bars have no `semanticsValue`; status is conveyed by color alone in
   places; `dense` list tiles and one button type fall below the 48 dp touch target; raw exception
   strings (`$e`) are shown to users; fixed icon sizes don't scale with text size.
7. **UX friction.** Batch traps the user (no cancel + `PopScope` blocks back); several actions are
   fire-and-forget (duplicate/export); no unsaved-changes guard; "snackbar-then-pop" makes some success
   confirmations invisible; stream-level errors are unhandled on three run screens.

This plan preserves **all** behavior, architecture, and conventions. It proposes a **richer token
layer**, a **shared component library**, **tasteful motion**, **accessibility fixes**, **rebuild-scope
performance fixes**, and **7 fully-specified visual directions** to choose from — each with per-screen
layout concepts. **No visual direction is pre-selected.**

---

## 2. Architecture understanding

### 2.1 Stack & layering

| Concern | Choice | Notes |
|---|---|---|
| Language/SDK | Dart `^3.11.1`, Flutter (3.44.2+) | FVM configured (`.fvmrc`) |
| State mgmt / DI | `flutter_riverpod ^2.6.1` | `NotifierProvider`, `StreamProvider`, `Provider`, `.family`, `.autoDispose` |
| Routing | `go_router ^14.6.2` | `StatefulShellRoute.indexedStack`, 4-branch bottom-nav shell + pushed routes |
| Persistence | `hive_ce` / `hive_ce_flutter` | Offline-only; boxes for profiles/settings/history/recent/draft/user |
| Models | `freezed` + `json_serializable` | Immutable entities; codegen (`*.freezed.dart`, `*.g.dart`) |
| Audio | `ffmpeg_kit_flutter_new` (GPL) + `just_audio` | Native processing; preview playback |
| Misc | `file_picker`, `permission_handler`, `path_provider`, `share_plus`, `open_filex`, `logger`, `uuid` | |

**Folder structure (conventions to follow):**

```
lib/
├── core/           constants, di (bootstrap + providers), errors, logging, result, theme
├── domain/         entities (freezed), ports, repositories (interfaces), usecases
├── data/           models (Hive DTOs), mappers, repositories (impl), datasources, seed
├── presentation/
│   ├── app.dart            MaterialApp.router root
│   ├── router/             app_router.dart (Routes + GoRouter)
│   ├── shared/             cross-feature widgets (audio_file_card, cover_image_card, main_shell, user_avatar)
│   └── features/<feature>/ <feature>_screen.dart [+ _controller.dart + _state.dart]
└── services/       audio, auth, dataset, filesystem, maintenance, platform, profile
```

**Naming/structure conventions observed (must be preserved):**

- One feature folder per feature; screen file named `<feature>_screen.dart`.
- Controllers are Riverpod `Notifier`s named `<Feature>Controller` in `<feature>_controller.dart`; immutable
  state in `<feature>_state.dart` (used by home, dataset_batch, profile_wizard).
- Route path constants live in `abstract class Routes` (`app_router.dart`).
- Design tokens live in `lib/core/theme/app_theme.dart` (`AppTheme` + `Spacing`).
- Private view helpers are `_methods` returning `Widget`, or extracted private `Stateless/ConsumerWidget`s
  (`_StageRow`, `_ResultCard`, `_ProfileTile`, `_HistoryTile`).
- Result type: use cases return `Result<T>` (`.fold(onSuccess, onFailure)`); failures carry `.message`.

### 2.2 Navigation model

`StatefulShellRoute.indexedStack` with 4 branches → `MainShell` (bottom `NavigationBar`): **Home /
Profiles / History / Settings**. Pushed routes (root navigator): `processing`, `batch`, `datasetBatch`,
`login`, `editProfile`, and `profiles/edit[/:id]` → **`ProfileWizardScreen`**.

> **Key finding:** `ProfileEditorScreen` (`lib/presentation/features/profile_editor/profile_editor_screen.dart`)
> is **not referenced anywhere** — not imported by the router, not in tests, not linked from any screen.
> It is dead/orphaned code and a near-duplicate of the wizard. See [§4.6](#46-profile-editor-dead-code).

### 2.3 Theme baseline (as-is)

`lib/core/theme/app_theme.dart`:

- Seed color `#2E6CF6` (blue), `ColorScheme.fromSeed`, `useMaterial3: true`, light + dark.
- `themeMode` derived reactively from persisted `AppSettings.themeMode` (`app_providers.dart`).
- Component themes present: `AppBarTheme` (elevation 0, `centerTitle:false`, surface bg),
  `FilledButtonTheme` (`minimumSize: Size(0,52)`, radius 12), `CardTheme` (elevation 0,
  `surfaceContainerHigh`, radius 16), `InputDecorationTheme` (radius 12).
- `Spacing`: `xs=4, sm=8, md=16, lg=24, xl=32`.
- **Absent:** custom `TextTheme`, `NavigationBarTheme`, `SegmentedButtonTheme`, `SliderTheme`,
  `SwitchTheme`, `ListTileTheme`, `DialogTheme`, `SnackBarTheme`, `ChipTheme`, `FloatingActionButtonTheme`,
  `OutlinedButtonTheme` / `TextButtonTheme`, `ProgressIndicatorTheme`; and any radius/elevation/icon-size
  token scale, custom font, or motion/duration tokens.

---

## 3. Current UI assessment

### 3.1 Quantitative snapshot (presentation layer)

| Metric | Value | Read |
|---|---|---|
| Hardcoded `Color(0x…)` / `Colors.*` | **0** | Excellent — fully `ColorScheme`-driven |
| Spacer `SizedBox`es using `Spacing.*` | **97 / 97** | Excellent token discipline |
| Files bypassing `Spacing` entirely | **1** (`settings_screen.dart`, one `EdgeInsets.fromLTRB(16,16,16,4)`) | Minor |
| Inline `TextStyle(...)` uses | ~9 | Small but real (progress/stage labels, bold weights) |
| Inline `BorderRadius.circular(n)` | ~4 (values 4 and 12) | Off the card-radius-16 standard |
| `Animated*` / `AnimationController` / `Hero` / `CustomPainter` | **0** | No motion at all |
| `LayoutBuilder` / `MediaQuery.of` / `NavigationRail` | **0** | Not responsive |
| Components themed in `AppTheme` | **4** of ~15 relevant | Thin theme |
| Custom `TextTheme` | none | Default type scale + default font |

**Interpretation:** This is *not* a codebase with a hardcoding problem. It is a disciplined codebase
with a **generic visual identity and a thin token layer**. The modernization is about **identity,
hierarchy, motion, consistency, and reuse** — not cleanup of sloppy styling.

### 3.2 Cross-cutting problems (ranked)

1. **Generic Material identity** — nothing distinguishes EchoBug from a Flutter starter template; no
   brand expression, no audio-domain visual language (waveforms, meters, spectral motifs).
2. **Thin token layer** — no typography scale, radius, elevation, icon-size, or motion tokens; hierarchy
   depends solely on default `textTheme` variants.
3. **Duplication** — 3 cover pickers; duplicated `LabeledSlider`/`FieldLabel`/`ProfileDropdown`/progress
   header / result banner / confirm dialog / failure snackbar / async-state (loading/error/empty) trio;
   one entirely dead screen (`ProfileEditorScreen`).
4. **Inconsistency** — progress typography, list styling & padding, cancel affordance, state-ownership
   pattern, avatar radii (22/48/40), border radii (4/12/16) all vary screen to screen.
5. **Accessibility** — progress bars unannounced; color-only status; sub-48 dp targets (`dense`
   tiles, `OutlinedButton` without the 52 dp min height, `SegmentedButton` ~40 dp); raw `$e` shown;
   fixed icon sizes don't scale.
6. **Motion absence** — no transitions, no progress animation, no state-change feedback.
7. **UX friction & robustness** — batch traps the user; fire-and-forget actions; snackbar-then-pop;
   unhandled stream errors on run screens; no unsaved-changes guard; swallowed `AsyncValue` loading/error
   on profile dropdowns.

---

## 4. Screen-by-screen review

Legend — **Risk** = regression risk of redesigning this screen (Low/Med/High). All line references are
to the current working tree.

### 4.1 Home — `features/home/home_screen.dart` (+ `home_controller.dart`)

**Purpose:** Primary entry — pick a voice file, choose a profile, Preview or Apply; shows recent files and
app-bar shortcuts to Batch / Dataset Batch.

**Strengths:** Consistent `Spacing`; clear primary/secondary CTA weighting (Filled Apply flex 2 :
Outlined Preview flex 1); Card+ListTile file selector; complete profiles `when()` (loading→
`LinearProgressIndicator`, error, data).

**Weaknesses / UX:**
- **Button height mismatch** — theme sets `minimumSize` only on `FilledButtonTheme`; the side-by-side
  `OutlinedButton` "Preview" has no matching min height → misaligned/short target (`home_screen.dart:111-134`,
  `app_theme.dart:28-35`).
- **Preview has no playback UI** — `_player.play()` starts audio but there is no playing state, no
  stop/pause; success is silent, only failure snackbars (`home_screen.dart:138-153`).
- Icon-only app-bar actions are ambiguous (`library_add_outlined` vs `folder_special_outlined`,
  `home_screen.dart:42-51`).
- No section headers; three unrelated blocks stacked with whitespace only.
- Empty profiles list → empty dropdown with no "create a profile first" guidance.
- Recents can't be managed (no remove/timestamp/clear); `recentFilesProvider` errors swallowed via
  `valueOrNull ?? []`.

**A11y:** `dense` recents tiles < 48 dp (`:174`); Preview button may be < 48 dp; raw `$e` on error
(`:61`); file-selector title lacks `maxLines`/overflow.

**Perf:** `setState(_previewBusy)` rebuilds the whole screen just to swap a button icon (`:140,144`); body
is eager `ListView(children:[...])`; helpers are methods (can't be `const`/memoized).

**Risk:** **Med** (primary flow; preview + apply gating must not regress).

### 4.2 Profiles — `features/profiles/profiles_screen.dart`

**Purpose:** List profiles with add / edit-calibrate / duplicate / export / delete + import.

**Strengths:** Full `when()` coverage (loading/error/empty/data); lazy `ListView.separated`;
`FAB.extended` CTA.

**Weaknesses / UX:**
- Rows are raw `ListTile`s, not `Card`s → themed card surface unused; inconsistent with Home
  (`profiles_screen.dart:77`).
- `CircleAvatar` shows a monotone initial for every profile.
- Subtitle crams `format · Music n%` with no hierarchy; no `maxLines`/overflow.
- **Redundant edit affordance** — row `onTap` edits *and* popup "Edit/Calibrate" edits.
- **Destructive not distinguished** — "Delete" is plain text in the popup.
- **Silent actions** — duplicate/export are fire-and-forget (no success/error feedback), unlike import
  which snackbars (`:102-104`).
- Empty-state copy ("Tap + to create") mismatches the actual `FAB.extended` labeled "New Profile".

**A11y:** raw `$e` (`:31`); avatar initial has no semantic label; subtitle overflow at large text scale.

**Perf:** `_ProfileTile` is a `ConsumerWidget` but never watches a provider (`ref` only used in callbacks)
→ can be `StatelessWidget` + callback.

**Risk:** **Low–Med.**

### 4.3 History — `features/history/history_screen.dart`

**Purpose:** Reverse-chronological run log; open output; clear-all.

**Strengths:** Status by **icon shape + color** (color-blind friendly); clear-all hidden when empty;
title ellipsis; colors from `colorScheme`.

**Weaknesses / UX:**
- Raw `ListTile`s, **no list padding** at all (`:41`) — inconsistent with Profiles (`Spacing.sm`) and
  Home (`Spacing.md`).
- Subtitle packs `profile · date · Ns`, no overflow handling.
- **Failed entries are a dead end** — no reason, no retry, `onTap` null (`:86-93`).
- No filtering/search/date grouping.
- Manual `_date` formatter is locale-insensitive (`:106-109`).

**A11y:** raw `$e` (`:36`); **success uses `colorScheme.primary`** (brand blue) rather than a semantic
success token (`:79`) — reads like a link and has no guaranteed contrast for "success".

**Perf:** sound; `_HistoryTile` is a `ConsumerWidget` using `ref` only in a callback → could be
`StatelessWidget`.

**Risk:** **Low.**

### 4.4 Settings — `features/settings/settings_screen.dart`

**Purpose:** Account, export folder/format, theme, auto-open/logging toggles, clear cache / reset app.

**Strengths:** Sectioned `ListView` with uppercase primary-colored labels; correct M3 controls
(`SwitchListTile`, `RadioListTile`, `DropdownButton`); destructive actions color-coded `error`.

**Weaknesses / UX:**
- **Only file that bypasses `Spacing`** — hardcoded `EdgeInsets.fromLTRB(16,16,16,4)` (`:201`);
  hardcoded `letterSpacing: 1.2` (`:206`); avatar `radius: 22` magic number (`:131`).
- Two different confirm-button treatments (plain `FilledButton` for sign-out vs inline `backgroundColor`
  override for reset).
- Two selection paradigms for "pick one": inline radios for theme vs overlay `DropdownButton` for format.
- Export "format" shows the value twice (subtitle + dropdown).
- Account section **flickers** signed-out→signed-in on load (`currentUserProvider.valueOrNull`, `:25`).
- Folder-picker permission-denial is silent (null treated as cancel).
- Reset app has no extra friction (just "Reset").

**A11y:** `DropdownButton` in `trailing` may be < 48 dp; small primary-blue section labels risk WCAG AA
contrast on surface; error-colored *text* at body size is a contrast risk; raw `$e` on error (`:30`).

**Perf:** whole `ListView` rebuilds on any settings mutation (no `select`); acceptable at this size.

**Risk:** **Low.**

### 4.5 Profile Wizard — `features/profile_wizard/profile_wizard_screen.dart` (+ controller, + `steps/calibrate_step.dart`, + `calibration_preview_controller.dart`)

**Purpose:** 4-step guided create/edit (Info → Music → Calibration sample → Calibrate with live preview);
draft auto-save. **This is the live profile-editing path.**

**Strengths:** Clear step progress (text + `LinearProgressIndicator`); `AudioFileCard` reused for
music + sample; controller separation is clean; debounced draft auto-save with proper `Timer`
cancellation on dispose; **`calibration_preview_controller` is exemplary** (cancels prior renders,
disposes player, `ref.onDispose`); the calibrate preview bar (elevated with `primaryContainer`) and the
seek bar (drag parked behind `_dragValue`, committed on release) are the most polished interactions in
the app.

**Weaknesses / UX:**
- **`_coverCard` (`wizard_screen.dart:130-185`) re-implements the shared `CoverImageCard`** with divergent
  copy/sizing (image 40 vs 48, radius 4 vs `Spacing.xs`) — see [§4.6](#46-profile-editor-dead-code).
- Cover-art disclaimer text is duplicated verbatim in the dead editor.
- Step titles are a hardcoded `_titles` list indexed by `state.step`, decoupled from `WizardStep`.
- `_infoStep` uses `ListView` while music/sample steps use `Padding>Column` → inconsistent scroll; music/
  sample won't scroll under keyboard overflow.
- **No unsaved-changes guard / discard.** `discardDraft()` exists in the controller but is **never wired**
  to any UI; no `PopScope`.
- **Save has no in-flight guard** — the Next/Save `FilledButton` isn't disabled during the await and shows
  no spinner → double-save possible (the dead editor *does* guard this — inconsistent).
- Validation is name-only and only silently disables Next; no inline error.
- Progress bar isn't a tappable stepper.
- **Preview robustness:** `setFilePath`/`play` in the success branch are unguarded — a `just_audio`
  throw strands `generating: true` forever (`calibration_preview_controller.dart:73-77`).
- **Calibrate spacing is hand-applied per child** and inconsistent (missing gaps between several controls);
  `Divider(height: Spacing.xl)` overloads a spacing token as a divider height; `_estimatedOutput` is a
  dense dot-joined run-on string.

**A11y:** `PreferredSize(Size.fromHeight(48))` overflows at large text scale; `LinearProgressIndicator`
has no "step 2 of 4" semantics; seek-bar `Slider` has no `label`; `SegmentedButton`s ~40 dp; custom
`SliderTheme` shrinks the thumb.

**Perf:** **`ref.watch(...).draft` rebuilds the entire calibrate `ListView` on every slider drag tick** —
the heaviest hotspot in the feature; every keystroke rebuilds the whole wizard scaffold; **synchronous
`File(path).existsSync()` in `build`** (`wizard_screen.dart:131`).

**Risk:** **High** (the live, most complex authoring flow; audio preview + draft persistence are easy to
regress).

### 4.6 Profile Editor — `features/profile_editor/profile_editor_screen.dart` — **DEAD CODE**

**Verified:** never imported, routed, referenced, or tested (`grep` across `lib/` and tests returns only
its own definition). It is an orphaned single-page duplicate of the wizard.

**Notable:** it renders the shared `CoverImageCard` **and** a local `_coverPicker()` back-to-back — **two
cover-art rows for the same field** (a real bug, but in unreachable code). It also uses a lesser
`_musicPicker` (no duration/size probe) instead of `AudioFileCard`, and allows saving an empty-name
profile (the wizard blocks this).

**Recommendation (decide during roadmap):** **either** delete `profile_editor_screen.dart` entirely
(preferred — removes dead code, the double-picker bug, and a source of divergent behavior), **or**
deliberately revive it as a "quick edit" path built on the shared components from [§11](#11-reusable-component-strategy).
Do **not** leave it as-is.

**Risk of deletion:** **Very Low** (no references). Risk of revival: Med.

### 4.7 Processing — `features/processing/processing_screen.dart`

**Purpose:** Live single-file pipeline: stage checklist + % progress, then success (open/done) or failure
(back) card.

**Strengths:** **Cleanest componentization** — `_StageRow` and `_ResultCard` are extracted
`StatelessWidget`s (`.success`/`.failure` named constructors); stage checklist metaphor is good; correct
back-gating (`PopScope` + `automaticallyImplyLeading` keyed to terminal state); auto-open respects a
setting.

**Weaknesses / UX:**
- % uses `displaySmall` (batch uses `headlineSmall`) — cross-screen inconsistency.
- Active-stage icon is a **static** `Icons.autorenew` — doesn't spin, so "active" ≈ "done" apart from color.
- Cancel is a low-emphasis centered `TextButton` (dataset uses `OutlinedButton.icon`).
- Inline `TextStyle` `w600` for active stage; `Icon(size:72)` magic number.
- **No `onError` on the stream** — a thrown (vs emitted-failed) error strands the screen on progress with
  `PopScope` blocking exit.
- Immediate cancel before first emission may pop without cancelling the native FFmpeg session (orphaned work).
- No elapsed/ETA.

**A11y:** progress bar unannounced; stage state relies on color + icon (done vs active both `primary`);
`size:72` icon doesn't scale.

**Perf:** full `build` + 8 `_StageRow`s rebuild on every progress tick (`setState(_job)`); acceptable (8
fixed rows) but the % header rebuilds each tick.

**Risk:** **Med–High** (native cancellation + auto-open behavior must be preserved).

### 4.8 Batch — `features/batch/batch_screen.dart`

**Purpose:** Manual batch — add ≤50 files, one profile, sequential process with overall + per-file
progress and a summary.

**Strengths:** `Spacing`/`colorScheme` throughout; filename ellipsis; empty state; virtualized selection
list.

**Weaknesses / UX:**
- **No cancellation during a run** *and* `PopScope(canPop:!_running)` → the user is **trapped** until the
  whole batch finishes (dataset + processing both offer cancel).
- **No `onError`** on the batch stream — a stream error can leave `_running:true` (stuck spinner, no exit).
- `_addFiles` overflow-warning logic is fragile (reads `_files.length` after append → wrong "limited to N").
- Profiles `AsyncValue` swallowed (`valueOrNull ?? []`) — loading/error look like empty.
- Remove-file is an unlabeled `Icons.close`, no confirm/undo.
- % uses `headlineSmall`; inline `TextStyle` for stage label and error subtitle.

**A11y:** progress bars unannounced; `dense` tiles < 48 dp; close `IconButton` has no tooltip; stage label
brand-blue contrast.

**Perf:** **full-screen rebuild every progress tick** (`setState(_progress)`), and **`_resultsList` is an
eager non-virtualized `ListView(children:[...])`** rebuilding up to ~50 tiles per frame.

**Risk:** **Med.**

### 4.9 Dataset Batch — `features/dataset_batch/dataset_batch_screen.dart` (+ controller + state)

**Purpose:** Pick a root folder + filename suffixes + one profile; recursively process all matching
`<suffix>.m4a`, mirror under `Music/EchoBug/`; scan → progress → completion with retry.

**Strengths:** **Best-architected screen** — state fully externalized to a `Notifier`; excellent output-
location explainer card with a concrete before/after example; suffix `Wrap` of `InputChip`s; **real
cancellation token + retry-failed flow**; scanning state distinct from processing.

**Weaknesses / UX:**
- Repeated "where files are saved" messaging (setup full note + completion condensed variant).
- Magic icon sizes (`20`/`18`, inconsistent for equivalent inline icons); brittle
  `Padding(top: Spacing.xs)` to fake baseline alignment of the suffix add button.
- `_countsRow` shows success/fail/skip as icon+number with **no labels** (icon literacy required).
- **Error path leaves an ambiguous screen** — on stream error the controller sets `running:false` but not
  `progress.completed`, so the screen shows a **stalled progress view with a live Cancel button but
  nothing running**; no error banner ever appears (`controller:107-110` + `screen:50-53`).
- Suffix matching is implicitly `.m4a`-only with no UI to change it → non-m4a datasets silently match nothing.
- No confirmation on "Process another dataset" (discards the summary).

**A11y:** progress bars unannounced; `_countsRow` color-only + unlabeled; `dense` failure tiles < 48 dp;
fixed 18–20 icon sizes don't scale.

**Perf:** whole-screen rebuild per tick (moderate — no big list during processing); **completion failures
list is an eager `for`-loop inside `ExpansionTile`** (not `ListView.builder`) — a run with many failures
builds every tile at once.

**Risk:** **Med** (scoped-storage write-back + cancellation/retry must be preserved).

### 4.10 Login — `features/auth/login_screen.dart`

**Purpose:** Google-only sign-in (currently `StubAuthService` → demo account), reached from Settings.

**Strengths:** Best token discipline; centered hero layout; inline button spinner + disabled state;
cancelled sign-in is a silent no-op; content decomposed into `const`-friendly subwidgets.

**Weaknesses / UX:** empty `AppBar()` (untitled bar); `_DemoNotice` uses radius 12 vs card radius 16;
duplicated 20×20 spinner; **snackbar-then-pop** (confirmation may never be seen); no forward affordance if
`canPop` is false; brand hero avatar/icon has no semantics; demo notice ships un-gated.

**Risk:** **Low** (visual only; keep `Result.fold` sign-in flow intact).

### 4.11 Edit Profile (account) — `features/account/edit_profile_screen.dart`

**Purpose:** Edit local overrides (display name, photo, phone/company/role); email read-only from Google.

**Strengths:** Single `Form`/`GlobalKey`; per-field `InputDecoration` with `prefixIcon`; controllers
disposed correctly; live avatar preview; only persists a name distinct from Google's.

**Weaknesses / UX:** **duplicated save action** (AppBar `TextButton('Save')` + bottom
`FilledButton('Save changes')` — two labels, one op); avatar `radius:48` magic number; disabled email
relies on default disabled styling; **snackbar-then-pop**; **no unsaved-changes guard**; **no try/catch**
on save (a throw strands `_saving:true`) or photo pick; reads user once via `ref.read(...).current`
(non-reactive) so a concurrent sign-out won't update.

**A11y:** AppBar `TextButton` target may be < 48 dp; disabled email low contrast; no avatar-cluster semantics.

**Perf:** every `setState` rebuilds all 5 `TextFormField`s.

**Risk:** **Low–Med.**

---

## 5. Component review

### 5.1 Shared widgets (existing, `lib/presentation/shared/`)

| Widget | State | Verdict |
|---|---|---|
| `AudioFileCard` | Good — probes size+duration; handles missing file; error color | Keep; used by wizard. Note: `File.existsSync()` in `build`; `probe()` on every `didUpdateWidget` path change. |
| `CoverImageCard` | Good — mirrors `AudioFileCard`; uses `Spacing.xs` | Keep as the **single** cover picker; delete the wizard's `_coverCard` and the dead editor's `_coverPicker`. `Image.file` needs `cacheWidth/Height`. |
| `MainShell` | Minimal `NavigationBar` shell; "mobile-only" | Extend for responsiveness (`NavigationRail` at ≥ tablet) — direction-agnostic. |
| `UserAvatar` | Good fallback chain (local→google→initial) | Keep; add a named size token instead of caller-passed magic radii; `NetworkImage` has no cache/error placeholder; `File.existsSync()` in `build`. |

### 5.2 Component-type inventory & gaps

| Component | Current | Gap / recommendation |
|---|---|---|
| Buttons | Filled/Outlined/Text/Tonal ad hoc | `OutlinedButton`/`TextButton` lack the 52 dp min height `FilledButton` has → add `OutlinedButtonTheme`/`TextButtonTheme`. Standardize a `PrimaryButton`/`CancelRunButton`. |
| TextFields | Themed `InputDecoration` (radius 12) | Good; extract `LabeledTextField` (5 identical fields in edit-profile). |
| Dropdowns | `DropdownButtonFormField` (Home, batch, dataset) | Extract `ProfileDropdown` (3 duplicates); handle `AsyncValue` (loading/error/empty) instead of swallowing. |
| Cards | Themed (radius 16, `surfaceContainerHigh`) | Good; use consistently (Profiles/History rows currently plain). |
| Dialogs | Ad-hoc `AlertDialog` (delete/clear/sign-out/reset) | Extract `confirmDestructiveDialog(...)`; add `DialogTheme`. |
| BottomSheets | none | Opportunity for pickers/actions (direction-dependent). |
| Navigation | `NavigationBar` (untHemed) | Add `NavigationBarTheme`; add `NavigationRail` for wide screens. |
| AppBars | Themed (flat) | Good; consider `SliverAppBar.large` per direction. |
| FAB | `FAB.extended` (Profiles) | Add `FloatingActionButtonTheme`. |
| Menus | `PopupMenuButton` (Profiles) | Distinguish destructive item; add feedback for silent actions. |
| Lists | `ListView` / `ListView.separated` / eager `children` | Virtualize eager result/failure lists; standardize padding + Card vs tile. |
| Progress | `LinearProgressIndicator` (3 screens, 2 sizings) | Extract `OverallProgressHeader` + accessible `AppLinearProgress` (rounded, `semanticsValue`); optional determinate ring. |
| SnackBars | Ad-hoc success/error across 8 files | `showFailureSnack`/`showSuccessSnack` helpers; add `SnackBarTheme`. |
| Sliders | `Slider` + one custom `SliderTheme` | Extract `LabeledSlider` (duplicated wizard/editor); add `SliderTheme`. |
| Segmented | `SegmentedButton` (6 uses) | Extract `LabeledSegmentedButton<T>`; ensure ≥ 48 dp; add theme. |
| Selection ctrls | `SwitchListTile`/`RadioListTile` | Fine; theme for consistency. |
| Empty/Loading/Error | Duplicated trio, raw `$e` | Extract `LoadingView`/`ErrorView`/`EmptyStateView` + `AsyncListView<T>`; never show raw `$e`. |
| Result banners | Batch + dataset near-duplicate | Extract `ResultBanner` / `ResultView`. |
| Stage checklist | `_StageRow` (processing only) | Promote to shared `pipeline/StageRow`; reuse in batch. |
| Avatar | `UserAvatar` | Named sizes; caching. |
| Badges/Chips | `InputChip` (dataset) | Add `ChipTheme`; profile "default" badge (per SRS) not implemented. |
| Search / filters / tabs | none | History could use search/date-group; not required. |

---

## 6. Performance review

**Overall:** No egregious problems, but a clear pattern of **over-broad rebuilds** and a couple of
**eager lists** + **sync I/O in `build`**.

| # | Issue | Location | Fix | Risk |
|---|---|---|---|---|
| P1 | Whole-screen rebuild on every progress tick | batch `setState(_progress)`; processing `setState(_job)`; dataset `watch(state)` | Scope with `Consumer`/`select`; migrate batch/processing run-state to a `Notifier` like dataset | Low–Med |
| P2 | Whole calibrate `ListView` rebuilds per slider-drag tick | `calibrate_step.dart` (`watch(...).draft`) | `select` per field; isolate each control in its own `Consumer` | Med |
| P3 | Eager, non-virtualized result/failure lists | batch `_resultsList` (`ListView(children:[...])`); dataset failures `for`-loop in `ExpansionTile` | `ListView.builder` | Low |
| P4 | Synchronous `File(...).existsSync()` in `build` | wizard `_coverCard:131`; dead editor `_coverPicker:244`; `AudioFileCard`; `CoverImageCard`; `UserAvatar` | Resolve existence in controller/`FutureProvider`; cache result | Low–Med |
| P5 | `Image.file` decodes full-res for 40–48 px thumbnail | `cover_image_card.dart`; editor | `cacheWidth`/`cacheHeight` | Low |
| P6 | `setState(_previewBusy)` rebuilds whole Home | `home_screen.dart:140,144` | Isolate to the button (small `Consumer`/`ValueListenable`) | Low |
| P7 | Stateless rows declared as `ConsumerWidget` | `_ProfileTile`, `_HistoryTile` | `StatelessWidget` + callback | Very Low |
| P8 | `NetworkImage` (Google photo) uncached, no error/placeholder | `user_avatar.dart:24` | `cached` provider or `errorBuilder`/`frameBuilder` | Low |

No memory leaks found — controllers dispose players/timers/subscriptions correctly. `just_audio`
`playerStateStream` subscription in the preview controller relies on `_player.dispose()` for teardown
(works; could be explicit).

---

## 7. Accessibility review

| # | Issue | Where | Fix |
|---|---|---|---|
| A1 | Progress bars have no `semanticsValue`/label | batch, dataset, processing, wizard | Wrap in accessible `AppLinearProgress` with `semanticsValue: '$pct%'`; announce "step n of m" |
| A2 | Status conveyed by color alone | dataset `_countsRow`; processing done-vs-active (both `primary`); history success = `primary` | Add text labels; add a **semantic success** color token; differ done/active by icon + text, not just color |
| A3 | Touch targets < 48 dp | `dense` tiles (home recents, batch/dataset results); `OutlinedButton`/`TextButton` (no 52 dp min); `SegmentedButton` ~40 dp; AppBar `TextButton` | Set min heights via themes; drop `dense` or enforce `minVerticalPadding` |
| A4 | Raw exception text shown to users | home `:61`, profiles `:31`, history `:36`, settings `:30` | Map to friendly copy via `ErrorView`; log the raw error |
| A5 | Fixed icon sizes don't scale with text | processing `72`; dataset `18/20`; wizard `16` | Icon-size tokens tied to `textScaler` where appropriate |
| A6 | Contrast risks | small primary-blue section labels (settings); error-colored body text; stage label brand-blue | Validate against WCAG AA; prefer `onSurfaceVariant` for labels, container roles for emphasis |
| A7 | Missing semantics grouping / labels | brand hero (login), avatar clusters, decorative icons, seek-bar slider | `Semantics`/`excludeSemantics`; `label` on the seek `Slider` |
| A8 | No text-scale / overflow safety | subtitles in profiles/history; `PreferredSize(48)` wizard app-bar | `maxLines`/`ellipsis`; intrinsic/flexible heights |

Target: **WCAG 2.1 AA** minimum (a dedicated high-contrast direction targets AAA — see [§9.7](#97-direction-g--high-contrast-accessibility-first)).

---

## 8. Design principles

These hold **regardless** of the visual direction chosen, and constrain every concept below.

1. **Preserve behavior.** No change to domain/data/services/DI/routing/persistence/audio. UI-only.
2. **Token-first.** Every value (color, type, space, radius, elevation, icon, motion) comes from a token;
   no new magic numbers. Extend `AppTheme`, don't sprinkle literals.
3. **One component, one place.** Extract shared widgets; delete duplicates and dead code.
4. **Consistency over novelty.** Same concept → same component, typography, and affordance on every screen.
5. **Accessible by default.** ≥ 48 dp targets, AA contrast, announced progress, non-color-only status,
   text-scale safe, no raw `$e`.
6. **Motion with meaning.** Animate state changes, progress, and transitions — never decoration for its
   own sake; respect `MediaQuery.disableAnimations`/reduce-motion.
7. **Responsive-ready.** Single-column mobile today; `NavigationRail` + multi-pane at ≥ tablet, behind
   `LayoutBuilder` breakpoints.
8. **Performance-aware.** Scope rebuilds (`select`/`Consumer`), virtualize growable lists, no sync I/O or
   full-res decode in `build`.
9. **Domain-expressive.** Lean into the audio identity (waveforms, meters, levels) where it aids
   comprehension — not as skin-deep decoration.

---

## 9. Design exploration — 7 directions

> **No direction is pre-selected.** Each is a complete, buildable system on top of the existing M3
> `ColorScheme` plumbing (so light/dark and `themeMode` keep working). Palettes are given as seeds/roles;
> exact tonal values come from `ColorScheme.fromSeed` + targeted overrides. Effort/risk are relative to
> this codebase. A **hybrid** (e.g. D-A's structure with B's dark identity) is explicitly on the table.

### 9.1 Direction A — Material 3 Expressive (Refined)

- **Philosophy:** Evolve, don't replace. Keep M3 but make it *intentional* — a real type scale, tonal
  surface layering, expressive shapes, and M3 motion. The "safe modern" choice.
- **Target audience:** Everyone; Android-native feel; broadest familiarity.
- **Primary palette:** Keep seed `#2E6CF6` (or warm it to `#3B5BDB` indigo). Semantic: success `#2E7D32`,
  warning `#ED6C02`, error from scheme.
- **Secondary:** Tonal surfaces `surfaceContainerLowest…Highest` used deliberately for depth.
- **Typography:** M3 2021 scale, custom font (e.g. **Inter**/**Roboto Flex**); tabular figures for
  progress %/durations; weights 400/500/700.
- **Icons:** Material Symbols (rounded), 2 weights (outline default / filled selected) — already the pattern.
- **Cards:** radius 16 (keep), elevation 0 + tonal fill; hover/press state layers.
- **Buttons:** Filled primary / Tonal secondary / Text tertiary; all ≥ 52 dp; pill or 12 px radius.
- **Forms:** Filled or outlined `InputDecoration` (radius 12); helper/error text slots.
- **Navigation:** `NavigationBar` (mobile) → `NavigationRail` (tablet) → extended rail (desktop).
- **Animation:** M3 emphasized easing; container transform for cards→details; `AnimatedSwitcher` for state.
- **Transitions:** Shared-axis between wizard steps; fade-through for tab branches.
- **Elevation:** Tonal (color) over shadow; shadows only for FAB/menus.
- **Radius:** 4/8/12/16/28 scale (chips→cards→sheets).
- **Spacing:** Keep `Spacing` 4/8/16/24/32.
- **Components:** Stage checklist with animated active ring; `SegmentedButton` for enums (keep); rounded progress.
- **Accessibility:** Strong M3 contrast defaults; easy AA.
- **Performance:** Negligible cost; motion is cheap implicit animations.
- **Fit / effort / risk:** Best fit, **lowest effort, lowest risk.** Mostly theme + token work; screens
  largely unchanged structurally.

### 9.2 Direction B — Studio Dark (Pro-Audio Console)

- **Philosophy:** A DAW/console aesthetic (Ableton/Logic/Audacity) — dark-first, precise, "instrument
  panel" feel; the app looks like professional audio software.
- **Target audience:** Prosumers, podcasters, audio hobbyists — the actual EchoBug user.
- **Primary palette:** Near-black surfaces `#0E0F12`/`#16181D`; accent **signal green** `#3DDC84` or amber
  `#FFB020`; VU-meter gradients (green→amber→red).
- **Secondary:** Cool grays for chrome; accent reserved for live/active/level.
- **Typography:** Compact sans (Inter/IBM Plex Sans) + **monospace numerals** (IBM Plex Mono) for
  %, dB, durations, counts.
- **Icons:** Thin/technical line icons; meter/waveform glyphs.
- **Cards:** "Module" panels — radius 12, subtle inner border (`outlineVariant`), faint top-light gradient.
- **Buttons:** High-contrast filled accent for primary; ghost/outline for secondary; tactile press.
- **Forms:** Dark filled fields with accent focus ring; sliders styled as faders.
- **Navigation:** Dark rail/bar; active tab = accent underline/indicator glow.
- **Animation:** Real **level meters** and a live **waveform/progress** during processing; smooth VU decay.
- **Transitions:** Quick, precise (150–200 ms) fades/slides — "responsive gear," not playful.
- **Elevation:** Borders + subtle gradients over shadows (flat panels).
- **Radius:** 8/12; tighter than A.
- **Spacing:** Denser — consider adding `Spacing.xxs=2` for meter rows.
- **Components:** Faders (custom `SliderTheme`), VU meters (`CustomPainter`), waveform preview, animated
  stage pipeline.
- **Accessibility:** Dark contrast must be managed (accent on near-black is fine; muted grays are the risk);
  provide a light variant for AA in bright environments.
- **Performance:** **Highest** — `CustomPainter` meters/waveforms need throttling (≤ 60 fps, repaint
  boundaries).
- **Fit / effort / risk:** Strong domain fit, **high effort, med–high risk** (custom painting + light
  variant + contrast QA).

### 9.3 Direction C — Apple / Cupertino-Inspired Clean

- **Philosophy:** iOS HIG calm — generous whitespace, grouped inset lists, translucency, restraint.
- **Target audience:** iOS-leaning users; the port-ready iOS build.
- **Primary palette:** System-like: white/`#F2F2F7` surfaces (light), `#000`/`#1C1C1E` (dark); accent
  **system blue** `#0A84FF`.
- **Secondary:** iOS grays; separators hairline.
- **Typography:** SF-like (San Francisco unavailable to bundle → **Inter** as substitute); large bold
  titles, secondary gray subtitles.
- **Icons:** SF-Symbols-style rounded thin icons (Cupertino icons already a dependency).
- **Cards:** Grouped **inset rounded list** sections (radius 10–12) with hairline separators.
- **Buttons:** Full-width filled (radius 12–14); plain tinted text buttons; subtle press opacity.
- **Forms:** Inset grouped rows with trailing controls; inline pickers/wheels feel.
- **Navigation:** Bottom tab bar (translucent) with large-title headers that collapse on scroll.
- **Animation:** Soft spring; large-title collapse; sheet presentations.
- **Transitions:** Cupertino push (slide) and modal sheets.
- **Elevation:** Almost none — separation via grouping + translucency (blur).
- **Radius:** 10/12/14.
- **Spacing:** Roomy — 16/20/24 rhythm.
- **Components:** `CupertinoSlidingSegmentedControl` look; grouped `SettingsSection`; sheet pickers.
- **Accessibility:** Strong Dynamic-Type story; verify blur contrast.
- **Performance:** Blur (`BackdropFilter`) is moderately costly — use sparingly.
- **Fit / effort / risk:** Good for iOS, **med effort, med risk** (diverges from Android M3 norms; two
  platform feels to reconcile).

### 9.4 Direction D — Minimal Scandinavian

- **Philosophy:** Quiet, content-first, lots of air; the tool disappears, the audio is the subject.
- **Target audience:** Design-conscious users who want calm and focus.
- **Primary palette:** Off-white `#FAFAF8` / warm gray; a single restrained accent (muted teal `#3A7D7B`
  or ink `#1A1A1A`); near-monochrome.
- **Secondary:** Soft neutrals; accent used sparingly for the single primary action.
- **Typography:** Elegant, slightly larger; generous line-height; light/regular weights; a display face
  for titles (e.g. **Fraunces**/**Newsreader** optional) + neutral body.
- **Icons:** Minimal thin line icons; few of them.
- **Cards:** Often **borderless** — separation by whitespace + hairline dividers; radius 12 when used.
- **Buttons:** Understated; one clear primary per screen; ghost secondaries.
- **Forms:** Underline or minimal-outline fields; lots of spacing.
- **Navigation:** Simple bottom bar; labels always visible; minimal chrome.
- **Animation:** Subtle fades/slides; nothing flashy.
- **Transitions:** Gentle fade-through.
- **Elevation:** Flat; whitespace is the hierarchy.
- **Radius:** 12 consistent.
- **Spacing:** **Generous** — bump to 8/16/24/40 rhythm.
- **Components:** Airy list rows; large tap areas by spacing.
- **Accessibility:** Good if contrast of the muted accent is verified (muted palettes risk AA).
- **Performance:** Negligible.
- **Fit / effort / risk:** Distinctive & low-tech, **med effort, low–med risk**; risk is under-emphasis of
  key actions (must keep primary CTAs obvious).

### 9.5 Direction E — Premium Glassmorphism

- **Philosophy:** Depth via frosted translucent layers and gradients; a "premium app" sheen.
- **Target audience:** Consumers who value a polished, high-end look.
- **Primary palette:** Vivid gradient backdrop (indigo→violet→teal) behind frosted surfaces; accent from gradient.
- **Secondary:** Translucent whites/darks (`Colors.white.withOpacity`) over the gradient.
- **Typography:** Modern geometric sans; high contrast on glass.
- **Icons:** Rounded filled with subtle glow.
- **Cards:** **Frosted glass** (`BackdropFilter` blur + translucent fill + 1 px light border); radius 20–24.
- **Buttons:** Glass or gradient-filled; glossy press.
- **Forms:** Translucent fields on glass panels.
- **Navigation:** Floating frosted bottom bar.
- **Animation:** Parallax gradient, soft glow pulses on active elements.
- **Transitions:** Depth/scale + blur transitions.
- **Elevation:** Simulated via blur + layered translucency + soft shadows.
- **Radius:** 20/24 (soft).
- **Spacing:** Standard.
- **Components:** `GlassCard`, gradient scaffold background, frosted nav.
- **Accessibility:** **Hardest** — text-on-glass contrast is a constant fight; needs solid fallbacks and a
  reduce-transparency mode.
- **Performance:** **High** — multiple `BackdropFilter`s are expensive on mid/low-end Android (the app
  targets 32-bit devices too). Must cap blur layers and test on low-end hardware.
- **Fit / effort / risk:** Eye-catching but **high effort, high risk** (perf + a11y); weakest fit for a
  utility audio tool.

### 9.6 Direction F — Industrial / Engineering (Utility / Data-Dense)

- **Philosophy:** Function over flourish — technical, information-dense, "measurement instrument" feel.
  Fits the repo's measurement/engineering lineage.
- **Target audience:** Power users processing large datasets (the Dataset Batch persona).
- **Primary palette:** Neutral slate/graphite; a single functional accent (safety orange `#F26419` or
  signal blue); status greens/reds/ambers for state.
- **Secondary:** Grid lines, dividers, monospace metadata.
- **Typography:** Compact grotesk (IBM Plex Sans / Roboto Mono) with **monospace numerals** for all
  metrics, counts, %, durations, dB, file counts.
- **Icons:** Sharp, technical, small.
- **Cards:** Tight bordered panels; radius 8; dense tables.
- **Buttons:** Compact, clear states; rectangular-ish (radius 6–8).
- **Forms:** Compact labeled fields; inline validation; keyboard-first.
- **Navigation:** Rail-first even on mobile-large; persistent status/among-panels.
- **Animation:** Minimal, functional (progress, count ticks); no decoration.
- **Transitions:** Instant/near-instant.
- **Elevation:** Borders, not shadows.
- **Radius:** 6/8.
- **Spacing:** **Dense** — add `Spacing.xxs=2`; tables/rows tighter (watch the 48 dp target with padding).
- **Components:** Data tables, `KeyValueRow`, batch/dataset dashboards, dense result grids, log-style views.
- **Accessibility:** Density vs 48 dp targets is the tension — enforce min heights despite compactness.
- **Performance:** Low; but data-dense lists must be virtualized.
- **Fit / effort / risk:** Great for batch/dataset power flows, **med effort, med risk**; can feel cold for
  casual single-file use (Home).

### 9.7 Direction G — High-Contrast Accessibility-First

- **Philosophy:** Inclusion as the aesthetic — WCAG **AAA**, large type, unmistakable focus, non-color
  status, big targets. Clean and bold as a byproduct.
- **Target audience:** Low-vision users, accessibility-mandated deployments, older devices/users.
- **Primary palette:** Maximum-contrast pairs (near-black on white / white on near-black); accent chosen
  for ≥ 7:1 on both; status by **icon + text + shape**, never color alone.
- **Secondary:** Minimal; every pair contrast-verified.
- **Typography:** Larger base (16–18 sp body), strong weights, generous line-height; full Dynamic-Type support.
- **Icons:** Bold, filled, large (≥ 24, scale with text).
- **Cards:** Clear borders (not just fills) so edges are visible at high contrast.
- **Buttons:** Large (≥ 56 dp), bold labels, visible focus ring, always labeled (no icon-only).
- **Forms:** Large fields, persistent labels, explicit error text + icon.
- **Navigation:** Labeled always; large targets; strong selected state (indicator + weight).
- **Animation:** Minimal by default; honor reduce-motion strictly.
- **Transitions:** Simple fades; skippable.
- **Elevation:** Borders for definition.
- **Radius:** 8/12 (edges must read).
- **Spacing:** Generous; targets ≥ 48 (ideally 56) dp.
- **Components:** `AppLinearProgress` with announced value; labeled status chips; focus-visible everywhere.
- **Accessibility:** The whole point — AAA.
- **Performance:** Negligible.
- **Fit / effort / risk:** Universally beneficial; **med effort, low risk**. Strongest as a **layer to fold
  into another direction** (its rules improve all of A–F) rather than a standalone visual identity.

### 9.8 Direction comparison

| Dir | Identity | Fit for audio tool | Effort | Regression risk | Perf cost | A11y ceiling |
|---|---|---|---|---|---|---|
| A — M3 Expressive | Familiar, modern | High | **Low** | **Low** | Low | AA+ |
| B — Studio Dark | Distinctive, pro | **Highest** | High | Med–High | **High** | AA (needs light variant) |
| C — Cupertino Clean | Calm, iOS | Med–High | Med | Med | Med (blur) | AA+ |
| D — Scandinavian | Quiet, elegant | Med | Med | Low–Med | Low | AA (verify muted) |
| E — Glassmorphism | Flashy, premium | Low | **High** | **High** | **High** | Hard |
| F — Industrial | Technical, dense | High (batch) | Med | Med | Low | AA (density tension) |
| G — A11y-First | Bold, inclusive | Med | Med | Low | Low | **AAA** |

**Analyst's recommendation (not a decision):** The strongest fit-for-purpose options are **A (fastest,
safest modernization)** and **B (most distinctive, best domain fit)**. A compelling path is **A as the
structural/token base + selectively adopt B's audio identity** (meters, waveform preview, mono numerals,
optional dark-first) **+ fold in G's accessibility rules as non-negotiable**. F's data-dense patterns
are worth borrowing specifically for the Batch/Dataset dashboards.

> **✅ SELECTED (2026-07-16):** the hybrid above — see [§9.9](#99-chosen-direction--echobug-signature-locked).

### 9.9 Chosen direction — "EchoBug Signature" (LOCKED)

The selected system is **Direction A as the structural + token base, Direction B's audio identity layered
in, and Direction G's accessibility rules as non-negotiable constraints**, delivered in **light and dark
polished to the same bar**. This keeps the existing `ColorScheme.fromSeed` + `themeMode` plumbing intact
(low regression risk) while giving EchoBug a distinct, purpose-built audio identity.

**Governing rules**
- **Base = A.** Real M3 type scale, tonal surface depth, expressive shape, M3 emphasized motion,
  `NavigationBar`→`NavigationRail` responsiveness. Structure and tokens come from here.
- **Identity = B (applied tastefully, not full console).** Monospace numerals for all metrics (%, dB,
  durations, counts); animated **level meters** and **waveform preview** as *enhancements* (Phase 5, behind
  reduce-motion + low-end guards); "signal" accent for live/active/level states; dark theme leans into the
  console feel while staying AA.
- **Accessibility = G (mandatory, not optional).** WCAG **AA** everywhere (progress announced, status never
  color-only, targets ≥ 48 dp, text-scale safe, focus-visible, reduce-motion honored, no raw `$e`). G is a
  constraint on every screen and component, not a separate visual mode.

**Concrete tokens (defaults for the whole app; override per light/dark where noted)**

| Token group | Value |
|---|---|
| **Brand seed** | Keep `#2E6CF6` (blue) → `ColorScheme.fromSeed`, light + dark. |
| **Signal accent** (live/active/level) | `#2E7D32`-family green as the *semantic success + active* role; meter gradient green→amber(`#ED6C02`)→red(scheme `error`). Exposed via `AppSemanticColors` `ThemeExtension` (`success/onSuccess/successContainer`, `warning/onWarning`, `info`, `meterLow/meterMid/meterHigh`). **Fixes** History using `primary` for success. |
| **Typography** | **Inter** (UI) bundled via `pubspec fonts:`; **IBM Plex Mono** (or Inter tabular figures) for `metricLarge`/`metricMono` numerals. Semantic roles: `screenTitle, sectionLabel, cardTitle, cardSubtitle, metricLarge (progress %), metricMono (counts/dB), helper`. **Fixes** `headlineSmall` vs `displaySmall` and inline weights. |
| **Radius** (`Radii`) | `xs=4, sm=8, md=12, lg=16, xl=28`. Cards keep 16; sheets 28; chips 8. **Fixes** 4/12/16 inconsistency. |
| **Elevation** | Tonal-first (surface containers); shadow only for FAB / menus / sheets / active meter glow (dark). |
| **Icon sizes** (`IconSizes`) | `sm=16, md=20, lg=24, xl=72`, scaling with `textScaler` where semantic. **Fixes** fixed 16/18/20/72. |
| **Motion** (`Motion`) | `Durations fast=150 / base=250 / slow=400`; M3 emphasized curves; global reduce-motion guard. Progress ring/bar animated; active stage icon spins; shared-axis between wizard steps; fade-through between tab branches. |
| **Spacing** | Keep `Spacing 4/8/16/24/32` (no `xxs` — not a dense direction). |
| **Density** | Comfortable (not B's tight console density) so ≥ 48 dp targets hold; meters/numerals supply the "pro" feel instead of cramping. |

**Component styling under Signature:** Filled primary / Tonal secondary / Text tertiary buttons, **all
≥ 52 dp** (add `OutlinedButtonTheme`/`TextButtonTheme` min height); themed `NavigationBar` (indicator +
label), `SegmentedButton` (≥ 48 dp), `Slider` (fader-ish thumb, accessible), rounded `AppLinearProgress`/
`AppProgressRing` with `semanticsValue`, `StageChecklist` with animated active row, cards at radius 16 with
tonal fill. Dark theme: near-black tonal surfaces + signal-accent active states + subtle meter glow; light
theme: clean M3 surfaces with the same accent harmonized. Both pass AA.

---

## 10. Per-screen layout concepts (wireframes)

ASCII wireframes are structural (layout/hierarchy/affordance), **not** visual-style — style comes from the
chosen "EchoBug Signature" direction in [§9.9](#99-chosen-direction--echobug-signature-locked). Each
concept lists **why it improves the current UI, advantages, disadvantages, effort, regression risk, perf
impact.**

> **✅ Selected concepts (LOCKED — analyst's picks; override any before its phase starts).** The picks favor
> the lowest-risk evolution first, with the audio-identity/responsive variants deferred to Phase 5.

| Screen | Phase 2–4 pick | Phase 5 enhancement |
|---|---|---|
| Home | **H1** — Sectioned single-column | **H3** — two-pane + rail (responsive) |
| Profiles | **P1** — Rich profile cards (+ default badge) | **P3** — grid on tablet |
| Calibrate (wizard) | **W1** — Grouped control sections | **W3** — waveform + level meters |
| Processing | **Pr1** — Animated pipeline + ring | **Pr3** — live waveform progress |
| Dataset Batch | **DB1 + DB2** — dashboard/stat tiles + fixed error state & virtualized failures | — |
| History | **Hi1** — grouped-by-date cards + actionable failures | — |
| Settings | **S1** — consistent grouped settings + danger zone | — |
| Login / Edit Profile | **L1 / E1** | — |


### 10.1 Home

**Current:** eager `ListView` → file `Card`, profile dropdown, Preview|Apply row, recents. No headers, no
playback state, no empty-profiles guidance.

**Concept H1 — Sectioned single-column (evolution)**
```
┌──────────────────────────────┐
│ EchoBug              ⧉  ▤     │  app bar (labeled overflow for batch/dataset)
├──────────────────────────────┤
│ SOURCE                        │  section label
│ ┌──────────────────────────┐ │
│ │ ♪  meeting.m4a   3:20·4MB │ │  file card (probed)
│ └──────────────────────────┘ │
│ BACKDROP                      │
│ ┌──────────────────────────┐ │
│ │ ⭯ Podcast Warm      ▾    │ │  profile dropdown (empty→"Create a backdrop")
│ └──────────────────────────┘ │
│ ┌────────┐ ┌───────────────┐ │
│ │▷ Preview│ │  ▶  Apply     │ │  equal-height; Preview shows ▮ stop when playing
│ └────────┘ └───────────────┘ │
│ RECENT                        │
│  • clip1.mp3        2d ago  ⋯ │  non-dense rows, timestamp, remove
│  • clip2.wav        5d ago  ⋯ │
└──────────────────────────────┘
```
- **Why:** headers add hierarchy; equal-height buttons fix the a11y/alignment bug; playback state + stop
  fixes the silent-preview UX; empty-profile guidance; manageable recents.
- **Advantages:** minimal structural change, big clarity win, keeps flow identical. **Disadvantages:**
  still a plain list. **Effort:** S. **Regression risk:** Low. **Perf:** improves (isolate preview state).

**Concept H2 — Hero action card**
```
┌──────────────────────────────┐
│ EchoBug                  ⋯    │
│ ┌──────────────────────────┐ │
│ │  ♪ meeting.m4a  3:20      │ │  hero card:
│ │  Backdrop: Podcast Warm ▾ │ │  source + backdrop + CTA together
│ │  ▷ Preview      ▶ Apply   │ │
│ └──────────────────────────┘ │
│ Recent                        │
│  • …                          │
│ [＋ New backdrop]  [⧉ Batch]  │  quick actions
└──────────────────────────────┘
```
- **Why:** unifies the core task into one focal card; batch/dataset become visible chips (not hidden icons).
- **Advantages:** strong focal point, discoverable secondary actions. **Disadvantages:** denser card;
  more layout work. **Effort:** M. **Regression risk:** Med (recompose). **Perf:** neutral.

**Concept H3 — Two-pane (tablet/desktop, responsive)**
```
┌───────┬──────────────────────────┐
│ ▤ Home│ SOURCE  [file card]       │
│ ⭯ Prof│ BACKDROP [dropdown]       │
│ ▤ Hist│ [▷ Preview] [▶ Apply]     │
│ ⚙ Set │ ──────────────────────    │
│ (rail)│ RECENT (list, scrolls)    │
└───────┴──────────────────────────┘
```
- **Why:** delivers the SRS's desktop two-pane / rail; scales to larger screens.
- **Advantages:** future-proof, better wide-screen use. **Disadvantages:** needs breakpoint plumbing +
  `MainShell` changes. **Effort:** M–L. **Regression risk:** Med. **Perf:** neutral.

### 10.2 Profiles

**Current:** plain `ListTile` rows (monotone avatar), popup menu, redundant edit, silent duplicate/export.

**Concept P1 — Rich profile cards**
```
┌──────────────────────────────┐
│ Backdrops                 ⤓   │  (import, labeled)
│ ┌──────────────────────────┐ │
│ │ 🟦 Podcast Warm    ★default│ │  colored avatar + default badge (SRS)
│ │ MP3 · music 20% · ducking │ │  chips, not run-on text
│ │                     ⋯     │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ 🟩 Lo-fi Study            │ │
│ └──────────────────────────┘ │
│                   [＋ New]    │  FAB.extended
└──────────────────────────────┘
```
- **Why:** uses the themed Card (currently unused here); chips add hierarchy; per-profile color; default
  badge (specified but missing); feedback for duplicate/export via snackbars.
- **Advantages:** visual variety, better scan, consistent with Home. **Disadvantages:** taller rows (fewer
  per screen). **Effort:** M. **Regression risk:** Low. **Perf:** neutral (still `ListView.separated`).

**Concept P2 — Compact list with trailing quick-actions**
```
│ ⭯ Podcast Warm      MP3·20%  ✎ ⧉ ⋯ │  inline edit/duplicate + overflow(export/delete)
```
- **Why:** removes redundant edit; surfaces duplicate; keeps density. **Advantages:** fast, dense.
  **Disadvantages:** more trailing controls = target crowding. **Effort:** S. **Regression risk:** Low.
  **Perf:** neutral.

**Concept P3 — Grid of backdrop tiles (tablet)**
```
┌──────────┐ ┌──────────┐
│ 🟦 Podcast│ │ 🟩 Lo-fi  │
│ MP3·20%  │ │ WAV·30%  │
└──────────┘ └──────────┘
```
- **Why:** better wide-screen density. **Advantages:** visual, scalable. **Disadvantages:** less metadata
  per tile; needs responsive grid. **Effort:** M. **Regression risk:** Low–Med. **Perf:** neutral.

### 10.3 Profile Wizard — Calibrate step (highest-value, highest-risk)

**Current:** one long `ListView` of controls; whole list rebuilds per slider tick; hand-applied uneven
spacing; run-on estimated-output string; polished preview bar + seek bar (keep).

**Concept W1 — Grouped control sections (evolution)**
```
┌──────────────────────────────┐
│ ‹ Calibrate      ●●●○  3/4    │  app bar + stepper (flex height)
├──────────────────────────────┤
│ ┌───── PREVIEW (elevated) ──┐ │  keep preview bar + seek bar as-is
│ │ ▶  0:04 ▓▓▓▓▓░░ 0:15      │ │
│ └──────────────────────────┘ │
│ LEVELS                        │  grouped section
│  Voice  ▓▓▓▓▓▓▓░ 100%         │  LabeledSlider (shared)
│  Music  ▓▓░░░░░░  20%         │
│ NOISE & VOICE                 │
│  [Off|Mild|Med|Aggr]          │  LabeledSegmentedButton
│  Voice enhancement      [on]  │
│ DYNAMICS                      │
│  Ducking [Off|Light|Med|Str]  │
│  Fade in  ▓░ 0.0s  out ▓░ 0.0s│
│ OUTPUT                        │
│  Normalize              [on]  │
│  Format [MP3|AAC|WAV]         │
│ ┌── Estimated output ───────┐ │
│ │ MP3 · −16 LUFS · ~3:20    │ │  card w/ key-value rows, not run-on
│ └──────────────────────────┘ │
├──────────────────────────────┤
│ [‹ Back]        [ Save ▶ ]    │  Save shows spinner + disables in-flight
└──────────────────────────────┘
```
- **Why:** fixes uneven spacing via consistent section gaps; replaces run-on estimate with scannable rows;
  adds the missing in-flight save guard; shared `LabeledSlider`/`LabeledSegmentedButton` cut duplication;
  `select`-scoped rebuilds fix the slider-drag hotspot; animate active-preview and level meters.
- **Advantages:** major clarity + perf + consistency win; keeps the good preview/seek intact.
  **Disadvantages:** touches the riskiest file; needs careful preview-lifecycle preservation.
  **Effort:** L. **Regression risk:** **High** (preview + draft autosave). **Perf:** big improvement.

**Concept W2 — Tabbed control groups**
```
│ [ Levels | Noise | Dynamics | Output ]  ← tabs
│ (preview bar pinned above tabs)
```
- **Why:** shortens scroll; groups mental model. **Advantages:** less scrolling, focused. **Disadvantages:**
  hides controls behind tabs (discoverability); more nav state. **Effort:** M. **Regression risk:** Med.
  **Perf:** improves (fewer widgets built at once).

**Concept W3 — Live meter + waveform preview (direction B/F flavor)**
```
│ ┌ PREVIEW ─────────────────┐
│ │ ∿∿∿∿∿∿ waveform ∿∿∿∿∿    │  CustomPainter waveform
│ │ Voice ▮▮▮▮▮▯ dB  Music ▮▮▯│  live meters
│ └──────────────────────────┘
```
- **Why:** turns abstract sliders into visible signal; strong domain identity. **Advantages:** delightful,
  informative. **Disadvantages:** `CustomPainter` + FFmpeg peak extraction (a deferred feature per PROJECT_LOG);
  perf + effort. **Effort:** XL. **Regression risk:** High. **Perf:** needs throttling. *(Best as a later
  enhancement, not phase 1.)*

### 10.4 Processing

**Current:** % + linear bar + static-icon stage checklist + `TextButton` cancel; no ETA; unhandled stream error.

**Concept Pr1 — Animated pipeline + ring (evolution)**
```
┌──────────────────────────────┐
│ Processing                    │
│         ◜◝  62%               │  determinate ring (animated) + tabular %
│         ◟◞  ~0:40 left        │  ETA/elapsed
│  ✓ Preparing                  │  stage checklist
│  ✓ Reducing noise             │
│  ⟳ Enhancing voice            │  active spins (fix static icon)
│  ○ Mixing music               │
│                               │
│         [ Cancel ]            │  standardized CancelRunButton
└──────────────────────────────┘
```
- **Why:** animated ring + spinning active icon make progress legible; ETA reduces "is it stuck?"; shared
  cancel affordance; add `onError` → failure card; announce progress (`semanticsValue`).
- **Advantages:** clarity, life, robustness. **Disadvantages:** ring is new custom-ish widget (can use
  `CircularProgressIndicator(value:)`). **Effort:** M. **Regression risk:** Med (preserve cancel + auto-open).
  **Perf:** cheap.

**Concept Pr2 — Compact linear (keep list, polish)** — same content, keep linear bar, just fix % typography,
spin the active icon, add ETA + `onError`. **Effort:** S. **Risk:** Low. **Perf:** cheap. (Safest.)

**Concept Pr3 — Live waveform progress (direction B)** — bar replaced by a filling waveform. **Effort:** XL.
**Risk:** High. **Perf:** needs care. (Later enhancement.)

### 10.5 Dataset Batch

**Current:** best-architected; setup list + output note + progress + completion/retry; but ambiguous error
view, unlabeled counts, eager failures list.

**Concept DB1 — Dashboard progress + labeled stat tiles**
```
│ Dataset batch                 │
│ ┌ 128 / 340 files ─────────┐ │
│ │ ▓▓▓▓▓▓░░░░░  38%         │ │  announced progress
│ │ 📁 Amalki › track_07.m4a │ │  current folder/file (LabeledValue)
│ └──────────────────────────┘ │
│ ┌─────┬─────┬─────┐           │
│ │ ✓124│ ✕ 3 │ ⤼ 1 │           │  labeled stat tiles (not icon-only)
│ │ done│fail │skip │           │
│ └─────┴─────┴─────┘           │
│              [ Cancel ]       │
```
- **Why:** labeled stat tiles fix the color/icon-only a11y issue; announced progress; clearer live status.
- **Advantages:** readable at a glance; a11y. **Disadvantages:** slightly taller. **Effort:** M.
  **Regression risk:** Low–Med (preserve cancel/retry + scoped-storage write). **Perf:** neutral.

**Concept DB2 — Fix the error state + virtualized failures**
```
│ ⚠ Run failed: <friendly msg>  │  error banner (currently absent!)
│ [ Retry ]  [ Back ]           │
│ Failures (3)  ▾               │  ExpansionTile → ListView.builder
```
- **Why:** the current error path shows a stalled fake-progress screen — this adds a real error banner and
  virtualizes the failures list. **Advantages:** correctness + perf. **Disadvantages:** touches controller
  state mapping (state only, not logic). **Effort:** M. **Regression risk:** Med. **Perf:** improves.

### 10.6 History

**Current:** plain tiles, no padding, dead-end failures, locale-insensitive date.

**Concept Hi1 — Grouped-by-date cards with retry on failure**
```
│ History                    🗑  │
│ Today                         │  date group header
│ ┌──────────────────────────┐ │
│ │ ✓ meeting_echobug.mp3     │ │  card row (uses themed Card)
│ │ Podcast Warm · 12s        │ │
│ └──────────────────────────┘ │
│ Earlier                       │
│ ┌──────────────────────────┐ │
│ │ ✕ notes_echobug.mp3       │ │
│ │ Failed · tap to retry ⟳   │ │  failure is actionable
│ └──────────────────────────┘ │
```
- **Why:** date grouping + Cards + actionable failures + `intl` dates + semantic success color.
  **Advantages:** scannable, useful failures. **Disadvantages:** grouping logic. **Effort:** M.
  **Regression risk:** Low. **Perf:** neutral.

**Concept Hi2 — Minimal polish** — keep the list, add consistent padding, Card rows, `maxLines`, semantic
success color, `intl` date, retry affordance. **Effort:** S. **Risk:** Low. **Perf:** neutral. (Safest.)

### 10.7 Settings

**Current:** sectioned list; the one file bypassing `Spacing`; two selection paradigms; flicker; weak reset friction.

**Concept S1 — Consistent grouped settings**
```
│ Settings                      │
│ ACCOUNT                       │
│  (avatar) Demo User        ›  │  UserAvatar (tokened size)
│ EXPORT                        │
│  Folder            /Music/… ✎ │
│  Format            [MP3 ▾]    │  (unify paradigm: sheet or radios)
│ APPEARANCE                    │
│  Theme  ○ System ○ Light ○ Dk │
│ GENERAL                       │
│  Auto-open output      [on]   │
│  Enable logging        [off]  │
│ STORAGE                       │
│  Clear cache               ›  │
│ DANGER ZONE                   │  separated destructive group
│  Reset app  (type RESET) …    │  extra friction
```
- **Why:** shared `SettingsSection`/`SettingsTile`; token compliance; unified selection paradigm; separated
  danger zone with real friction; fix account flicker (handle `AsyncValue`, not `valueOrNull`).
- **Advantages:** consistency, safety, a11y. **Disadvantages:** minor. **Effort:** S–M. **Regression risk:**
  Low. **Perf:** neutral.

**Concept S2 — Cards per section** — same content, each group in a themed Card. **Effort:** S. **Risk:** Low.

### 10.8 Login & Edit Profile (secondary)

- **Login L1:** titled app bar, card-radius-consistent info banner, build-flag-gated demo notice, await-then-
  navigate (fix snackbar-then-pop), semantic hero. **Effort:** S. **Risk:** Low.
- **Edit Profile E1:** single save action (drop the duplicate), `LabeledTextField` ×5, `AvatarPicker`
  cluster, unsaved-changes `PopScope` guard, try/catch on save+photo, reactive user watch. **Effort:** S–M.
  **Risk:** Low–Med.

---

## 11. Reusable component strategy

Create `lib/presentation/shared/` (and small subfolders) components. **This work is direction-agnostic**
(styling comes from tokens/theme) and is the backbone of every direction.

| Component | Replaces (dedup) | Notes |
|---|---|---|
| `LoadingView` / `ErrorView` / `EmptyStateView` | loading/error/empty trio in home, profiles, history, settings, batch, dataset | `ErrorView` maps failures to friendly copy — **never render `$e`**; optional retry |
| `AsyncListView<T>` | the `when()`+list boilerplate | composes the three above + `ListView.builder` |
| `ConfirmDialog` (`confirmDestructiveDialog`) | `_confirmDelete`, `_confirmClear`, `_signOut`, `_resetApp` | `destructive` flag; consistent buttons; optional typed-confirm for reset |
| `showFailureSnack` / `showSuccessSnack` | ad-hoc snackbars in ~8 files | also add feedback to silent duplicate/export |
| `ProfileDropdown` | Home + batch + dataset dropdowns | handles `AsyncValue` (loading/error/empty), no swallowing |
| `LabeledSlider` | `calibrate_step._sliderRow` ≡ editor `_slider` | one impl; `label`/semantics; tokened track/thumb |
| `FieldLabel` | `calibrate_step._label` ≡ editor `_label` | |
| `LabeledSegmentedButton<T>` | 6 label+`SegmentedButton` sites | ≥ 48 dp; themed |
| `ProfileSettingsForm` | the DSP control stack (wizard calibrate + dead editor) | single source of profile controls |
| `LabeledTextField` | 5 edit-profile fields (+ wizard) | consistent decoration + validation slot |
| `AvatarPicker` | edit-profile avatar+change/remove cluster | uses `UserAvatar` |
| `OverallProgressHeader` | % + bar in batch, dataset, processing | **fixes the `headlineSmall` vs `displaySmall` inconsistency** |
| `AppLinearProgress` / `AppProgressRing` | raw `LinearProgressIndicator` (3+ screens) | rounded; `semanticsValue`; reduce-motion aware |
| `StageChecklist` / `StageRow` | promote processing `_StageRow`; add to batch | animated active state |
| `ResultBanner` / `ResultView` | batch summary ≈ dataset completion ≈ processing result card | success/failure/cancelled variants |
| `StatTile` / `KeyValueRow` (`LabeledValue`) | dataset `_countsRow`, `_summaryRow`, current folder/file | **labeled** (fixes a11y), tokened |
| `SavedLocationNote` | dataset setup note ≈ completion note | compact/full variants |
| `SettingsSection` / `SettingsTile` | settings `_sectionHeader` + rows | tokened; consistent |
| `CancelRunButton` | processing `TextButton` vs dataset `OutlinedButton` | one affordance |
| `SectionHeader` | absent (Home) / duplicated | shared label style |

**Also:** delete `profile_editor_screen.dart` (dead) **or** rebuild it on `ProfileSettingsForm`; retire
the wizard's `_coverCard` in favor of `CoverImageCard`.

---

## 12. Design-system recommendations (tokens)

Extend `lib/core/theme/app_theme.dart` (keep the existing API; add token classes). Concrete values below
are the **defaults for Direction A**; each direction overrides seeds/type/radius as noted in §9.

### 12.1 Color

- Keep `ColorScheme.fromSeed` (preserves light/dark + `themeMode`). Add **semantic role extensions** via a
  `ThemeExtension` (`AppSemanticColors`): `success` / `onSuccess` / `successContainer`, `warning`/…,
  plus `info`. **Fixes** History's success = `primary`.
- Optionally add `harmonize`d brand + a second accent for direction B/F.

### 12.2 Typography

- Add a custom `TextTheme` (bundle a font, e.g. **Inter**; add to `pubspec` `fonts:` + `assets/fonts/`).
- **Tabular figures** for numerals used in progress %, durations, counts, dB (fixes jitter + aligns metrics).
- Define semantic roles used app-wide: `screenTitle`, `sectionLabel`, `metricLarge` (progress %),
  `metricMono` (counts/dB), `cardTitle`, `cardSubtitle`, `helper`. **Fixes** ad-hoc `headlineSmall` vs
  `displaySmall` and inline `TextStyle` weights.

### 12.3 Spacing

- Keep `Spacing` (4/8/16/24/32). Add `xxs=2` **only if** a dense direction (B/F) is chosen. Optionally add
  a readability nicety (extension `int.verticalSpace`/`horizontalSpace` → `SizedBox`) — **note:** this does
  **not** exist today (verified: no ScreenUtil, zero usages), so it would be a new, optional convention.

### 12.4 Radius, elevation, icon size, motion (all new)

- `Radii`: `xs=4, sm=8, md=12, lg=16, xl=24` (per direction). **Fixes** the 4/12/16 inconsistency.
- `Elevations`: tonal-first scale; shadow only for FAB/menus/sheets.
- `IconSizes`: `sm=16, md=20, lg=24, xl=72` **that scale with `textScaler`** where semantic. **Fixes**
  fixed 16/18/20/72 icons.
- `Motion`: `Durations` (`fast=150, base=250, slow=400`) + `Curves` (M3 emphasized) + a global
  reduce-motion guard.

### 12.5 Component themes to add

`NavigationBarTheme`, `NavigationRailTheme`, `SegmentedButtonTheme`, `SliderTheme`, `SwitchTheme`,
`RadioTheme`, `ListTileTheme` (min height ≥ 48), `DialogTheme`, `SnackBarTheme`, `ChipTheme`,
`FloatingActionButtonTheme`, `OutlinedButtonTheme` + `TextButtonTheme` (**add the 52 dp min height** so
Preview/Cancel match), `ProgressIndicatorTheme` (rounded), `PopupMenuTheme`. Keep the 4 existing themes.

---

## 13. Implementation phases

> Direction is **selected** ([§9.9](#99-chosen-direction--echobug-signature-locked)), so all phases are
> concrete. Recommended order is 0 → 8. Phases 0–3 and 6–8 are largely direction-agnostic foundation +
> hardening; Phases 4–5 apply the "EchoBug Signature" look and the locked per-screen concepts. Implementation
> has not begun — this is the planned sequence.

Each phase: **Purpose · Files · Risk · Regression risk · Dependencies · Testing · Rollback.**

**Phase 0 — Token foundation (direction-agnostic base)**
- *Purpose:* Add `Radii`, `Elevations`, `IconSizes`, `Motion`, `AppSemanticColors` extension, and the
  missing component themes (esp. `OutlinedButton`/`TextButton` min height, `NavigationBar`, `Slider`,
  `SegmentedButton`, `Dialog`, `SnackBar`, `ListTile`). Add a custom `TextTheme` + font.
- *Files:* `lib/core/theme/app_theme.dart` (+ new `app_tokens.dart`, `app_semantic_colors.dart`); `pubspec.yaml`
  (font). *Risk:* Low. *Regression:* Low (additive; existing 4 themes unchanged). *Deps:* none.
  *Testing:* golden/smoke on each screen light+dark; visual diff. *Rollback:* revert theme files.

**Phase 1 — Shared component library (no screen swaps yet)**
- *Purpose:* Build every component in [§11](#11-reusable-component-strategy) with tests, not yet wired.
- *Files:* new files under `lib/presentation/shared/`. *Risk:* Low. *Regression:* None (unused until Phase 2).
  *Deps:* Phase 0. *Testing:* widget tests per component (states, a11y semantics). *Rollback:* delete files.

**Phase 2 — Adopt shared components + dedupe (low-risk swaps)**
- *Purpose:* Replace duplicated inline widgets with the shared ones; fix raw `$e`, silent actions,
  progress-typography inconsistency, list padding/Card consistency, avatar radii, snackbar-then-pop.
- *Files:* home, profiles, history, settings, batch, dataset, processing, login, edit-profile (view code only).
  *Risk:* Low–Med. *Regression:* Low (behavior preserved; swap presentation). *Deps:* Phase 1.
  *Testing:* re-run `ui_walkthrough` + per-screen widget tests; manual per screen. *Rollback:* per-screen revert.

**Phase 3 — Dead code + wizard/editor consolidation**
- *Purpose:* Delete `profile_editor_screen.dart` (or revive on `ProfileSettingsForm`); replace wizard
  `_coverCard` with `CoverImageCard`; move wizard/calibrate onto shared `ProfileSettingsForm` +
  `LabeledSlider`/`LabeledSegmentedButton`; add in-flight save guard + `PopScope` unsaved-changes; guard
  preview `setFilePath`/`play`.
- *Files:* profile_wizard/*, profile_editor (delete), shared. *Risk:* Med–High. *Regression:* **High**
  (live authoring + preview + draft autosave). *Deps:* Phase 1–2. *Testing:* `calibration_walkthrough`
  integration test; manual create/edit/preview/save/draft-resume. *Rollback:* revert feature folder.

**Phase 4 — "EchoBug Signature" application (light + dark)**
- *Purpose:* Apply §9.9 tokens (Inter + mono numerals, signal accent + `AppSemanticColors`, radius/motion)
  and the locked per-screen concepts **H1, P1, W1, Pr1, DB1+DB2, Hi1, S1, L1, E1** — polished equally in
  light and dark. Animated progress ring/bar + spinning active stage; shared-axis wizard transitions.
  *Files:* `app_theme.dart` + tokens; each screen's view layer. *Risk:* Med. *Regression:* Med (layout
  recompose; **logic untouched**). *Deps:* Phases 0–3. *Testing:* full golden set light+dark + all
  integration walkthroughs. *Rollback:* revert per screen; theme is additive/tokened.

**Phase 5 — Audio identity + responsive (enhancements)**
- *Purpose:* Layer in B's identity and responsiveness — **W3/Pr3** waveform + level meters (`CustomPainter`
  + FFmpeg peak extraction, the deferred PROJECT_LOG feature), and **H3/P3** `NavigationRail` + two-pane/
  grid at ≥ tablet. All behind reduce-motion + low-end/32-bit capability guards with static fallbacks.
  *Files:* processing, calibrate, `MainShell`, profiles, home, new painters. *Risk:* Med–High.
  *Regression:* Med. *Deps:* Phase 4. *Testing:* perf profiling on low-end/32-bit device; tablet walkthrough;
  reduce-motion verification. *Rollback:* feature-guarded; static fallbacks remain.

**Phase 6 — Accessibility hardening**
- *Purpose:* Announced progress, non-color status everywhere, ≥ 48 dp audit, text-scale/overflow pass,
  focus order, `Semantics` labels, reduce-motion. *Files:* cross-cutting. *Risk:* Low. *Regression:* Low.
  *Deps:* Phases 2–5. *Testing:* TalkBack/VoiceOver pass; large-text-scale screenshots; contrast audit.
  *Rollback:* localized reverts.

**Phase 7 — Performance hardening**
- *Purpose:* Scope rebuilds (`select`/`Consumer`; migrate batch/processing run-state to `Notifier`),
  virtualize eager lists, remove sync `File.existsSync()` from `build`, add `cacheWidth/Height`, isolate
  Home preview state. *Files:* batch, processing, calibrate, home, shared cards. *Risk:* Low–Med.
  *Regression:* Low–Med (rebuild timing — verify streams/progress still update). *Deps:* Phase 2.
  *Testing:* timeline/rebuild profiling during a run + slider drag. *Rollback:* per-fix revert.

**Phase 8 — Polish & QA**
- *Purpose:* Empty/loading/error consistency, copy pass, final golden set, docs update. *Risk:* Low.

---

## 14. Regression risks

| Area | Risk | Mitigation |
|---|---|---|
| Audio preview lifecycle (calibrate) | High — player/render cancellation, `generating` state | Preserve `calibration_preview_controller` logic verbatim; only wrap `setFilePath`/`play` in try/catch; keep integration test green |
| Draft auto-save (wizard) | Med — debounce + create-vs-edit branching | Don't touch controller timing; verify draft-resume manually |
| Native FFmpeg cancellation (processing/dataset/batch) | High — orphaned sessions | Preserve `audioProcessor.cancel(id)`/cancellation tokens; add cancel to batch **without** changing the use case |
| Progress stream wiring | Med — rebuild-scope changes could drop updates | When adding `select`/`Notifier`, assert progress still ticks (test) |
| Scoped-storage write-back (dataset) | Med — output path logic | UI-only changes; do not touch filesystem services/mappers |
| `themeMode` reactivity | Low | Keep `themeModeProvider` + `ColorScheme.fromSeed` |
| Deleting `ProfileEditorScreen` | Very Low | Verified zero references; delete in its own commit |
| Font bundling | Low | Add to `pubspec` fonts; verify license; fallback to system |
| Motion on low-end/32-bit devices | Med | Reduce-motion guard; cap `CustomPainter`/blur; profile |
| Blur/glass (only if E chosen) | High | Cap layers; reduce-transparency fallback; low-end test |

---

## 15. Testing checklist

- [ ] `flutter analyze` clean; `flutter test` (host, 47) green after each phase.
- [ ] Integration tests still pass: `ui_walkthrough`, `calibration_walkthrough`, `apply_flow`, `batch`,
      `render`, `m4a`, `perf_cancel`.
- [ ] Per screen, light **and** dark: loading / empty / error / data / progress / success / failure states.
- [ ] Preview: generate → play → pause/stop → seek → error path (no stuck "Generating…").
- [ ] Wizard: create → autosave → leave/return (draft resume) → save (in-flight guard, no double-save) →
      unsaved-changes guard.
- [ ] Processing/Batch/Dataset: start → progress announced → cancel (native session cancelled) → success →
      failure banner (stream error) → retry (dataset).
- [ ] Batch: user can cancel and back out mid-run (no trap).
- [ ] A11y: TalkBack/VoiceOver reads progress %, stage, status (non-color); focus order sane.
- [ ] Touch targets ≥ 48 dp (recents, results, segmented, outlined/text buttons, app-bar actions).
- [ ] Text scale 200%: no overflow/clipping; app-bar/step header flexes.
- [ ] No raw `$e` visible anywhere; friendly error copy.
- [ ] Perf: no full-screen rebuild per progress tick / slider drag (timeline verified); growable lists
      virtualized; no jank on low-end/32-bit device.
- [ ] Contrast: section labels, status colors, on-glass/on-dark text meet AA (AAA for Direction G).

---

## 16. Decisions locked + defaults

Decisions made 2026-07-16:

| # | Decision | Choice |
|---|---|---|
| 1 | **Design direction** | **"EchoBug Signature"** — Hybrid: **A** (M3 Expressive, base/tokens) **+ B** (Studio Dark audio identity) **+ G** (accessibility rules, mandatory). See [§9.9](#99-chosen-direction--echobug-signature-locked). |
| 2 | **Theme emphasis** | **Both light & dark, polished equally.** |
| 5 | **`ProfileEditorScreen`** | **Delete** (verified dead code; removed in Phase 3). |

**Defaulted (not explicitly chosen — sensible defaults applied; override any time before its phase runs):**

| # | Item | Default applied | Alternatives |
|---|---|---|---|
| 3 | **Font** | **Inter** (UI) + **IBM Plex Mono** for numerals/metrics | Roboto Flex; IBM Plex Sans; system default |
| 4 | **Per-screen layout concepts** | **Analyst's picks** — H1, P1, W1, Pr1, DB1+DB2, Hi1, S1, L1, E1 (see [§10](#10-per-screen-layout-concepts-wireframes) table) | any alternate concept per screen |

**Next step:** implementation may begin at **Phase 0** (token foundation) per [§13](#13-implementation-phases).
Phases 0–3 build the foundation, shared components, and cleanup; Phases 4–5 apply the Signature look +
audio identity; Phases 6–8 harden a11y/perf and QA. Nothing is blocked. If you want to change the font or
any per-screen concept, say so before the relevant phase and this document will be updated first.

---

## 17. Acceptance criteria

A successful modernization means:

- **Behavior unchanged:** every existing flow (pick→preview→apply, profile create/edit/calibrate, batch,
  dataset batch, history open, settings, sign-in, edit profile) works exactly as before; all existing
  tests pass.
- **Consistency:** one component per concept; identical typography/affordance for the same idea on every
  screen; no more `headlineSmall` vs `displaySmall` progress, no mixed list styling, one cancel affordance.
- **Token compliance:** zero new magic numbers; all color/type/space/radius/elevation/icon/motion via tokens;
  the one `settings_screen` `EdgeInsets` outlier removed.
- **No dead/duplicated UI:** `ProfileEditorScreen` resolved; cover picker single-sourced; shared primitives adopted.
- **Accessibility:** WCAG AA (AAA for Direction G) — announced progress, non-color status, ≥ 48 dp targets,
  text-scale safe, no raw `$e`.
- **Performance:** no full-tree rebuild per progress tick or slider drag; growable lists virtualized; no sync
  I/O or full-res decode in `build`; smooth on low-end/32-bit devices.
- **Motion:** meaningful, reduce-motion-aware transitions and progress animation.
- **Modern & on-identity:** matches the chosen §9 direction; feels current and purpose-built for audio.

---

## 18. Implementation rules

1. **Read this plan first** before any UI change; changes must conform to it.
2. **UI-only:** never modify domain/data/services/DI/routing behavior/persistence/audio to achieve a visual goal.
3. **Follow existing conventions** (§2.1): feature folders, `<feature>_screen/_controller/_state`,
   `Routes`, `AppTheme`/tokens, `Result.fold`, private `_widget`/`_method` patterns.
4. **Token-first, no new magic numbers.** Extend `AppTheme`; don't inline literals.
5. **No unrequested refactors** and **no large architectural changes** without explicit approval.
6. **Extract before duplicating.** If a widget appears twice, make it a shared component.
7. **Every change ships accessible** (targets, contrast, semantics, text-scale, reduce-motion).
8. **Scope rebuilds and preserve stream/lifecycle behavior** when touching stateful screens.
9. **One concern per commit** (esp. dead-code deletion, theme, per-screen adoption) for clean rollback.
10. **Keep tests green** (analyze + host + integration) at every phase boundary.

---

## 19. Future enhancements

- Waveform preview + level meters (FFmpeg peak extraction + `CustomPainter`) — deferred in PROJECT_LOG;
  natural fit for Direction B/F, best as Phase 5+.
- Desktop/tablet two-pane + `NavigationRail` (SRS-specified; Phase 5).
- Profile "default" badge + set-default action (SRS-specified, not yet implemented).
- History search / filter / date grouping; failure detail + retry.
- Batch concurrency toggle (high-end devices) — UI for the existing one-line use-case option.
- Dataset: selectable match extensions (set already configurable), resume/audit via `DatasetJob` persistence.
- Real Google sign-in swap (one-line provider change) + gate the demo notice behind a build flag.
- Onboarding / first-run guidance; empty-state illustrations.
- Localization (`intl`) — dates already need it; groundwork for i18n.
- Theming: user-selectable accent / dynamic color (Android 12+ `dynamic_color`).

---

*End of plan. This is the source of truth for EchoBug UI work — update it as decisions are made, and keep
it accurate (validate, don't blindly trust, on every revisit).*
