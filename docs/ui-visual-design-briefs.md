# EchoBug — Visual Design Briefs & AI Mockup Prompts

> **Companion to [ui-modernization-plan.md](ui-modernization-plan.md).** This document turns the plan's
> design directions (§9) and per-screen concepts (§10) into **ready-to-paste prompts for AI image
> generators**, so high-fidelity UI mockups can be produced and **reviewed/approved before any
> implementation**.
>
> **No implementation** proceeds until you have reviewed and approved the generated visual concepts.
>
> **Contents:** (1) how to use · (2) global rendering spec · (3) **visual briefs for all 7 directions** with
> reusable STYLE blocks · (4) **full per-screen prompts for the selected "EchoBug Signature" direction**
> (light + dark) · (5) **Home rendered in all 7 directions** for side-by-side comparison · (6) negative
> prompts + consistency tips.
>
> **Selected direction:** "EchoBug Signature" = **A (Material 3 Expressive, base) + B (Studio Dark, audio
> identity) + G (accessibility rules)** — see plan §9.9. Prompts are **tool-agnostic** (Midjourney,
> DALL·E / GPT-image, Ideogram, Firefly, Flux, Figma-AI); per-tool tweaks are noted inline.

---

## 1. How to use these prompts

Each mockup prompt = **[GLOBAL rendering spec] + [DIRECTION style block] + [SCREEN spec]**. The per-screen
Signature prompts in §4 are already **fully assembled and paste-ready**. To render a different direction,
swap in that direction's STYLE block from §3 and keep the same SCREEN spec.

**Recommended output:** single mobile phone screen, portrait, high-fidelity flat UI mockup (not a
photorealistic device in a hand, not a 3D render) unless you want a device frame.

**Per-tool notes**
- **Midjourney:** append `--ar 9:19.5 --style raw --v 6`; it renders *style* superbly but garbles long
  text — treat on-screen labels as approximate; keep the prompt tighter.
- **DALL·E / GPT-image / Nano-style:** follows **long, literal** UI descriptions and renders **legible
  text** best — use the full verbose prompt and it will place real labels.
- **Ideogram / Flux:** strong legible typography; good middle ground; keep structure explicit.
- **Firefly:** add "UI design, app screen, flat vector" and use the "Art"→"None" / graphic settings.
- **Figma AI / UX tools:** drop the "illustration/render" words; keep the structural + component + content
  parts (these tools want a screen spec, not an image brief).

**Always specify:** portrait phone screen, the direction's palette, **light or dark**, real EchoBug
content (below), 8 px grid alignment, crisp legible UI typography, realistic status bar, safe margins.

---

## 2. Global rendering spec (shared boilerplate)

Paste this once at the top of any prompt (or rely on the assembled §4 prompts which include it):

```
[GLOBAL] High-fidelity UI mockup of a single mobile app screen, portrait orientation, phone aspect
ratio ~1080×2280 (9:19.5). Flat 2D interface design (Figma/Dribbble quality), pixel-crisp, not a 3D
render, not a photo of a device, no hands. Clean realistic mobile status bar at top (time, signal,
battery). Content aligned to an 8px grid with generous safe margins. Typography is crisp and legible.
Accessible: comfortable spacing, touch targets look ≥48px, clear visual hierarchy, status conveyed by
icon+label+color (never color alone). The app is "EchoBug", an offline audio-processing tool that
mixes a voice recording with a background-music "backdrop" profile and exports it.
```

**Real content facts (use verbatim so mockups look authentic):**
- App name: **EchoBug**. Nav tabs: **Home · Backdrops · History · Settings** (bottom navigation).
  (Note: "Profiles" is shown to users as **Backdrops**.)
- Home source file: **meeting.m4a · 3:20 · 4.0 MB**; backdrop: **Podcast Warm**; actions **Preview** /
  **Apply**; recents: *clip1.mp3 · 2d ago*, *notes.wav · 5d ago*.
- Backdrops list: **Podcast Warm** (MP3 · music 20%), **Lo-fi Study** (WAV · music 30%), **Interview
  Room** (AAC · music 15%); one marked **★ Default**.
- Calibrate controls: **Voice 100%**, **Music 20%**; Noise **[Off · Mild · Medium · Aggressive]**
  (Medium selected); **Voice enhancement** on; Ducking **[Off · Light · Medium · Strong]** (Medium);
  **Fade in 0.0s / Fade out 0.0s**; **Normalize** on; Format **[MP3 · AAC · WAV]** (MP3); preview bar
  with play + seek **0:04 / 0:15**; estimated output **MP3 · −16 LUFS · ~3:20**.
