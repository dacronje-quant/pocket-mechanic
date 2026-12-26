# Pocket Mechanic: notes for Claude

Puzzle story for children of 4 to 10. Godot 4.7, GDScript, `gl_compatibility`. Read `docs/DESIGN.md` first.

## Rules that do not bend
- Child safety (GDD §26): no ads, no purchases, no online features, no free text from players.
- No-fail design (GDD §11): wrong parts wiggle back or do something funny; nothing breaks; unlimited undo.
- The game is reading-free: no instructions that need text; hints are visual or spoken.
- Storage access must fail safely; the game must work without it.
- Every room has levels that a test solves. Never ship a room without `sh tests/all.sh` passing.
- Backgrounds stay calm. Characters, puzzles and buttons are what stands out. No blurry pictures.

## Secrets
- `ELEVENLABS_API_KEY` is only read by local generation scripts from the root `.env` or
  environment. `.env` is ignored. Never print or commit the key or put it in client code.
  `GEMINI_API_KEY` remains optional for painted art. Commit generated media instead.

## Commands
- `godot --headless --import` after a fresh clone, then `sh tests/all.sh` (about a minute)
- `godot --headless --fixed-fps 60 -s tests/run.gd -- fingers 3-5`: one test, one room (`3` for a whole machine)
- `… -- sound 3-1`: listens whether a mended room stays quiet once it is left. Puzzles play sounds through `Snd`; `Puzzle` mutes them when nobody looks
- `sh tests/shot.sh out.jpg "3-5 2.1 4 60"`: a puzzle as a picture: room, size.which, moves made (or `solved`), frames
- `sh tests/look.sh out.jpg "story:r1d 5" "house:r3 1 a,+r3_3 2,0,1"`: pictures of screens (needs Xvfb)
- `python3 tools/levels/make.py [kinds]`: makes `data/levels.json` again (room → size → a few puzzles; `more()` in a maker holds the hand-made extra ones)
- `sh tools/scenes/all.sh <folder>`: every picture of the town, rooms and machines again (Blender: `pip install bpy pillow`; what the folder
  already holds is kept, so delete the ones you changed). `scenes.py street-day out.png 40 12` and `machines.py tea lit out.png 500 12` make one, quickly
- `godot --headless --export-release Web docs/play/index.html`, then `node tests/web/play.js <folder>`

## How it fits together
- `core/main.gd` (`Game.it.go("shop")`) changes screens; each extends `core/stage.gd`.
- `data/story.gd` holds the order of the story and every scene as a list of beats.
- Backgrounds and machines are pictures of models in `tools/scenes`, laid over simple shapes with `kit/plate.gd` (seen from (0, 0, 16.8), 30°).
  `kit/place.gd` sets up the story places, `kit/room_set.gd` the rooms, `kit/outside.gd` the whole machines (measures in `data/machines.json`).
  The measures in `tools/scenes` and in Godot are the same: change both together.
- A puzzle extends `puzzles/puzzle.gd` and gives `build`, `solved_now`, `save_state`, `load_state`
  and `hint` ({from, to or line, run}). `hint` must lead to the end from any state: the lamp, the glove,
  and all tests rely on it. A level may name its own `kind` (Magnus's Nest: `nest` first, then `wish`).
- A new spoken line needs a recording in `audio/voice` and an entry in `data/lines.json`.

## Traps in GDScript
- No `match` inside a lambda. Do not name functions `ease`, `type`, `_set` or `_get`.
- Give variables a type when they come from a Dictionary. JSON turns every number into a float.
- No instance uniforms with this renderer; each node gets its own material.
