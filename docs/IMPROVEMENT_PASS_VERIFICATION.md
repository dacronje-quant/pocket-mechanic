# Improvement pass: smoothness, gameplay, visuals and story — 1 November 2026

Starts from `main` at `5e3eba9`. It keeps the Copper & Moss direction, every room and authored
solution, all stable save/voice/cosmetic ids and the no-fail rules. **No new spoken lines were
added** (the recordings are generated locally with a key this change never touched), so every
addition is wordless or reuses an existing recording. No save migration, online feature or player
text input is introduced.

## How the work was chosen

Before changing anything the game was reviewed in a real browser: every one of the 25 room kinds at
desktop size, all hubs and story scenes in mid- and late-game saves, phone-landscape captures, a CPU
profile of the frame loop, and a network trace of first-run boot. Findings, in the order they were
fixed:

| Finding | Evidence | Change |
| --- | --- | --- |
| Rooms with nothing to carry still showed a large, empty parts drawer (Weight Well, Velvet Drawer, Pin Garden, Comb Organ, Locket, Marble Alley, "Both" Doors and more) | Captured in 12 rooms in Fixer, 16 in Little Tinker, 11 in Engineer | The drawer is drawn only when something rests in it (§1) |
| A 4-year-old who cannot read had only a slow dotted path (≥120 s) to learn what to do | `hintAt` for Little Tinker is 20/45/90/120 s | A "show me" hand (§2) |
| First run downloaded **12.75 MB** (47 requests) before the title; five accessory atlases were encoded at q=100 (5.73 MB); the service worker started fetching all 34 MB of art in parallel at the moment the game began its own loading | CDP network trace of the production build | Smaller atlases, title-first loading, polite offline caching (§3) |
| The title was plain bold serif text; carried parts had no sense of lifting; Music Box captions ran over the bezels and collided with the tempo readout; Kip stood in front of the shop's "Music Box" label | Screenshots | Visual polish (§4) |
| The epilogue promises Magnus "becomes a regular shop visitor", but he never appears in the shop | Reading `story.ts` and `ShopScene.ts` | Magnus visits the shop (§5) |

## 1. Parts drawer only when there are parts

`RoomBase` keeps the drawer graphic and hides it after `build()` unless a draggable rests in it,
`traySpots(n>0)` laid parts out in it, or the room set `keepTray` (the Button Board's progress lamps;
Sorting, Jugs and Difference, whose controls and counters sit on it). If a part ever floats home to a
hidden drawer, it fades back in and stays. Checked for all 61 story rooms in all three styles: no room
hides a drawer while holding draggables. Rooms that changed look: Little Tinker also loses it in the
dance rooms and Pendulum Hall, where there is nothing to carry.

## 2. The "show me" hand (`src/ui/handDemo.ts`)

A white-gloved pointing hand with a copper cuff, taking its data from the same `hintTarget()` the
existing hints use (so it is as accurate as they are). A pure planner (`planDemo`, `demoPoint`) decides
tap versus carry, the arc and timing, and is unit-tested; a thin Phaser layer draws the glove, route
dots, a target ring and contact ripples (calmer under Calm Visuals).

| Trigger | Who |
| --- | --- |
| First time each kind of room is opened (flag `demo:<kind>` in the profile), after ~4 s if nothing has been touched | Little Tinker, Fixer |
| Stuck for ~8 s (Tinker) or ~60 s (Fixer), re-armed by any action, undo or touch | Little Tinker, Fixer |
| At the spoken-nudge stage and as the ladder's last step (replacing the dotted path) | Little Tinker, Fixer |
| The pointing-hand HUD button (does not count as a hint, GDD §10.2) | Little Tinker |
| Third ("show me") tier of the "?" button | Engineer (nothing unprompted) |

A touch on the board cancels it; it never performs the move. `npm run check:show-me` verifies, with
real pointer input: all 183 room × style combinations can demonstrate on screen without errors, the
first-visit demo plays once and is remembered, the idle demo appears at ~8 s, touching cancels it,
Engineers get nothing unprompted and the third "?" tier shows it.

## 3. Loading and offline caching