- Processing stages (checklist): Preparing · Reducing noise · Enhancing voice · Mixing music · Applying
  ducking · Applying fades · Normalizing · Exporting; current **62%**, "~0:40 left".
- Dataset Batch: root folder **/Music/Recordings**, suffix chips **_raw**, **_take2**; profile **Podcast
  Warm**; progress **128 / 340 files (38%)**, current **Amalki › track_07.m4a**; counts **124 done · 3
  failed · 1 skipped**.
- History: **meeting_echobug.mp3** ✓ Podcast Warm · 12s (Today); **notes_echobug.mp3** ✗ Failed (Earlier).
- Settings groups: Account (Demo User) · Export (Folder /Music/Srotas Audio, Format MP3) · Appearance
  (Theme System/Light/Dark) · General (Auto-open output, Enable logging) · Storage (Clear cache) · Danger
  zone (Reset app).

---

## 3. Visual briefs for all 7 directions

Each brief = a design narrative (colors, lighting, typography, spacing, iconography, cards, buttons,
navigation, animation intent, overall aesthetic, comparable products) **+** a reusable **[STYLE BLOCK]**
to drop into any screen prompt.

### 3.1 Direction A — Material 3 Expressive (Refined)

**Aesthetic:** modern, friendly, Android-native but intentional — think **Google's own Material 3 apps**
(Google Tasks, Clock, Fitbit) crossed with the polish of **Notion** and the calm of **Material 3**
guidelines. Confident color, tonal depth, expressive rounded shapes.
**Color & lighting:** blue seed `#2E6CF6`; tonal surface layers (subtle grey-blue elevations); soft, even
lighting; no harsh shadows — depth via tint.
**Typography:** Roboto Flex / Inter; large friendly titles, medium labels, tabular numerals for metrics.
**Spacing:** roomy 16/24 rhythm, breathing room around cards.
**Iconography:** Material Symbols, rounded, outline default / filled when selected.
**Cards:** radius 16, elevation 0 with tonal fill, gentle press states.
**Buttons:** filled pill primary, tonal secondary, text tertiary; tall (≥52px).
**Navigation:** M3 bottom `NavigationBar` with pill indicator behind the active icon.
**Animation intent:** emphasized easing, container-transform, animated progress.
**Comparable products:** Material 3, Google Tasks/Fitbit, Notion.

```
[STYLE A] Material 3 Expressive style. Primary color royal blue #2E6CF6 with tonal grey-blue surface
layers; soft even lighting, depth from color tint not shadows. Rounded 16px cards with flat tonal fills.
Pill-shaped filled buttons, tonal secondary buttons. Bottom navigation bar with a pill indicator behind
the active icon. Roboto/Inter typography, large friendly titles, tabular numerals. Material Symbols
rounded icons (outline default, filled when active). Generous 8px-grid spacing. Feels like a polished
Google Material 3 app — clean, modern, approachable.
```

### 3.2 Direction B — Studio Dark (Pro-Audio Console)

**Aesthetic:** a professional **DAW / audio console** — the app looks like software from **Ableton Live,
Logic Pro, or iZotope RX**, with the crispness of **Linear (dark)** and **Vercel/GitHub dark**.
**Color & lighting:** near-black panels `#0E0F12` / `#16181D`; **signal-green** accent `#3DDC84` (or amber
`#FFB020`); VU-meter gradient green→amber→red; subtle top-edge light on panels; faint glow on active/live
elements.
**Typography:** IBM Plex Sans / Inter for UI + **IBM Plex Mono** for all numerals (%, dB, timecodes, counts).
**Spacing:** slightly denser, instrument-panel rhythm.
**Iconography:** thin technical line icons; waveform / meter glyphs.
**Cards:** "module" panels, radius 12, 1px inner border (`#2A2E37`), faint gradient.
**Buttons:** high-contrast accent-filled primary; ghost/outline secondary; tactile.
**Navigation:** dark rail/bar, active tab = accent underline + soft glow.
**Animation intent:** live level meters, animated waveform progress, smooth VU decay.
**Comparable products:** Ableton Live, Logic Pro, iZotope RX, Linear (dark), GitHub dark.

