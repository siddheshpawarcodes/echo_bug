# EchoBug — Claude Design prompts for the remaining screens

Companion to the existing **EchoBug Launchpad Redesign** project
(`EchoBug.dc.html`, project id `6f2ba066-a930-40ab-bab3-b0493f6fa365`), which already
covers the four bottom-nav tabs: Home, Backdrops, Library, Settings.

This covers the **six screens that project doesn't have yet** — the ones those tabs push
into. They're pulled straight from the real Flutter implementation (`lib/presentation/features/...`)
so the generated design matches actual app behavior, not a generic guess.

**How to use:**
1. Open the same **EchoBug Launchpad Redesign** project in Claude Design (same chat if you
   still have it — that's how style carries forward automatically; otherwise paste the
   **Style anchor** block below first).
2. Paste one screen prompt at a time, in its own turn. Let each one finish before the next —
   Claude Design will keep the same visual language once it's established.
3. Once generated, tell me and I'll pull the new files into the app via `DesignSync` the same
   way I pulled `EchoBug.dc.html`.

---

## Style anchor (paste once, only if starting a fresh chat)

> Continue the EchoBug design system from `EchoBug.dc.html` exactly. Dark mode surfaces:
> `#0E0F12` background, `#16181D` cards, `#202329` secondary surfaces, hairline borders at
> ~7% white. Light mode: `#F8F4F0` background, `#FFFFFF` cards, `#F6ECE5` secondary surfaces,
> hairline borders at ~8% dark-brown. Primary accent is coral `#F2714E`; the hero/gradient
> surfaces use `#FF8A64 → #E9502F`. Success/active color is `#35E0A6` in dark and `#0FA579` in
> light. Body type is Roboto Flex; every number, timecode, filename, and percentage is set in
> IBM Plex Mono. Icons are Material Symbols Rounded. Cards are 22–26px rounded corners with a
> flat tonal fill (no heavy shadows); buttons are tall filled pills; chips are pill-shaped.
> The recurring "waveform" motif (thin vertical bars, idle low / animated when active) shows up
> anywhere audio is playing or being processed. These new screens are **pushed full-screen**
> (not part of the Home/Backdrops/Library/Settings bottom tab bar) — most have a plain app bar
> with a back chevron instead of the tab bar, so don't include the bottom nav on them.

---

## 1. Processing screen

*Reached by tapping Start/Apply on Home or Enhance. Pushed full-screen, no bottom nav. Back is
hidden until the job finishes or fails (`PopScope`).*

```text
Generate the "Processing" screen for EchoBug, in the exact same visual system as
EchoBug.dc.html (dark and light). App bar just says "Processing", no back button while running.

It has three states — show all three:

STATE 1 — In progress: a large IBM-Plex-Mono percentage number (e.g. "42%") top-left, a rounded
linear progress bar beneath it, then a vertical checklist of 8 pipeline stages in order:
"Preparing…", "Reducing noise…", "Enhancing voice…", "Mixing music…", "Applying ducking…",
"Applying fades…", "Normalizing…", "Exporting…". Each row has a leading icon: a filled coral
check-circle for completed steps, a spinning coral "autorenew" icon for the current step, and a
dim empty circle for pending steps — completed/active labels are full-opacity, pending labels are
dimmed. At the bottom, a centered text button "Cancel" with a small close icon.

STATE 2 — Success: centered layout, a large coral filled check-circle icon, "Completed" title,
a mono subtitle "Saved as meeting_echobug.mp3", a coral filled pill button "Open file", and a
plain text button "Done" beneath it.

STATE 3 — Failed: centered layout, a large red/error outline icon, "Failed" title, a plain
error message ("FFmpeg process was interrupted."), and a coral filled pill button "Back".
```

---

## 2. New / Edit Backdrop (calibration wizard)

*4-step guided flow (`ProfileWizardScreen`). Top of the app bar shows "Step X of 4 · <title>"
with a thin progress bar. Bottom has Back / Next buttons, "Save profile" on the last step.*

```text
Generate the 4-step "New Backdrop" wizard for EchoBug, same visual system as EchoBug.dc.html.
App bar title "New Backdrop" (or "Edit Backdrop"), with a step indicator below it: "Step 2 of 4 ·
Background music" style text plus a thin rounded progress bar. Bottom nav bar of the wizard itself
(not the app's tab bar) has an outlined "Back" pill button and a coral filled "Next" pill button
side by side (last step's button reads "Save profile" instead of "Next").

Show all 4 steps, each as its own screen:

STEP 1 — "Profile info": a text field "Profile name" (hint "e.g. Corporate Intro") and a
multi-line text field "Description (optional)" (hint "e.g. Used for customer training videos").

STEP 2 — "Background music": a rounded card that's a file picker — empty state shows a music-note
icon, "No background music", "Tap to choose a track (optional)"; filled state shows the picked
filename. Below it, a second card for an optional cover-art image (empty: image icon + "No cover
image (thumbnail)"; filled: a small thumbnail + filename), with a small caption below explaining
the thumbnail only embeds into formats that support it.

STEP 3 — "Calibration sample": explanatory text ("Pick a sample voice recording. It's used only to
calibrate and preview — never part of your exported files.") above one file-picker card (empty:
mic icon + "No calibration sample"; filled: filename).

STEP 4 — "Calibrate" (the busiest screen): at top, a tonal "Live preview" card — "Live preview
(first 15s)" title, a coral "Preview" pill button with a play icon, and once generated a compact
seek bar with mono timecodes ("0:04 / 0:15") and a play/pause icon next to it. Below that, in
order: a labeled slider "Audio volume" (0–100%, shown as e.g. "82%" in mono on the right), a
labeled slider "Background music volume" (0–100%), a segmented control "Noise reduction" with 4
options (Off / Mild / Medium / Aggressive), a switch row "Voice enhancement" (subtitle "Speech EQ,
compression, presence"), a segmented control "Ducking" with 4 options (Off / Light / Medium /
Strong), two labeled sliders "Fade in" and "Fade out" (0–10s, mono "s" values), a switch row
"Loudness normalization" (subtitle "Consistent volume, no clipping"), a segmented control "Output
format" with 3 options (MP3 / AAC / WAV), and finally a summary card "Estimated output settings"
listing the chosen values as a compact mono line separated by " · ".
```

