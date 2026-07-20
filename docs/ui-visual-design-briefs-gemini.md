# EchoBug — Visual Mockup Prompts for **Google Gemini**

> **Gemini-tailored companion** to [ui-visual-design-briefs.md](ui-visual-design-briefs.md) (the
> tool-agnostic version) and [ui-modernization-plan.md](ui-modernization-plan.md). Same design intent —
> rewritten for how **Gemini's image model** actually likes to be prompted.
>
> **Works with:** Gemini app (2.5 Flash "Nano Banana" image generation), **Google AI Studio**, and the
> **Gemini API / Vertex AI Imagen**. All prompts here are plain natural language — paste them straight in.
>
> **No implementation** starts until you've generated and approved these visuals (plan §16 / approval gate).
>
> **Selected direction:** "EchoBug Signature" = **Material 3 Expressive base + pro-audio identity + strong
> accessibility**, in **light and dark** (plan §9.9). Full per-screen prompts are in §4; all 7 directions
> are in §3; a 7-way comparison is in §5.

---

## 1. How to prompt Gemini for UI mockups (read first)

Gemini is different from Midjourney/DALL·E — lean into its strengths:

1. **Write conversational, narrative descriptions, not keyword lists.** Describe the screen the way you'd
   explain it to a designer: "Create a mockup of… At the top there is… Below that…". Gemini follows
   structured prose extremely well.
2. **It renders real, legible text.** Put the actual labels in quotes ("meeting.m4a", "Apply", "62%") and
   Gemini will place them accurately — its biggest advantage for UI work. Ask explicitly for
   "sharp, legible UI text".
3. **State aspect ratio in words** (no `--ar` flags): say **"portrait phone screen, tall 9:19.5 aspect
   ratio"**. In the API you can also set `aspectRatio` / `imageConfig`.
4. **Iterate by editing, don't restart.** Gemini's superpower is multi-turn: after a good image, say
   *"Keep everything identical but switch to dark mode"* or *"same screen, make the Apply button larger"*.
   See the recipes in §6.
5. **Use reference images.** You can **upload a hand-drawn wireframe or a screenshot of the current app**
   and say *"turn this into a high-fidelity mockup in the EchoBug Signature style described below"* — Gemini
   will preserve the layout and restyle it. Great for matching the plan's §10 wireframes exactly.
6. **Lock the look once, then batch.** Establish the style on the Home screen, then start each subsequent
   screen with *"In the exact same visual style as the previous EchoBug screen, now create…"* for a
   consistent set.
7. **One screen per image.** Ask for a single app screen; if you want a set, request them one at a time in
   the same chat so Gemini carries the style forward.

**Reusable opening line** (Gemini keeps context, so you usually paste this once per chat):

> "You are designing a high-fidelity UI mockup for a mobile app called **EchoBug**, an offline
> audio-processing tool that mixes a voice recording with a background-music 'backdrop' and exports it.
> Render a single **portrait phone screen, tall 9:19.5 aspect ratio**, as a clean flat 2D interface design
> (Figma/Dribbble quality — not a 3D phone, not a photo, no hands). Include a realistic mobile status bar,
> align everything to an 8px grid with comfortable margins, and make **all UI text sharp and legible**.
> Accessibility matters: touch targets look large (≥48px), high contrast, and status is shown with
> icon + label + color, never color alone. The bottom navigation always reads: **Home · Backdrops ·
> History · Settings**."

**Real content to use verbatim** (so mockups look authentic): same as the tool-agnostic file — see
[ui-visual-design-briefs.md §2](ui-visual-design-briefs.md). Key facts repeated inline in each prompt below.

---

## 2. The "EchoBug Signature" look, described for Gemini

Paste this style paragraph whenever you want the selected direction (the §4 prompts already include a short
version):