```
[STYLE B] Pro-audio console (DAW) style, dark theme. Near-black panels #0E0F12 and #16181D with 1px
subtle borders #2A2E37 and a faint top-edge highlight. Signal-green accent #3DDC84 for active/live
controls, with a green→amber→red VU-meter gradient. Monospace numerals (IBM Plex Mono) for percentages,
decibels, timecodes and counts; IBM Plex Sans for labels. Thin technical line icons, waveform and level-
meter glyphs. Faders instead of plain sliders. Soft glow on active/live elements. Precise, instrument-
panel density. Feels like Ableton Live / iZotope RX crossed with Linear's dark UI.
```

### 3.3 Direction C — Apple / Cupertino-Inspired Clean

**Aesthetic:** iOS-native calm — **Apple Health, Apple Music, iOS Settings**; grouped inset lists,
translucency, restraint.
**Color & lighting:** light `#F2F2F7` / white surfaces, dark `#000`/`#1C1C1E`; **system blue** `#0A84FF`;
soft, bright, airy light; translucent blurred bars.
**Typography:** SF-style (Inter as substitute); big bold large-titles, grey secondary text.
**Spacing:** roomy 16/20/24; hairline separators.
**Iconography:** SF-Symbols-style rounded thin icons.
**Cards:** grouped inset rounded list sections (radius 10–12), hairline dividers.
**Buttons:** full-width filled (radius 12–14); tinted plain text buttons.
**Navigation:** translucent bottom tab bar; collapsing large titles.
**Animation intent:** soft spring, large-title collapse, modal sheets.
**Comparable products:** Apple Health, Apple Music, iOS Settings.

```
[STYLE C] Apple iOS (Cupertino) style. Light mode #F2F2F7/white surfaces or dark #000/#1C1C1E; system
blue #0A84FF accent; soft bright airy lighting; translucent blurred navigation bars. Grouped inset
rounded-corner list sections (radius 12) with hairline separators. Large bold navigation title that sits
above the content, grey secondary subtitles. SF-Symbols-style rounded thin icons. Full-width filled
buttons and tinted plain text buttons. Minimal shadows, separation via grouping and translucency. Feels
like Apple Health / iOS Settings — calm, precise, native iOS.
```

### 3.4 Direction D — Minimal Scandinavian

**Aesthetic:** quiet, editorial, content-first — like **Notion (minimal)**, **Bear**, **Arc's calm
surfaces**; lots of air.
**Color & lighting:** warm off-white `#FAFAF8`, near-mono; single muted accent (teal `#3A7D7B` or ink);
soft natural light.
**Typography:** slightly larger, elegant; light/regular weights; generous line-height; optional serif
display for titles.
**Spacing:** very generous (16/24/40); whitespace is the hierarchy.
**Iconography:** minimal thin line icons, sparse.
**Cards:** often borderless; separation by whitespace + hairlines; radius 12 when used.
**Buttons:** understated; one clear primary per screen; ghost secondaries.
**Navigation:** simple always-labeled bottom bar, minimal chrome.
**Animation intent:** gentle fades.
**Comparable products:** Notion, Bear, Arc, Kinfolk-style editorial.

```
[STYLE D] Minimal Scandinavian style. Warm off-white background #FAFAF8, near-monochrome greys, a single
muted teal accent #3A7D7B used only for the one primary action. Very generous whitespace (large margins,
airy spacing) — whitespace creates the hierarchy, not boxes. Mostly borderless cards, hairline dividers,
occasional 12px-radius surfaces. Elegant slightly-larger typography, light/regular weights, generous line
height, optional refined serif for titles. Sparse thin line icons. Understated ghost buttons with one
clear filled primary. Calm, editorial, content-first — like a minimal Notion or Bear.
```

### 3.5 Direction E — Premium Glassmorphism

**Aesthetic:** premium, depth-rich, translucent — **iOS Control Center**, **Windows 11 Acrylic**, high-end
fintech onboarding.
**Color & lighting:** vivid gradient backdrop (indigo→violet→teal) behind frosted panels; dramatic soft
glow; light passing through glass.
**Typography:** modern geometric sans, high contrast on glass.
**Iconography:** rounded filled with subtle glow.
**Cards:** frosted glass (blur + translucent fill + 1px light border), radius 20–24.
**Buttons:** glass or gradient-filled, glossy.
**Navigation:** floating frosted bottom bar.
**Animation intent:** parallax gradient, glow pulses, depth/scale transitions.
**Comparable products:** iOS Control Center, Windows 11 Acrylic, Apple Vision-style panels.

