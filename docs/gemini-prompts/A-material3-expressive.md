# EchoBug — Reimagined Experience · Gemini Mockup Prompts

**Everything is in this one file.** No other files are needed. Each screen below has a **complete,
self-contained prompt** for Google Gemini's image model (Gemini 2.5 Flash "Nano Banana", Google AI Studio,
or the Gemini API / Imagen). Open a code block, copy the whole thing, paste it into Gemini — it already
contains the app description, the full visual style, and the full reimagined layout.

**This is not a reskin.** The information architecture and flows are rethought for a better experience,
while keeping every existing feature and all app logic:
- **Home is a Launchpad** (greeting, big Single-file start, prominent Batch and Dataset cards, active
  backdrop, recent exports) — instead of a flat form with the batch/dataset buttons hidden in the app bar.
- **Single-file gets its own "Enhance" screen** with an inline **result preview** (hear the mix before
  exporting).
- **Creating a backdrop is a single live "Studio" screen** with a sticky preview player and A/B
  (original vs processed) — replacing the old 4-step wizard.
- **History becomes a replayable "Library"** where each export is a mini audio player.
- **Batch and Dataset are first-class dashboards.**

**Visual language: "EchoBug Signature"** = Material 3 Expressive + a professional audio identity
(waveforms, level meters, monospace numerals) + strong accessibility. Every prompt has a **light** and a
**dark** version, both fully written out.

**Bottom navigation everywhere:** Home · Backdrops · Library · Settings.

**Tips:** Gemini renders real on-screen text — proofread labels; if any look fuzzy, re-run and add "make
all UI text sharp and legible". Refine in the same chat ("keep everything identical but make the Apply
button bigger"). One screen per image.

---

## 1. Home — Launchpad