> "The visual style is **modern Material 3 with a professional audio-tool identity**. In **light mode**,
> use clean white and very light grey (#F6F7F9) surfaces; in **dark mode**, use near-black tonal panels
> (#0E0F12 and #16181D) with subtle 1px borders. The brand accent is **royal blue #2E6CF6**. Use a
> **signal green (#2E7D32 in light, #3DDC84 in dark)** for success, active and 'live' states, and a
> **green → amber → red gradient** for any audio level meters. Cards are **rounded 16px with flat tonal
> fills**. Use the **Inter** typeface for labels and a **monospace font (IBM Plex Mono)** for all numbers —
> percentages, decibels, timecodes and counts — so metrics feel like readouts on audio gear. Icons are
> **rounded Material Symbols**. Primary buttons are **tall blue filled pills**; secondary buttons are tonal.
> The bottom navigation bar has a **pill indicator** behind the active tab. Progress bars and rings are
> **rounded**. Overall it should feel like a polished Material 3 app crossed with pro-audio software like
> Ableton or iZotope — clean, modern, precise, and accessible."

---

## 3. All 7 directions, described for Gemini

Each is a drop-in style paragraph. Swap it into any screen prompt to render that direction. (Full design
rationale + comparable products live in plan §9 and in [ui-visual-design-briefs.md §3](ui-visual-design-briefs.md).)

**A — Material 3 Expressive.** "Use a modern Material 3 style: royal blue #2E6CF6 accent, tonal grey-blue
surface layers, soft even lighting with depth from color tint rather than shadows. Rounded 16px cards with
flat tonal fills, pill-shaped filled buttons, a bottom navigation bar with a pill indicator behind the
active icon, friendly Roboto/Inter typography with tabular numerals, and rounded Material Symbols icons.
It should feel like a polished Google Material 3 app — clean, approachable, modern."

**B — Studio Dark (pro-audio console).** "Use a dark professional audio-console (DAW) style: near-black
panels #0E0F12 and #16181D with thin 1px borders (#2A2E37) and a faint top-edge highlight, a signal-green
accent #3DDC84 for active and live controls, and a green→amber→red VU-meter gradient. Use a monospace font
for all numbers (percentages, decibels, timecodes, counts) and a clean sans-serif for labels. Include thin
technical line icons, waveform and level-meter graphics, and faders instead of plain sliders, with a soft
glow on active elements. It should look like Ableton Live or iZotope RX crossed with Linear's dark UI."

**C — Apple iOS (Cupertino).** "Use an Apple iOS style: in light mode #F2F2F7 and white surfaces, in dark
mode #000 and #1C1C1E, with a system-blue #0A84FF accent, soft bright airy lighting, and translucent
blurred navigation bars. Lay content out as grouped inset rounded-corner list sections with hairline
separators, a large bold navigation title above the content, and grey secondary subtitles. Use rounded thin
SF-Symbols-style icons, full-width filled buttons, and tinted plain text buttons. Minimal shadows —
separation comes from grouping and translucency. It should feel like Apple Health or iOS Settings."

**D — Minimal Scandinavian.** "Use a minimal Scandinavian style: a warm off-white background #FAFAF8,
near-monochrome greys, and a single muted teal accent #3A7D7B used only for the one primary action. Use very
generous whitespace and large margins so whitespace creates the hierarchy, mostly borderless cards with
hairline dividers, elegant slightly-larger typography in light and regular weights with generous line
height, and sparse thin line icons. Understated ghost buttons with one clear filled primary. Calm,
editorial and content-first, like a minimal Notion or Bear."

**E — Premium glassmorphism.** "Use a premium glassmorphism style: a vivid gradient background flowing from
indigo to violet to teal, with frosted translucent glass panels floating above it — blurred, semi-
transparent, with a 1px bright top border and rounded 20–24px corners. Add soft dramatic glow and light
bloom for depth, modern geometric sans-serif text with high contrast on the glass, rounded filled icons with
subtle glow, a floating frosted bottom navigation bar, and glossy gradient buttons. It should feel premium
and high-end, like iOS Control Center or Windows 11 Acrylic."

**F — Industrial / engineering dashboard.** "Use an industrial engineering-dashboard style: neutral slate
and graphite surfaces, a single functional accent of safety orange #F26419, and green/amber/red status
colors. Use a compact grotesk typeface with a monospace font for every number, metric, percentage and
duration. Lay it out densely on a grid with tight bordered panels (radius 8), data tables and key-value
rows, thin dividers, sharp small technical icons, and compact rectangular buttons. Include a persistent
side navigation rail with labels. Flat even lighting. It should feel information-rich and precise, like
Stripe Dashboard or Grafana."

**G — High-contrast, accessibility-first.** "Use a high-contrast accessibility-first style: maximum
contrast with near-black text on white (or white on near-black) and an accent color that stays very high
contrast on both. Show status with an icon plus a bold text label plus a distinct shape — never color
alone. Use large strong typography (16–18px body, heavy weights) with generous line height, cards with
clear visible borders, large buttons (56px tall) with bold labels and a visible focus outline, and
always-labeled controls and navigation with a strong active state. Bold large filled icons. Clean and
confident, like the GOV.UK Design System."

---

## 4. Per-screen prompts — "EchoBug Signature" (light + dark)

Each prompt is self-contained conversational prose. Paste the §1 opening line + §2 style paragraph once at
the start of a Gemini chat, then paste each screen prompt. Or paste a screen prompt on its own (it repeats
enough context to stand alone). After the light version, get dark with the one-line edit shown.

### 4.1 Home

> "Create the EchoBug **Home** screen in **light mode**, in the EchoBug Signature style. At the very top,
> a simple app bar with the title **'EchoBug'** on the left and two small labeled icon actions on the right
> (Batch and Dataset). The body is a single scrolling column with small uppercase section labels. First,
> a **'SOURCE'** label above a rounded 16px card that looks like a list row: a music-note icon on the left,
> the filename **'meeting.m4a'** in bold, the metadata **'3:20 · 4.0 MB'** in a monospace font beneath, and
> a folder icon on the right. Next, a **'BACKDROP'** label above a rounded dropdown field showing a tune
> icon, the text **'Podcast Warm'**, and a chevron. Below that, a row with two equal-height buttons: an
> outlined **'▷ Preview'** button on the left (narrower) and a wide blue filled **'▶ Apply'** button on the
> right. Finally a **'RECENT'** label above two comfortable list rows: **'clip1.mp3 · 2d ago'** and
> **'notes.wav · 5d ago'**, each with a small three-dot menu. At the bottom, a Material navigation bar with
> four tabs — **Home** (active, blue pill indicator), **Backdrops**, **History**, **Settings**. Make all
> text crisp and legible."

**Dark:** *"Now create the exact same Home screen in dark mode: near-black tonal cards (#16181D) with subtle
1px borders, the same blue accent, and the monospace metadata in light grey."*

### 4.2 Backdrops (Profiles)

> "Create the EchoBug **Backdrops** screen in **light mode**, EchoBug Signature style. App bar title
> **'Backdrops'** with a small labeled 'Import' action on the right. The body is a vertical list of rounded
> 16px cards, one per backdrop. Each card has a **colored circular avatar** (a different hue per card), a
> bold title, and a row of small rounded chips beneath it. Card 1: **'Podcast Warm'** with a small green
> **'★ Default'** badge next to the title, and chips reading **'MP3'**, **'music 20%'**, **'ducking med'**.
> Card 2: **'Lo-fi Study'** with chips **'WAV'**, **'music 30%'**. Card 3: **'Interview Room'** with chips
> **'AAC'**, **'music 15%'**. Each card has a three-dot overflow menu on the right. Bottom-right, a blue
> extended floating action button labeled **'＋ New'**. Bottom navigation with **Backdrops** active. Keep
> the chips clearly rounded and the spacing comfortable."

**Dark:** *"Same screen in dark mode — dark tonal cards, slightly desaturated colored avatars, and the green
'Default' badge glowing subtly."*

### 4.3 Calibrate (wizard step)

> "Create the EchoBug **Calibrate** screen in **light mode**, EchoBug Signature style — this is step 3 of 4
> in a profile wizard. App bar: a back chevron, the title **'Calibrate'**, and a small 4-dot step indicator
> reading **'3/4'** with the third dot filled blue; a thin rounded progress bar sits just under the app bar.
> The scrolling body is grouped into labeled sections. First, an **elevated PREVIEW card** with a light-blue
> tonal fill containing a round blue **'▶'** play button, a seek slider filled about 30%, and monospace
> timecodes **'0:04 / 0:15'**. Then a **'LEVELS'** section with two labeled sliders: **'Voice'** filled to
> the far right with **'100%'** in monospace, and **'Music'** filled about 20% with **'20%'**. Then a
> **'NOISE & VOICE'** section with a segmented control **[Off · Mild · Medium · Aggressive]** with 'Medium'
> selected, and a switch row **'Voice enhancement'** turned on. Then a **'DYNAMICS'** section with a
> segmented control **[Off · Light · Medium · Strong]** ('Medium' selected) and two small sliders
> **'Fade in 0.0s'** and **'Fade out 0.0s'**. Then an **'OUTPUT'** section with a switch **'Normalize'**
> turned on and a segmented control **[MP3 · AAC · WAV]** with 'MP3' selected. Finally an **'Estimated
> output'** card with three key-value rows: **'Format  MP3'**, **'Loudness  −16 LUFS'**, **'Length  ~3:20'**
> (values in monospace). At the very bottom, a bar with an outlined **'‹ Back'** button and a blue filled
> **'Save ▶'** button. Keep section spacing even and controls large."

**Dark:** *"Same screen in dark mode — the PREVIEW card becomes a dark blue tonal panel with a subtle glow,
the slider fills use signal green, and monospace numbers are light grey."*

### 4.4 Processing

> "Create the EchoBug **Processing** screen in **light mode**, EchoBug Signature style — a full-screen
> progress view (no bottom navigation). Near the top center, a large **circular progress ring filled to
> about 62% in royal blue**, with a big monospace **'62%'** in the center and a small **'~0:40 left'**
> underneath. Below the ring, a vertical checklist of pipeline stages, each row with a leading status icon:
> **'✓ Preparing'** and **'✓ Reducing noise'** with green checkmarks (done), **'⟳ Enhancing voice'** as the
> current step with a blue spinning indicator and slightly emphasized text, then greyed-out pending rows
> **'Mixing music'**, **'Applying ducking'**, **'Applying fades'**, **'Normalizing'**, and **'Exporting'**.
> At the bottom center, a clearly-labeled outlined **'Cancel'** button of comfortable size. Calm and
> legible, with an obvious progress hierarchy."

**Dark:** *"Same screen in dark mode — the ring glows softly, completed checks are signal green, the active
row has a faint blue glow, and the percentage is near-white."*

### 4.5 Dataset Batch (running)

> "Create the EchoBug **Dataset batch** screen while it's **running**, in **light mode**, EchoBug Signature
> style (a full-screen view, no bottom navigation). App bar title **'Dataset batch'**. At the top, a large
> rounded progress card: a monospace heading **'128 / 340 files'**, a thick rounded progress bar filled to
> about 38%, and a 'Current' row with a folder icon and the text **'Amalki › track_07.m4a'** (filename in
> monospace, truncated with an ellipsis). Below that, a row of three **labeled stat tiles**: **'✓ 124 done'**
> in green, **'✕ 3 failed'** in red, and **'⤼ 1 skipped'** in grey — each tile shows an icon, a monospace
> number, and a text label. Near the bottom, a clearly-labeled outlined **'Cancel'** button. Status is shown
> with icon + label + color, not color alone."

**Dark:** *"Same screen in dark mode — stat tiles become dark tonal panels with colored icons and monospace
numbers, and the progress bar is blue with a subtle glow."*

*(Completion / error variant, optional):*
> "Now create the EchoBug **Dataset batch completion** screen: a result banner card reading **'Completed —
> 124 succeeded, 3 failed'**, a note card **'Saved to /Music/EchoBug/…'**, a collapsible **'Failures (3)'**
> section listing failed filenames with short reasons, and two buttons — an outlined **'Retry failed'** and a
> blue filled **'Process another dataset'**. Also make an **error-state** version with a red-bordered banner
> reading **'Run failed — could not access folder'** and two buttons **'Retry'** and **'Back'**."

### 4.6 History

> "Create the EchoBug **History** screen in **light mode**, EchoBug Signature style. App bar title
> **'History'** with a trash 'clear all' icon on the right. The body is grouped by date with small headers.
> Under a **'Today'** header, a rounded 16px card row with a green success checkmark, the filename
> **'meeting_echobug.mp3'**, a subtitle **'Podcast Warm · 12s'**, and an 'open' icon on the right. Under an
> **'Earlier'** header, a card row with a red error icon, **'notes_echobug.mp3'**, and a subtitle
> **'Failed · tap to retry'** with a small retry icon. Durations are in monospace; success and failure are
> shown with both an icon and a label. Bottom navigation with **History** active."

**Dark:** *"Same in dark mode — dark tonal cards, with the green success and red failure icons clearly
legible on near-black."*

### 4.7 Settings

> "Create the EchoBug **Settings** screen in **light mode**, EchoBug Signature style. App bar title
> **'Settings'**. A scrolling grouped list with small uppercase section labels. **'ACCOUNT'**: a row with a
> circular avatar and **'Demo User'** and a chevron. **'EXPORT'**: a **'Folder'** row showing the value
> **'/Music/Srotas Audio'** with an edit icon, and a **'Format'** row with a **'MP3'** selector. **'
> APPEARANCE'**: a **'Theme'** setting with three radio options **System / Light / Dark** ('System'
> selected). **'GENERAL'**: two switch rows — **'Auto-open output folder'** on and **'Enable logging'** off.
> **'STORAGE'**: a **'Clear cache'** row with a chevron. Finally a visually separated **'DANGER ZONE'**
> section with a red-tinted label and a **'Reset app'** row shown in red with a warning icon. Rows are large
> and clearly grouped. Bottom navigation with **Settings** active."

**Dark:** *"Same in dark mode — grouped rows on dark tonal surfaces, with the danger-zone label and reset row
in red."*

### 4.8 Login & Edit Profile

**Login:**
> "Create the EchoBug **Sign in** screen in **light mode**, EchoBug Signature style. An app bar with a back
> chevron and title **'Sign in'**. Centered hero content: a rounded brand mark (an audio graphic-equalizer
> glyph inside a blue tonal circle), a bold headline **'Sign in to EchoBug'**, and a short grey subtitle.
> Lower down, a full-width tonal **'Continue with Google'** button with the Google glyph, small helper text
> beneath it, and a subtle rounded info banner explaining that the app works offline. Calm and centered."

**Edit Profile:**
> "Create the EchoBug **Edit profile** screen in **light mode**, EchoBug Signature style. App bar title
> **'Edit profile'** with a single **'Save'** action. A centered circular avatar with a **'Change photo'**
> text button beneath it. Then a form of rounded outlined text fields, each with a leading icon and a label:
> **'Display name'**, **'Email'** (shown disabled/read-only with a small 'from Google' hint), **'Phone'**,
> **'Company'**, and **'Role'**. A single full-width blue filled **'Save changes'** button at the bottom.
> A clean single-column form with comfortable spacing."

**Dark:** *"Now the same two screens in dark mode."*

---

## 5. Compare all 7 directions on the Home screen

Do this in one Gemini chat for a clean comparison. First generate the Home screen in Direction A, then for
each next direction say: *"Create the **same EchoBug Home screen with the exact same layout and content**,
but restyle it in this style: [paste one style paragraph from §3]."* Because Gemini keeps the layout and
only changes the look, you get a true side-by-side comparison.

1. Home in **A — Material 3 Expressive** (light).
2. Home in **B — Studio Dark** (dark; Apply button in signal green, monospace '3:20 · 4.0 MB').
3. Home in **C — Cupertino** (light; SOURCE/BACKDROP as grouped inset rows, big title, translucent tab bar).
4. Home in **D — Scandinavian** (light; borderless, lots of whitespace, single teal Apply).
5. Home in **E — Glassmorphism** (frosted cards over an indigo→teal gradient, floating frosted tab bar).
6. Home in **F — Industrial** (dense bordered panels, monospace metadata, orange Apply, optional side rail).
7. Home in **G — High-contrast** (bold borders, large labeled buttons, strong focus ring on Apply).

---

## 6. Iterative editing recipes (Gemini's strength)

After you have a base image, refine with short follow-ups in the same chat — Gemini edits instead of
regenerating from scratch:

- **Light ⇄ dark:** *"Keep this screen exactly the same but switch it to dark mode with near-black tonal
  panels."*
- **Fix a component:** *"Same screen, but make the Apply button taller and more prominent, and increase the
  contrast of the recent-files text."*
- **Add the audio identity:** *"On the Calibrate preview card, add a small green audio level-meter bar under
  the play button."* / *"On Processing, replace the ring with a filling waveform progress bar."*
- **Enforce accessibility:** *"Make all buttons at least 56px tall, add a visible focus outline on the
  primary button, and show the failed status with an icon and the word 'Failed', not just red color."*
- **Match the real app:** *(upload a screenshot of the current screen)* *"Turn this exact layout into a
  high-fidelity mockup in the EchoBug Signature style described earlier — keep the same structure and text."*
- **Match a wireframe:** *(upload the ASCII/wireframe from plan §10)* *"Build this layout as a real
  high-fidelity screen in EchoBug Signature light mode."*
- **Consistency across the set:** start each new screen with *"In the exact same visual style, spacing, and
  typography as the previous EchoBug screen, now create…"*.

---

## 7. Tips & gotchas for Gemini

- **Ask for legible text explicitly** ("all UI labels sharp and readable") — Gemini is good at it, but
  saying so improves results; still proofread the rendered labels.
- **Aspect ratio in words** ("tall portrait phone screen, 9:19.5"); in the **API** set `aspectRatio`
  (e.g. `9:16`) and use `responseModalities: ["Image"]` (or Imagen's config) for image output.
- **One screen at a time**, same chat, to keep the style consistent across the whole set.
- **Regenerate variations:** *"Give me 3 variations of this screen with different card treatments."*
- **Avoid** asking for a 3D phone in a hand, brand logos of other companies, or tiny dense text — say
  "flat 2D UI design, no device frame, no hands" if you get renders you don't want.
- If a render drifts off-brand, **re-paste the §2 style paragraph** and say *"apply this style exactly."*

---

## 8. Approval gate

These prompts produce **mockups for your review only**. Per your instruction and the plan's approval gate,
**no UI implementation begins until you approve the visuals.** Once you've generated and picked what you
like, tell me the winning direction and any per-screen tweaks — I'll reconcile
[ui-modernization-plan.md](ui-modernization-plan.md) §9.9/§10 to the approved look, then implementation can
start at **Phase 0**.