```
[STYLE E] Premium glassmorphism style. Vivid gradient background flowing indigo → violet → teal, with
frosted translucent glass panels (blurred, semi-transparent fill, 1px bright top border) floating above
it, radius 20–24. Soft dramatic glow and light bloom, depth and layering. Modern geometric sans-serif
with high contrast on glass. Rounded filled icons with subtle glow. Floating frosted bottom navigation
bar. Glossy gradient buttons. Feels premium and high-end like iOS Control Center / Windows 11 Acrylic.
```

### 3.6 Direction F — Industrial / Engineering (Data-Dense)

**Aesthetic:** technical instrument / control panel — **Stripe Dashboard**, **GitHub (data views)**,
**Grafana**, **Linear (dense)**; information-rich, precise.
**Color & lighting:** neutral slate/graphite; single functional accent (safety orange `#F26419` or signal
blue); status greens/reds/ambers; flat even lighting.
**Typography:** compact grotesk + **monospace numerals** for all metrics; tabular tables.
**Spacing:** dense, gridded; tables and rows tight (but targets still ≥48px via padding).
**Iconography:** sharp small technical icons.
**Cards:** tight bordered panels, radius 8; data tables.
**Buttons:** compact, clear states, radius 6–8.
**Navigation:** persistent rail with labels + status.
**Animation intent:** minimal, functional (count ticks, progress).
**Comparable products:** Stripe Dashboard, Grafana, GitHub, Linear.

```
[STYLE F] Industrial engineering dashboard style. Neutral slate/graphite surfaces, a single functional
accent (safety orange #F26419), status colors green/amber/red. Compact grotesk typography with monospace
numerals for every metric, count, percentage and duration. Dense gridded layout, tight bordered panels
radius 8, data tables and key-value rows, thin dividers. Sharp small technical icons. Compact rectangular
buttons radius 6-8. A persistent side navigation rail with labels. Flat even lighting. Information-rich,
precise, professional — like Stripe Dashboard or Grafana.
```

### 3.7 Direction G — High-Contrast Accessibility-First

**Aesthetic:** bold, unmistakable, inclusive — high-contrast, large type, obvious focus; clean as a
byproduct. Comparable to **GOV.UK Design System**, **BBC / accessibility-led design**, **Material 3
high-contrast**.
**Color & lighting:** maximum-contrast pairs (near-black on white / white on near-black); accent ≥7:1 on
both; status by icon + text + shape.
**Typography:** larger base (16–18px body), strong weights, generous line-height.
**Iconography:** bold filled, large (≥24px).
**Cards:** clear visible borders (not just fills).
**Buttons:** large (≥56px), bold labels, visible focus ring, always labeled.
**Navigation:** always-labeled, strong selected state (indicator + weight).
**Animation intent:** minimal, reduce-motion honored.
**Comparable products:** GOV.UK Design System, Material 3 high-contrast, BBC.

```
[STYLE G] High-contrast accessibility-first style. Maximum contrast: near-black text on white (or white
on near-black), an accent color that stays ≥7:1 on both. Status shown with icon + bold label + distinct
shape, never color alone. Large strong typography (16-18px body, heavy weights), generous line height.
Cards have clear visible borders, not just fills. Large buttons (≥56px) with bold labels and a visible
focus ring; every control labeled, no icon-only controls. Always-labeled navigation with a strong active
state. Bold filled large icons. Clean, confident, unmistakable — like the GOV.UK Design System.
```

---

## 4. Per-screen mockup prompts — "EchoBug Signature" (SELECTED)

The Signature direction = **A base + B audio identity + G accessibility**, both light and dark. A condensed
Signature STYLE block is embedded in each prompt below so they're **paste-ready and standalone**. Each
screen has a **light** and **dark** variant. Screen layouts follow the locked concepts in plan §10 (H1,
P1, W1, Pr1, DB1+DB2, Hi1, S1, L1/E1).