*Why it's better:* turns a flat form into a launchpad; the three ways to process (single, batch, dataset)
are all visible and prominent; the active backdrop and recent exports are surfaced for one-tap reuse.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app that enhances a voice recording by mixing it with a background-music "backdrop" (a saved audio profile) and exporting a polished file. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands, no device frame. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue tonal surfaces (#FFFFFF and #F4F6FB), a confident royal-blue #2E6CF6 primary, a signal-green #2E7D32 for active/success, a green-to-amber-to-red gradient for audio level meters. Large rounded shapes (cards ~24px radius, pill buttons), expressive Material 3 typography with big friendly titles and a monospace font (IBM Plex Mono) for all numbers, rounded Material Symbols icons, soft tonal elevation (depth from color not heavy shadow), subtle waveform motifs.

Screen — HOME (a launchpad): A top bar with a friendly greeting "Good evening" and a small "EchoBug" wordmark, plus a circular account avatar in the top-right. Below, a large primary hero card titled "Enhance a recording" with a subtle waveform graphic and a big blue pill button "Start" — this is the single-file quick start. Under it, a row of two prominent secondary cards side by side: "Batch" with a stacked-files icon and subtitle "Many files at once", and "Dataset" with a folder icon and subtitle "A whole folder", each with a small arrow. Next, an "Active backdrop" row: a compact rounded chip showing a colored dot, the name "Podcast Warm", a small play icon to hear it, and a "Change" chevron. Then a "Recent exports" section: a horizontal carousel of two mini cards, each with a small waveform thumbnail, a filename ("meeting_echobug.mp3"), a play button and a share icon. At the bottom, a Material bottom navigation bar with four tabs — Home (active, blue pill indicator), Backdrops, Library, Settings.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app that enhances a voice recording by mixing it with a background-music "backdrop" (a saved audio profile) and exporting a polished file. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands, no device frame. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with elevated tonal panels #16181D and subtle 1px borders, a royal-blue #2E6CF6 primary, a signal-green #3DDC84 for active/success with a soft glow, a green-to-amber-to-red gradient for audio level meters. Large rounded shapes (cards ~24px radius, pill buttons), expressive Material 3 typography with big friendly titles and a monospace font (IBM Plex Mono) in light grey for all numbers, rounded Material Symbols icons, soft tonal elevation, subtle waveform motifs.

Screen — HOME (a launchpad): A top bar with a friendly greeting "Good evening" and a small "EchoBug" wordmark, plus a circular account avatar in the top-right. Below, a large primary hero card titled "Enhance a recording" with a subtle glowing waveform graphic and a big blue pill button "Start" — this is the single-file quick start. Under it, a row of two prominent secondary cards side by side: "Batch" with a stacked-files icon and subtitle "Many files at once", and "Dataset" with a folder icon and subtitle "A whole folder", each with a small arrow. Next, an "Active backdrop" row: a compact rounded chip showing a colored dot, the name "Podcast Warm", a small play icon to hear it, and a "Change" chevron. Then a "Recent exports" section: a horizontal carousel of two mini cards, each with a small waveform thumbnail, a filename ("meeting_echobug.mp3"), a play button and a share icon. At the bottom, a Material bottom navigation bar with four tabs — Home (active, blue pill indicator), Backdrops, Library, Settings.
```

---

## 2. Enhance (single file)

*Why it's better:* a dedicated focused flow; the source shows as a real waveform you can play; backdrops
are a visual carousel instead of a dropdown; an inline **result preview** lets you hear the mix before you
commit; a sticky Export button shows the estimated output.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app that enhances a voice recording by mixing it with a background-music "backdrop" and exporting a polished file. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces (#FFFFFF and #F4F6FB), royal-blue #2E6CF6 primary, signal-green #2E7D32 for active/success, green-to-amber-to-red level meters, large rounded cards (~24px) and pill buttons, expressive Material 3 typography with a monospace font (IBM Plex Mono) for numbers, rounded Material Symbols icons, waveform graphics.

Screen — ENHANCE (single file): An app bar with a back chevron and the title "Enhance". First, a large "SOURCE" card showing the loaded recording as a horizontal blue waveform, with the filename "meeting.m4a" in bold, the duration "3:20 · 4.0 MB" in monospace, a round play button to hear the source, and a small "Change" text button. Next, a "BACKDROP" label above a horizontal scrollable carousel of rounded backdrop cards — each with a colored header, a name and a small spec ("Podcast Warm · MP3", "Lo-fi Study · WAV", "Interview Room · AAC"); the first card is highlighted as selected with a blue outline; a dashed "+ New" card sits at the end. Then an "OUTPUT PREVIEW" card that plays a 15-second preview of the mixed result: a green waveform, a play/pause button, a scrubber with monospace timecodes "0:04 / 0:15". Fixed at the bottom above the navigation, a wide blue filled pill button "Apply & Export" with a small line beneath it reading "MP3 · ~3:20 · −16 LUFS". At the very bottom, a Material bottom navigation bar — Home, Backdrops, Library, Settings.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app that enhances a voice recording by mixing it with a background-music "backdrop" and exporting a polished file. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary, signal-green #3DDC84 for active/success with a soft glow, green-to-amber-to-red level meters, large rounded cards (~24px) and pill buttons, expressive Material 3 typography with a monospace font (IBM Plex Mono) in light grey for numbers, rounded Material Symbols icons, glowing waveform graphics.

Screen — ENHANCE (single file): An app bar with a back chevron and the title "Enhance". First, a large "SOURCE" card showing the loaded recording as a horizontal blue glowing waveform, with the filename "meeting.m4a" in bold, the duration "3:20 · 4.0 MB" in monospace, a round play button to hear the source, and a small "Change" text button. Next, a "BACKDROP" label above a horizontal scrollable carousel of rounded backdrop cards — each with a colored header, a name and a small spec ("Podcast Warm · MP3", "Lo-fi Study · WAV", "Interview Room · AAC"); the first card is highlighted as selected with a blue outline; a dashed "+ New" card sits at the end. Then an "OUTPUT PREVIEW" card that plays a 15-second preview of the mixed result: a green waveform, a play/pause button, a scrubber with monospace timecodes "0:04 / 0:15". Fixed at the bottom above the navigation, a wide blue filled pill button "Apply & Export" with a small line beneath it reading "MP3 · ~3:20 · −16 LUFS". At the very bottom, a Material bottom navigation bar — Home, Backdrops, Library, Settings.
```

---

## 3. Backdrops — gallery

*Why it's better:* backdrops become a visual, browsable gallery with waveform thumbnails, a play-to-hear
button, a clear default marker, and searchable/filterable — instead of a plain text list.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; a "backdrop" is a saved audio profile (a background-music track plus processing settings) that gets mixed into recordings. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces (#FFFFFF and #F4F6FB), royal-blue #2E6CF6 primary, signal-green #2E7D32 for the default marker, large rounded cards (~24px), expressive Material 3 typography with a monospace font for numbers, rounded Material Symbols icons, waveform graphics.

Screen — BACKDROPS (a visual gallery): An app bar with the title "Backdrops" and a search icon. Beneath it, a row of filter chips: "All" (selected), "MP3", "AAC", "WAV". The body is a 2-column grid of rounded backdrop cards. Each card has a colored top band (a different hue per card), a small horizontal waveform thumbnail, a bold name, a row of small spec chips, and a tiny play button to hear the music. Card 1 "Podcast Warm" shows a green star "Default" marker and chips "MP3 · 20%". Card 2 "Lo-fi Study" chips "WAV · 30%". Card 3 "Interview Room" chips "AAC · 15%". Card 4 "Rain Ambience" chips "MP3 · 25%". Each card has a small three-dot overflow menu. A blue extended floating action button labeled "New backdrop" with a plus icon sits bottom-right. At the bottom, a Material bottom navigation bar — Home, Backdrops (active, blue pill indicator), Library, Settings.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; a "backdrop" is a saved audio profile (a background-music track plus processing settings) that gets mixed into recordings. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary, signal-green #3DDC84 for the default marker with a soft glow, large rounded cards (~24px), expressive Material 3 typography with a monospace font in light grey for numbers, rounded Material Symbols icons, glowing waveform graphics.

Screen — BACKDROPS (a visual gallery): An app bar with the title "Backdrops" and a search icon. Beneath it, a row of filter chips: "All" (selected), "MP3", "AAC", "WAV". The body is a 2-column grid of rounded backdrop cards. Each card has a colored top band (a different, slightly desaturated hue per card), a small horizontal waveform thumbnail, a bold name, a row of small spec chips, and a tiny play button to hear the music. Card 1 "Podcast Warm" shows a glowing green star "Default" marker and chips "MP3 · 20%". Card 2 "Lo-fi Study" chips "WAV · 30%". Card 3 "Interview Room" chips "AAC · 15%". Card 4 "Rain Ambience" chips "MP3 · 25%". Each card has a small three-dot overflow menu. A blue extended floating action button labeled "New backdrop" with a plus icon sits bottom-right. At the bottom, a Material bottom navigation bar — Home, Backdrops (active, blue pill indicator), Library, Settings.
```

---

## 4. Backdrop Studio — create/edit (single live screen)

*Why it's better:* replaces the 4-step wizard with one powerful screen; a **sticky live preview** with
**A/B (original vs processed)** and level meters stays visible while you tune grouped control cards — far
fewer taps, and you always hear what you're changing.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; this screen creates/edits a "backdrop" (a background-music track plus audio-processing settings). Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces (#FFFFFF and #F4F6FB), royal-blue #2E6CF6 primary, signal-green #2E7D32 for active levels, a green-to-amber-to-red gradient for level meters, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) for all numbers, rounded Material Symbols icons, waveform graphics, Material 3 segmented buttons and switches.

Screen — BACKDROP STUDIO (one screen, no wizard steps): An app bar with a back chevron, the title "Backdrop Studio", and a "Save" text action. A compact header row with a small rounded cover-art thumbnail and an editable name field showing "Podcast Warm". Directly below, a STICKY elevated preview player card (light-blue tonal fill): a blue waveform, a round play/pause button, a scrubber with monospace timecodes "0:04 / 0:15", an "A/B" pill toggle labeled "Original / Processed", and two small vertical level meters labeled "Voice" and "Music" using the green-to-amber-to-red gradient. Then a scroll of grouped control cards: a "MUSIC" card with a mini waveform of the background track and a "Change" button; a "LEVELS" card with two sliders "Voice 100%" and "Music 20%" (monospace values) each with a tiny meter; a "NOISE & VOICE" card with a segmented control [Off · Mild · Medium · Aggressive] ("Medium" selected) and a "Voice enhancement" switch on; a "DYNAMICS" card with a ducking segmented control [Off · Light · Medium · Strong] ("Medium") and two small "Fade in 0.0s" and "Fade out 0.0s" sliders; an "OUTPUT" card with a "Normalize" switch on, a format segmented control [MP3 · AAC · WAV] ("MP3"), and a small estimated-output line "MP3 · −16 LUFS · ~3:20". Fixed at the bottom, a wide blue filled pill button "Save backdrop".
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; this screen creates/edits a "backdrop" (a background-music track plus audio-processing settings). Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary, signal-green #3DDC84 for active levels with a soft glow, a green-to-amber-to-red gradient for level meters, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) in light grey for all numbers, rounded Material Symbols icons, glowing waveform graphics, Material 3 segmented buttons and switches.

Screen — BACKDROP STUDIO (one screen, no wizard steps): An app bar with a back chevron, the title "Backdrop Studio", and a "Save" text action. A compact header row with a small rounded cover-art thumbnail and an editable name field showing "Podcast Warm". Directly below, a STICKY elevated preview player card (dark blue tonal fill with a subtle glow): a blue waveform, a round play/pause button, a scrubber with monospace timecodes "0:04 / 0:15", an "A/B" pill toggle labeled "Original / Processed", and two small vertical level meters labeled "Voice" and "Music" using the green-to-amber-to-red gradient. Then a scroll of grouped control cards: a "MUSIC" card with a mini waveform of the background track and a "Change" button; a "LEVELS" card with two sliders "Voice 100%" and "Music 20%" (monospace values) with signal-green fills and tiny meters; a "NOISE & VOICE" card with a segmented control [Off · Mild · Medium · Aggressive] ("Medium" selected) and a "Voice enhancement" switch on; a "DYNAMICS" card with a ducking segmented control [Off · Light · Medium · Strong] ("Medium") and two small "Fade in 0.0s" and "Fade out 0.0s" sliders; an "OUTPUT" card with a "Normalize" switch on, a format segmented control [MP3 · AAC · WAV] ("MP3"), and a small estimated-output line "MP3 · −16 LUFS · ~3:20". Fixed at the bottom, a wide blue filled pill button "Save backdrop".
```

---

## 5. Processing (running)

*Why it's better:* a satisfying, informative moment — a big progress ring with an animated waveform
filling inside, an ETA, and an animated stage checklist — instead of a plain bar with a static icon.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app that renders enhanced audio through a multi-stage pipeline. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, signal-green #2E7D32 for completed steps, large rounded shapes, expressive Material 3 typography with a monospace font (IBM Plex Mono) for numbers, rounded Material Symbols icons, waveform graphics.

Screen — PROCESSING (full-screen, no bottom navigation): Centered near the top, a large circular progress ring filled to about 62% in royal blue, with an animated blue waveform filling inside the ring, a big monospace "62%" in the center, and "~0:40 left" beneath. Below, a vertical stage checklist: "Preparing" and "Reducing noise" with green checkmarks (done), "Enhancing voice" as the current step with a blue spinner and slightly bolder text, then dimmed pending rows "Mixing music", "Applying ducking", "Applying fades", "Normalizing", "Exporting". At the bottom center, an outlined "Cancel" button of comfortable size.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app that renders enhanced audio through a multi-stage pipeline. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary with a soft glow, signal-green #3DDC84 for completed steps, large rounded shapes, expressive Material 3 typography with a monospace font (IBM Plex Mono) in near-white for numbers, rounded Material Symbols icons, glowing waveform graphics.

Screen — PROCESSING (full-screen, no bottom navigation): Centered near the top, a large circular progress ring filled to about 62% in glowing royal blue, with an animated blue waveform filling inside the ring, a big monospace near-white "62%" in the center, and "~0:40 left" beneath. Below, a vertical stage checklist: "Preparing" and "Reducing noise" with signal-green checkmarks (done), "Enhancing voice" as the current step with a blue spinner, a faint blue glow, and slightly bolder text, then dimmed pending rows "Mixing music", "Applying ducking", "Applying fades", "Normalizing", "Exporting". At the bottom center, an outlined "Cancel" button of comfortable size.
```

---

## 6. Result (success)

*Why it's better:* processing ends on a rewarding, action-oriented moment — play the export right there,
then Share/Open or start another — instead of a plain success line.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app, shown right after a successful export. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, signal-green #2E7D32 for success, large rounded cards (~24px) and pill buttons, expressive Material 3 typography with a monospace font for numbers, rounded Material Symbols icons, waveform graphics.

Screen — RESULT (success, full-screen, no bottom navigation): Centered, a green circular success check with a soft celebratory feel and a headline "Export ready". Below, a card containing a mini audio player for the finished file: a green waveform, a play button, the filename "meeting_echobug.mp3" and monospace "3:20 · MP3 · 4.6 MB". Then a row of two prominent action buttons: a blue filled "Share" button and an outlined "Open" button. Beneath them, two text buttons "Enhance another" and "Done". Calm, rewarding, clearly legible.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app, shown right after a successful export. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary, signal-green #3DDC84 for success with a soft glow, large rounded cards (~24px) and pill buttons, expressive Material 3 typography with a monospace font in light grey for numbers, rounded Material Symbols icons, glowing waveform graphics.

Screen — RESULT (success, full-screen, no bottom navigation): Centered, a glowing green circular success check with a soft celebratory feel and a headline "Export ready". Below, a card containing a mini audio player for the finished file: a green waveform, a play button, the filename "meeting_echobug.mp3" and monospace "3:20 · MP3 · 4.6 MB". Then a row of two prominent action buttons: a blue filled "Share" button and an outlined "Open" button. Beneath them, two text buttons "Enhance another" and "Done". Calm, rewarding, clearly legible.
```

---

## 7. Batch dashboard (running)

*Why it's better:* batch is a first-class dashboard with clear overall + current-file progress and a live
results list — reached from a prominent Home card, not a hidden app-bar icon.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app, processing a batch of many recordings one after another with the same backdrop. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, signal-green #2E7D32 for success and red for failure, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) for all numbers, rounded Material Symbols icons, rounded progress bars.

Screen — BATCH (running, full-screen, no bottom navigation): An app bar titled "Batch". At the top, a large overall-progress card: a monospace heading "4 / 12 files", a thick rounded blue progress bar filled about 33%, and the backdrop name "Podcast Warm" as a small chip. Below, a "Current file" card: the filename "interview_03.m4a", a per-file rounded progress bar, and the current stage label "Mixing music". Then a scrollable results list of compact rows with leading status icons: a few completed rows with green checks ("clip_01.m4a — done"), one red failure row ("clip_02.m4a — failed"), and dimmed upcoming rows. At the bottom, an outlined "Cancel" button. Status shown with icon + label + color.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app, processing a batch of many recordings one after another with the same backdrop. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary with a soft glow, signal-green #3DDC84 for success and red for failure, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) in light grey for all numbers, rounded Material Symbols icons, rounded progress bars.

Screen — BATCH (running, full-screen, no bottom navigation): An app bar titled "Batch". At the top, a large overall-progress card: a monospace heading "4 / 12 files", a thick rounded blue progress bar filled about 33%, and the backdrop name "Podcast Warm" as a small chip. Below, a "Current file" card: the filename "interview_03.m4a", a per-file rounded progress bar, and the current stage label "Mixing music". Then a scrollable results list of compact rows with leading status icons: a few completed rows with signal-green checks ("clip_01.m4a — done"), one red failure row ("clip_02.m4a — failed"), and dimmed upcoming rows. At the bottom, an outlined "Cancel" button. Status shown with icon + label + color.
```

---

## 8. Dataset dashboard (running)

*Why it's better:* the folder workflow gets clear scan/progress feedback and **labeled** stat tiles
(done/failed/skipped) instead of icon-only counts, reached from a prominent Home card.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app, recursively processing every matching file inside a chosen folder ("dataset") with the same backdrop. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, signal-green #2E7D32 for success, amber for failure, grey for skipped, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) for all numbers, rounded Material Symbols icons, rounded progress bars.

Screen — DATASET (running, full-screen, no bottom navigation): An app bar titled "Dataset". At the top, a large progress card: a monospace heading "128 / 340 files", a thick rounded blue progress bar filled about 38%, and a "Current" row with a folder icon and "Amalki › track_07.m4a" in monospace, truncated with an ellipsis. Below, a row of three labeled stat tiles: a green "124 done" tile with a check icon, a red "3 failed" tile with an X icon, and a grey "1 skipped" tile with a skip icon — each shows an icon, a monospace number and a text label. Below the tiles, a small "elapsed 02:14" line in monospace. At the bottom, an outlined "Cancel" button.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app, recursively processing every matching file inside a chosen folder ("dataset") with the same backdrop. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary with a soft glow, signal-green #3DDC84 for success, amber for failure, grey for skipped, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) in light grey for all numbers, rounded Material Symbols icons, rounded progress bars.

Screen — DATASET (running, full-screen, no bottom navigation): An app bar titled "Dataset". At the top, a large progress card: a monospace heading "128 / 340 files", a thick rounded blue progress bar filled about 38%, and a "Current" row with a folder icon and "Amalki › track_07.m4a" in monospace, truncated with an ellipsis. Below, a row of three labeled stat tiles as dark tonal panels: a "124 done" tile with a green check icon, a "3 failed" tile with a red X icon, and a "1 skipped" tile with a grey skip icon — each shows an icon, a monospace number and a text label. Below the tiles, a small "elapsed 02:14" line in monospace. At the bottom, an outlined "Cancel" button.
```

---

## 9. Library (exports)

*Why it's better:* History becomes a Library where every past export is a playable mini-player with a
waveform thumbnail, searchable and filterable, with share/open and retry-on-failure.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; this screen is a library of past exported audio files. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, signal-green #2E7D32 for success and red for failure, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) for durations, rounded Material Symbols icons, waveform thumbnails.

Screen — LIBRARY (exports): An app bar with the title "Library" and a search icon. Beneath, filter chips "All" (selected), "Success", "Failed". The body is grouped by date with small headers. Under "Today": a rounded card that is a mini audio player — a round play button, a small green waveform thumbnail, the filename "meeting_echobug.mp3" in bold, a subtitle "Podcast Warm · 12s" (monospace duration), a green "Done" status pill, and share and open icons on the right. Under "Earlier": a card with a red waveform, "notes_echobug.mp3", a red "Failed" status pill, and a "Retry" button on the right. At the bottom, a Material bottom navigation bar — Home, Backdrops, Library (active, blue pill indicator), Settings.
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; this screen is a library of past exported audio files. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast, status shown by icon + label + color.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary, signal-green #3DDC84 for success and red for failure, large rounded cards (~24px), expressive Material 3 typography with a monospace font (IBM Plex Mono) in light grey for durations, rounded Material Symbols icons, glowing waveform thumbnails.

Screen — LIBRARY (exports): An app bar with the title "Library" and a search icon. Beneath, filter chips "All" (selected), "Success", "Failed". The body is grouped by date with small headers. Under "Today": a rounded card that is a mini audio player — a round play button, a small green waveform thumbnail, the filename "meeting_echobug.mp3" in bold, a subtitle "Podcast Warm · 12s" (monospace duration), a green "Done" status pill, and share and open icons on the right. Under "Earlier": a card with a red waveform, "notes_echobug.mp3", a red "Failed" status pill, and a "Retry" button on the right. At the bottom, a Material bottom navigation bar — Home, Backdrops, Library (active, blue pill indicator), Settings.
```

---

## 10. Settings

*Why it's better:* an account header card up top, clearly grouped setting cards, and a separated red
"Danger zone" so destructive actions can't be hit by accident.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, red for destructive actions, large rounded cards (~24px), expressive Material 3 typography with a monospace font for path/values, rounded Material Symbols icons, Material 3 switches and segmented buttons.

Screen — SETTINGS: An app bar with the title "Settings". At the top, an account header card: a circular avatar, the name "Demo User", the email "demo.user@gmail.com" in grey, and an "Edit" button. Below, grouped setting cards with small section labels. "EXPORT" card: a "Folder" row showing "/Music/Srotas Audio" in monospace with an edit icon, and a "Format" row with a "MP3" selector. "APPEARANCE" card: a "Theme" row with a segmented control [System · Light · Dark] ("System" selected). "GENERAL" card: two switch rows "Auto-open output folder" (on) and "Enable logging" (off). "STORAGE" card: a "Clear cache" row with a chevron. Finally a separate red-tinted "Danger zone" card with a "Reset app" row in red and a warning icon. At the bottom, a Material bottom navigation bar — Home, Backdrops, Library, Settings (active, blue pill indicator).
```

### DARK

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, DARK mode: near-black background #0E0F12 with tonal panels #16181D and subtle 1px borders, royal-blue #2E6CF6 primary, red for destructive actions, large rounded cards (~24px), expressive Material 3 typography with a monospace font in light grey for path/values, rounded Material Symbols icons, Material 3 switches and segmented buttons.

Screen — SETTINGS: An app bar with the title "Settings". At the top, an account header card: a circular avatar, the name "Demo User", the email "demo.user@gmail.com" in grey, and an "Edit" button. Below, grouped setting cards with small section labels. "EXPORT" card: a "Folder" row showing "/Music/Srotas Audio" in monospace with an edit icon, and a "Format" row with a "MP3" selector. "APPEARANCE" card: a "Theme" row with a segmented control [System · Light · Dark] ("Dark" selected). "GENERAL" card: two switch rows "Auto-open output folder" (on) and "Enable logging" (off). "STORAGE" card: a "Clear cache" row with a chevron. Finally a separate red "Danger zone" card with a "Reset app" row in red and a warning icon. At the bottom, a Material bottom navigation bar — Home, Backdrops, Library, Settings (active, blue pill indicator).
```

---

## 11. Sign in

*Why it's better:* a calm, centered, trustworthy first screen; sign-in is clearly optional and offline.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; a Google-only sign-in screen. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, large rounded shapes (~24px), expressive Material 3 typography, rounded Material Symbols icons.

Screen — SIGN IN: An app bar with a back chevron and title "Sign in". Centered hero: a rounded brand mark — an audio graphic-equalizer glyph inside a blue tonal circle — a bold headline "Sign in to EchoBug", and a short grey subtitle noting the app works fully offline. Lower: a full-width tonal "Continue with Google" button with the multicolor Google G, small helper text beneath, and a subtle rounded info banner (light-blue tonal fill, info icon) saying sign-in is optional and data stays on the device. Calm, centered, generous spacing.
```

### DARK

```text
Same screen and layout as the Sign in LIGHT prompt above, but DARK mode: near-black background #0E0F12, tonal panels #16181D with subtle 1px borders, royal-blue #2E6CF6 primary, the brand mark's blue circle has a soft glow, the info banner is a dark blue tonal fill; keep the "Continue with Google" button, headline "Sign in to EchoBug", offline subtitle, and all layout identical.
```

---

## 12. Edit profile

*Why it's better:* a clean single-column form with one clear save action and a read-only email cue.

### LIGHT

```text
Create a high-fidelity UI mockup of a single mobile app screen for EchoBug, an offline audio app; edit the local user profile. Flat 2D interface design at Figma/Dribbble quality, portrait phone, tall 9:19.5 aspect ratio, realistic mobile status bar, 8px grid, comfortable margins, sharp legible text. No 3D phone, no photo, no hands. Accessible: touch targets look ≥48px, high contrast.

Visual style — EchoBug Signature, Material 3 Expressive with a pro-audio identity, LIGHT mode: bright white and soft grey-blue surfaces, royal-blue #2E6CF6 primary, rounded 12px outlined text fields and rounded 24px shapes, expressive Material 3 typography, rounded Material Symbols icons.

Screen — EDIT PROFILE: An app bar with the title "Edit profile" and a single "Save" text action. At the top center, a large circular avatar with a "Change photo" text button beneath. Then a single-column form of rounded outlined text fields, each with a leading icon and a floating label: "Display name" (filled with a sample name), "Email" shown disabled/read-only with a small "from Google" hint and greyed styling, "Phone", "Company", and "Role". At the bottom, a single full-width blue filled pill button "Save changes". Comfortable spacing between fields.
```

### DARK

```text
Same screen and layout as the Edit profile LIGHT prompt above, but DARK mode: near-black background #0E0F12, tonal panels #16181D with subtle 1px borders, royal-blue #2E6CF6 primary, outlined text fields on the dark surface, the email field dimmed as read-only; keep the avatar with "Change photo", the fields (Display name, Email from Google, Phone, Company, Role), the "Save changes" button, and all layout identical.
```

---

## Notes

- These are **mockups for review only**. No app UI will be built until you approve the look and the new
  flows. When you've generated a few, tell me which screens/ideas land and what to change.
- All existing features and logic are preserved; this reimagines **placement and flow**, not behavior.
- If Gemini garbles any label, re-run with "make all UI text sharp and legible", or ask me to tighten that
  specific prompt.