---

## 3. Batch processing

*Add up to 50 files, pick one Backdrop, process sequentially (`BatchScreen`). Pushed screen,
blocks back-navigation while running.*

```text
Generate the "Batch processing" screen for EchoBug, same visual system as EchoBug.dc.html.
App bar title "Batch processing". Show all 3 states:

STATE 1 — Selection: header row "Files (12/50)" with a coral text button "+ Add files" on the
right. Below, a scrollable list of picked files, each a compact row with an audio-file icon,
the filename, and a small "×" remove button. Beneath the list, a "Backdrop" dropdown selector
(pick from saved backdrops), then a wide coral filled pill button "Apply to 12 files".

STATE 2 — Running: a large mono "58% overall" title, a rounded overall progress bar, then
"File 4 of 12" + the current filename (mono, truncated) + the current stage label in coral
("Mixing music…"), and a second slimmer progress bar for just that file's progress. Below,
a live-growing results list: each finished file gets a compact row with a check/error icon,
filename, and either the output name or an error message in red.

STATE 3 — Summary: a tonal card "Done — 11 succeeded, 1 failed" with a check icon, the full
results list beneath it (same rows as state 2), and a wide coral "Done" button at the bottom.
```

---

## 4. Dataset batch processing

*Pick a root folder + filename suffixes + a Backdrop, process every matching file recursively,
mirroring the source tree under `Music/EchoBug/` (`DatasetBatchScreen`).*

```text
Generate the "Dataset batch processing" screen for EchoBug, same visual system as
EchoBug.dc.html. App bar title "Dataset batch processing". Show all 3 states:

STATE 1 — Setup: a "Dataset folder" label above a rounded card (folder icon, chosen path or
"Select dataset folder", "Tap to change"). A "Suffixes" label above a text field (hint "_eng",
helper text 'Add one or more; matches "<suffix>.m4a"') with a small round "+" button beside it;
below, a wrap of removable pill chips for added suffixes (e.g. "_eng", "_hindi"). A "Profile"
label above a Backdrop dropdown. A tonal info card "Where files are saved" explaining: "Processed
files go to Music/EchoBug, keeping your original folder layout. Each file gets the "_echobug"
suffix.", with a small mono example path underneath. A wide coral "Start processing" button at
the bottom.

STATE 2 — Processing: first briefly "Scanning dataset…" with a spinner, then a mono "34% overall"
title + rounded progress bar, "Current folder" + its path (mono, truncated), "Current file" + its
name (mono, truncated), a slimmer per-file progress bar, a bold count "142 / 400", a row of three
small counters (green check + success count, red error + failure count, grey skip icon + skipped
count), and an outlined "Cancel processing" button pinned near the bottom.

STATE 3 — Completion: a status card ("Completed" with a check icon, or "Cancelled" with an X, in
red) — then a clean list of label/value rows: Total files, Processed, Successful, Failed, Skipped,
Duration (mm:ss). If there were failures, an expandable "View failed files (3)" card listing each
failed filename with its error in red, plus an outlined "Retry failed files (3)" button. A wide
coral "Process another dataset" button at the very bottom.
```

---

## 5. Sign in

*Optional Google sign-in, reached from Settings (`LoginScreen`). Simple, centered, pushed screen.*

```text
Generate the "Sign in" screen for EchoBug, same visual system as EchoBug.dc.html. Plain app bar
with just a back chevron, no title. Centered vertical layout: a large circular tonal avatar with
the EchoBug waveform/equalizer glyph inside, "Sign in to EchoBug" as a bold headline, then a short
centered description: "Sign in with Google to personalise the app and manage your profile. Your
details stay on this device." Below some breathing room, a wide tonal pill button "Continue with
Google" with the Google "G" icon (show a small spinner + "Signing in…" as an alternate busy state).
Beneath it, small centered caption text: "New here? Signing in with Google also creates your
account." At the very bottom, a low-emphasis tonal info card with an info icon: "Demo sign-in: a
sample Google account is used."
```

---

## 6. Edit account profile

*Signed-in user edits display name, photo, phone, company, role. Email is read-only
(`EditProfileScreen`). Pushed screen with a "Save" text action in the app bar.*

```text
Generate the "Edit profile" screen for EchoBug, same visual system as EchoBug.dc.html. App bar
title "Edit profile" with a coral "Save" text button on the right. Centered at the top: a large
circular avatar (photo or initial), with two small text buttons beneath it — "Change photo" and
"Remove" (only shown when a photo is set). Below that, a vertical form: "Display name" (person
icon prefix), "Email (from Google)" (envelope icon prefix, greyed-out/read-only styling), "Phone
number" (phone icon prefix), "Company" (briefcase icon prefix), "Role / job title" (badge icon
prefix) — all rounded filled text fields matching the app's input style. A wide coral filled pill
button "Save changes" at the bottom (with a small spinner + disabled state while saving).
```