**Signature STYLE (reference — already embedded below):**
```
[STYLE SIGNATURE] Modern Material 3 audio app with a pro-audio identity. LIGHT: clean white/#F6F7F9
tonal surfaces. DARK: near-black tonal panels #0E0F12/#16181D. Brand accent royal blue #2E6CF6; a
signal-green #2E7D32/#3DDC84 for success/active/live states; green→amber→red for level meters. Rounded
16px cards with flat tonal fills (subtle 1px border in dark). Inter typography for labels; IBM Plex Mono
for all numerals (%, dB, timecodes, counts). Material Symbols rounded icons. Tall pill filled buttons
(primary blue) + tonal secondary. Bottom NavigationBar with pill indicator. Rounded progress bars/rings.
Accessible: ≥48px targets, high contrast, status by icon+label+color. 8px grid, generous spacing.
```

### 4.1 Home (concept H1 — sectioned single-column)

**Light:**
```
[GLOBAL] + [STYLE SIGNATURE, light] High-fidelity portrait phone mockup of the EchoBug "Home" screen,
light theme. Top app bar: title "EchoBug" left-aligned, two labeled overflow actions on the right (Batch,
Dataset). Body is a scrollable single column with small uppercase section labels:
• "SOURCE" → a rounded 16px card (ListTile) with a music-note icon, filename "meeting.m4a" and mono
  metadata "3:20 · 4.0 MB", a folder icon on the right.
• "BACKDROP" → a rounded dropdown field showing "Podcast Warm" with a tune icon and chevron.
• A row of two equal-height buttons: outlined "▷ Preview" (left, narrower) and a wide filled blue
  "▶ Apply" (right).
• "RECENT" → two comfortable (non-dense) list rows: "clip1.mp3 · 2d ago" and "notes.wav · 5d ago", each
  with a small overflow menu.
Bottom navigation bar: Home (active, blue pill indicator) · Backdrops · History · Settings. Crisp legible
text, 8px grid, accessible spacing.
```
**Dark:** same layout, `[STYLE SIGNATURE, dark]` — near-black tonal cards #16181D, blue accent, mono
numerals in light grey, subtle 1px borders, signal-green not used here (no live state).

### 4.2 Backdrops / Profiles (concept P1 — rich profile cards)

**Light:**
```
[GLOBAL] + [STYLE SIGNATURE, light] High-fidelity portrait phone mockup of the EchoBug "Backdrops" screen,
light theme. App bar title "Backdrops" with a labeled Import action. Body is a vertical list of rounded
16px profile cards, each with: a colored circular avatar (distinct hue per card), a bold title, and a row
of small chips underneath showing format and settings — e.g. card 1 "Podcast Warm" + a green "★ Default"
badge, chips "MP3 · music 20% · ducking med"; card 2 "Lo-fi Study", chips "WAV · music 30%"; card 3
"Interview Room", chips "AAC · music 15%". A three-dot overflow menu on each card. A blue extended
floating action button bottom-right labeled "＋ New". Bottom nav with "Backdrops" active. Legible text,
chips clearly rounded, comfortable spacing.
```
**Dark:** same, dark tonal cards, colored avatars slightly desaturated, green default badge glows subtly.

### 4.3 Calibrate (wizard step 4 — concept W1, grouped control sections)

**Light:**
```
[GLOBAL] + [STYLE SIGNATURE, light] High-fidelity portrait phone mockup of the EchoBug profile
"Calibrate" step, light theme. App bar: back chevron, title "Calibrate", and a compact 4-dot step
indicator "3/4" with the third dot filled blue. Below the app bar a thin rounded progress bar.
Body (scroll) grouped into labeled sections:
• An elevated PREVIEW card (light blue tonal fill) with a filled "▶" play button, a seek slider filled
  ~30%, and mono timecodes "0:04 / 0:15".
• "LEVELS": two labeled sliders — "Voice" filled ~100% with mono "100%", "Music" filled ~20% with "20%".
• "NOISE & VOICE": a segmented control [Off · Mild · Medium · Aggressive] with "Medium" selected; a
  switch row "Voice enhancement" ON.
• "DYNAMICS": segmented [Off · Light · Medium · Strong] "Medium" selected; two small sliders "Fade in
  0.0s" and "Fade out 0.0s".
• "OUTPUT": switch "Normalize" ON; segmented [MP3 · AAC · WAV] "MP3" selected.
• An "Estimated output" card with key-value rows: Format MP3, Loudness −16 LUFS, Length ~3:20 (mono
  values).
Bottom bar: outlined "‹ Back" and filled blue "Save ▶". Consistent section spacing, ≥48px controls.
```
**Dark:** same layout; PREVIEW card uses a dark blue tonal fill with a subtle glow; sliders show the
signal-green fill for active level; mono numerals in light grey.