Measured on the production build with page-level network emulation (service worker blocked so the two
builds are compared on the page's own traffic), before = `5e3eba9`:

| | 6 Mbps / 100 ms | | 2 Mbps / 150 ms | |
| --- | --- | --- | --- | --- |
| | before | after | before | after |
| Game ready, painted title on screen | 3.9 s / 5.5 s | **2.6 s / 2.6 s** | 5.5 s / 15.0 s | **5.4 s / 5.4 s** |
| Kip's painted sprites | 15.2 s | **5.8 s** | 43.8 s | **15.2 s** |
| Button faces | 18.5 s | **6.9 s** | not within 45 s | **18.6 s** |
| Bytes downloaded before "ready" (unthrottled) | 12.75 MB | **1.07 MB** | | |
| Bytes in the first 45 s | 13.3 MB | 9.6 MB | | |

- The five accessory atlases are re-encoded in place at q=92 with lossless alpha (the quality of every
  other painted asset): 5.73 MB → 2.03 MB, alpha bit-exact, PSNR 36.8–42 dB, indistinguishable at 3×
  zoom. File names are unchanged, so installed copies are not re-downloaded.
- Boot waits only for the title painting, alone, so even a slow link spends its whole bandwidth on the
  first thing seen. Kip, Nana and the button faces follow, then the other scene art is warmed at low
  priority two at a time (skipped on Data Saver or a very slow link). A scene that needs a picture
  early still loads it itself, and the browser shares the download.
- Late-arriving painted backdrops (room, shop, town) and Kip's painted body fade in instead of
  popping; the code-drawn stand-in steps aside only afterwards.
- The service worker is registered once the game is ready and the browser idle, and installs only the
  small app shell. The 100 MB offline copy (48 pictures, 1,215 recordings) is offered about 12 s later,
  two files at a time, and **not at all on Data Saver, mobile data, 3G or slower** (`src/core/connection.ts`,
  unit-tested). Whatever the child uses is cached as they go. `check-offline.mjs` and
  `check-accessories.mjs` now wait for the cache to fill.

`npm run check:boot` guards this: ≤ 2.5 MB before ready, ≤ 11 MB in the first minute, nothing cached by
the worker in the first seconds, the complete copy arriving on an open connection (48 pictures and
1,215 recordings by ~20 s on localhost) and nothing downloaded under Data Saver or mobile data.

Per-frame cost was also profiled and **left alone**: script time per frame is about 0.5–1 ms and room
creation 12–20 ms warm; the rest is renderer work that this environment's software rasteriser cannot
speak for. No frame-rate claim is made for physical devices.

## 4. Visual polish

- A gilded title logo (soft shadow, ink outline, brass-to-copper face) replaces plain black serif text.
- A soft shadow under every carried part, so it visibly lifts off the board; removed on drop, snap or cancel.
- Music Box captions now sit under their buttons (they ran over the bezels), the tempo readout fits its gap.
- The shop's "Music Box" label is centred under its plaque, clear of Kip.

## 5. Magnus visits the shop

`magnusPhase` (unit-tested) turns progress into a wordless arc: nothing before the first repair → a dark
shape crossing the window (1–2 repairs) → a cheeky visit to the hanging birdcage once the Act I clues are
in, fleeing with a drifting feather if tapped → a permanent, friendly regular after the festival who
preens and says one of his existing recorded lines when tapped. None of it runs in Wind-Down.

## Verification record

All on the final code, with real browser input where noted (headless Chromium, Canvas renderer).

| Check | Result |
| --- | --- |
| `npx tsc --noEmit` | clean |
| `npm test` | 32 files, **369 tests** pass (350 before; 19 new for the hand planner, connection policy and Magnus phases); every authored room solution still passes in every age mode |
| `npm run check:drawers` (dev server) | 183 room × style combinations: the drawer is shown in 144 and hidden in 39, always exactly when something belongs in it |
| `npm run check:show-me` (dev server) | passes; includes a regression assertion that an automatic trigger never restarts a glove that is already playing (mutation-tested: it fails against the old behaviour) |
| `npm run check:boot` (production preview) | 1.07 MB before ready; 9.63 MB in the first 45 s; 48 pictures + 1,215 recordings cached on an open connection; none under Data Saver or mobile data |
| `npm run check:offline` (production preview) | 48 pictures cached; all 10 added puzzle kinds playable with the network off |
| `npm run check:pages` | 1,267 published files identical to the source build; `docs/play` rebuilt and byte-reproducible (two builds, identical checksums) |
| Full story from an empty save, production build | Little Tinker, Fixer and Engineer: all 8 repairs, all 61 rooms, every hub and a Quick Fix, no page errors |
| Touch-only phone playthrough (667×375) | 8 repairs, 61 rooms, every hub; no page, console or frozen-loop errors |
| Real-input puzzle sweep (`visual-puzzle-sweep.mjs`, no solve hooks) | 25 kinds × 3 Play Styles = 75/75 solved by real mouse drags and taps |
| Real drag started while the glove is demonstrating (story mode) | the touch cancels the glove and the child's own drag fixes the room |
| Magnus taps | friend: his bubble appears; visitor: he is gone after a tap; no errors |

## Left alone on purpose

- **Kip's Nook** stays sparse until furniture is bought; that is the shiny-bit sink the design intends.
- **No new dialogue.** Voices are generated locally with a key this work never touched, and a spoken
  line without a recording would break the reading-free rule for Little Tinker. Magnus's visits and
  the hand are wordless; his tap-lines are existing recordings.
- **No Graphics-to-texture baking.** The profile showed script time per frame is small already.
- **The art direction and the other 43 painted assets** (q=92) are untouched.
- **The 20:9 phone pillarbox** (the 1280×720 canvas is fitted, leaving dark side bars) is unchanged.

Not established: behaviour on physical Android/iOS devices, real mobile networks (the emulation above
is page-level only), or human judgement of the new logo, glove and magpie art.