### 4.4 Processing (concept Pr1 — animated pipeline + ring)

**Light:**
```
[GLOBAL] + [STYLE SIGNATURE, light] High-fidelity portrait phone mockup of the EchoBug "Processing"
screen, light theme. Centered near the top: a large circular determinate progress ring at ~62% in brand
blue, with big mono "62%" in the center and small "~0:40 left" beneath. Below, a vertical stage checklist
with leading status icons: "✓ Preparing" (green check), "✓ Reducing noise" (green check), "⟳ Enhancing
voice" (blue spinning indicator, current — subtly emphasized), then greyed pending rows "Mixing music",
"Applying ducking", "Applying fades", "Normalizing", "Exporting". At the bottom a clearly-labeled outlined
"Cancel" button (comfortable size). No bottom nav (this is a pushed full-screen route). Calm, legible,
clear progress hierarchy.
```
**Dark:** same; ring glows softly; completed checks in signal-green; the active row has a faint blue glow;
mono percentage in near-white.

### 4.5 Dataset Batch (concepts DB1 + DB2 — dashboard + stat tiles, running)

**Light:**
```
[GLOBAL] + [STYLE SIGNATURE, light] High-fidelity portrait phone mockup of the EchoBug "Dataset batch"
screen while running, light theme. App bar title "Dataset batch". A large rounded progress card at top:
mono "128 / 340 files" heading, a thick rounded progress bar filled 38%, and a "Current" row showing a
folder icon + "Amalki › track_07.m4a" (filename mono, ellipsized). Below, a row of three labeled stat
tiles: "✓ 124 done" (green), "✕ 3 failed" (red), "⤼ 1 skipped" (grey) — each tile has icon + mono number
+ text label. Near the bottom a clearly-labeled outlined "Cancel" button. Everything on an 8px grid,
accessible labeled status (not color-only). No bottom nav (pushed route).
```
**Dark:** same; stat tiles are dark tonal panels with colored icons + mono numbers; progress bar accent
blue with a subtle glow.

*(Optional companion — completion/error state, concept DB2):*
```
[GLOBAL] + [STYLE SIGNATURE, light] EchoBug "Dataset batch" COMPLETION screen: a result banner card
("Completed — 124 succeeded, 3 failed"), a "Saved to /Music/EchoBug/…" note card, a collapsible
"Failures (3)" section listing failed filenames with reasons, and two buttons "Retry failed" (outlined)
and "Process another dataset" (filled blue). Include an ERROR-state variant: a red-bordered banner "Run
failed — <friendly message>" with "Retry" and "Back".
```

### 4.6 History (concept Hi1 — grouped-by-date cards)

**Light:**
```
[GLOBAL] + [STYLE SIGNATURE, light] High-fidelity portrait phone mockup of the EchoBug "History" screen,
light theme. App bar title "History" with a trash "clear all" action. Body grouped by date with small
headers "Today" and "Earlier". Under "Today": a rounded 16px card row with a green success check,
"meeting_echobug.mp3", subtitle "Podcast Warm · 12s", and an "open" icon on the right. Under "Earlier":
a card row with a red error icon, "notes_echobug.mp3", subtitle "Failed · tap to retry" with a small
retry icon. Comfortable rows, semantic green/red status with icon+label, mono durations. Bottom nav with
"History" active.
```
**Dark:** same; dark tonal cards; success green + failure red icons legible on near-black.

### 4.7 Settings (concept S1 — grouped settings + danger zone)

**Light:**
```
[GLOBAL] + [STYLE SIGNATURE, light] High-fidelity portrait phone mockup of the EchoBug "Settings" screen,
light theme. App bar title "Settings". A scrollable grouped list with uppercase section labels:
• "ACCOUNT": a row with a circular avatar and "Demo User", chevron.
• "EXPORT": "Folder" row with value "/Music/Srotas Audio" + edit icon; "Format" row with a "MP3" selector.
• "APPEARANCE": "Theme" with three radio options System / Light / Dark (System selected).
• "GENERAL": two switch rows — "Auto-open output folder" ON, "Enable logging" OFF.
• "STORAGE": "Clear cache" row with chevron.
• "DANGER ZONE" (visually separated, red-tinted label): "Reset app" row in red with a warning icon.
Consistent tile spacing, clear grouping, ≥48px rows. Bottom nav with "Settings" active.
```
**Dark:** same; grouped rows on dark tonal surfaces; danger zone label + reset row in red.

### 4.8 Login & Edit Profile (concepts L1 / E1 — secondary)

**Login (light):**
```
[GLOBAL] + [STYLE SIGNATURE, light] EchoBug "Sign in" screen, light theme. App bar with a back chevron
and title "Sign in". Centered hero: a rounded brand mark (audio graphic-eq glyph in a blue tonal circle),
a bold headline "Sign in to EchoBug", a short grey subtitle. Lower: a full-width tonal "Continue with
Google" button with the Google glyph, small helper text beneath, and a subtle rounded info banner
explaining offline/demo. Calm, centered, generous spacing.
```
**Edit Profile (light):**
```
[GLOBAL] + [STYLE SIGNATURE, light] EchoBug "Edit profile" screen, light theme. App bar title "Edit
profile" with a single "Save" action. Centered avatar with a "Change photo" text button beneath. A form
of labeled text fields with leading icons: Display name, Email (shown disabled/read-only with a "from
Google" hint), Phone, Company, Role — each a rounded outlined field. A single full-width filled blue
"Save changes" button at the bottom. Clean single-column form, comfortable field spacing.
```
**Dark:** dark tonal equivalents for both.

---

## 5. Direction comparison set — Home screen in all 7 directions

Render the **same Home screen (concept H1)** in each direction to compare identities side-by-side. Reuse
the SCREEN spec from §4.1 and swap the STYLE block. Paste `[GLOBAL]` + the style below + the Home layout.

1. **A — M3 Expressive:** `[STYLE A]` + Home layout (light).
2. **B — Studio Dark:** `[STYLE B]` + Home layout (dark) — dropdown becomes a dark module, Apply button
   accent-green, mono "3:20 · 4.0 MB".
3. **C — Cupertino:** `[STYLE C]` + Home layout (light) — SOURCE/BACKDROP as grouped inset rows, large
   "EchoBug" title, translucent bottom tab bar.
4. **D — Scandinavian:** `[STYLE D]` + Home layout (light) — borderless sections, huge whitespace, single
   teal Apply button.
5. **E — Glassmorphism:** `[STYLE E]` + Home layout — frosted cards over an indigo→teal gradient, floating
   frosted bottom bar.
6. **F — Industrial:** `[STYLE F]` + Home layout (could show a left rail instead of bottom bar) — dense,
   bordered panels, mono metadata, orange Apply.
7. **G — High-contrast:** `[STYLE G]` + Home layout — bold borders, large labeled buttons, strong focus
   ring on Apply, heavy type.

> Tip: generate all 7 at the **same aspect ratio and seed** (where supported) so only the style varies —
> makes comparison clean.

---

## 6. Negative prompts & consistency tips

**Negative prompt (append where the tool supports it):**
```
--no photorealistic phone in hand, 3D device render, cluttered UI, lorem ipsus gibberish text, warped
text, distorted icons, watermark, logo of other brands, dark UI when light requested (and vice versa),
tiny illegible labels, low contrast text, misaligned elements, drop-shadow overload.
```

**Consistency tips**
- Lock **aspect ratio** (9:19.5) and, where supported, a fixed **seed** across a set so the app feels like
  one product.
- Generate **light and dark of the same screen back-to-back** to verify both read well (Signature requires
  both polished).
- Ask for **legible real labels** (use the §2 content); on Midjourney expect text artifacts — use
  DALL·E/GPT-image or Ideogram when accurate on-screen text matters.
- Keep the **bottom nav labels** consistent everywhere: Home · Backdrops · History · Settings.
- For audio identity (Signature/B), explicitly request **mono numerals** and, on Calibrate/Processing,
  **level meters / a progress ring** — that's what sells the "audio tool" feel.
- Render **one screen first, iterate the style block**, then batch the rest once the look is approved.

---

## 7. Approval gate

These prompts are for producing mockups only. **Per your instruction, no UI implementation begins until
you have generated and approved the visual concepts.** When you've reviewed the renders:
- Tell me which **direction** (or which elements) win, and any per-screen tweaks.
- I'll reconcile [ui-modernization-plan.md](ui-modernization-plan.md) §9.9/§10 to the approved visuals,
  then implementation can start at **Phase 0**.
