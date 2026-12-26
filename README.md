# Pocket Mechanic

Kip, a wind-up robot the size of a thumb, climbs inside broken treasures and mends them.
A puzzle story for children of 4 to 10, made with Godot 4.7. It runs in a browser and on Android.

**Play:** <https://dacronje-quant.github.io/pocket-mechanic/>

- 8 machines with 41 rooms, and 3 sizes of puzzle in every room: 369 puzzles of 33 kinds.
  Who comes back to a finished room finds a new one
- A spoken story in 31 scenes, with Nana, Kip, Tess and a very vain magpie
- No reading needed, no way to lose, no ads, nothing to buy, nothing online

## Working on it
Open the folder with Godot 4.7, or:

```bash
godot --path .
```

Everything that can be checked without a screen (every puzzle solved by its own hints, by
finger, and after a mess of random pokes; the whole story from start to end):

```bash
godot --headless --import
```

```bash
sh tests/all.sh
```

The web game is in `docs/play/`, which GitHub Pages publishes. Make it again after a change:

```bash
godot --headless --export-release Web docs/play/index.html
```

The pictures of the town, the rooms and the machines are made by scripts (`pip install bpy pillow`; about half an hour for all
of them). One scene or machine, small and quick, to look at:

```bash
python tools/scenes/scenes.py street-day street.png 40 12
```

```bash
python tools/scenes/machines.py tea lit tea.png 500 12
```

`sh tools/scenes/all.sh folder` makes every one of them at full size and puts them into the game.

Android: run **Build Android APK** in the Actions tab.

## Where things are
| | |
|---|---|
| `core/` | the game itself: screens, saving, sound, buttons |
| `screens/` | title, shop, story, doll's house, attic, dressing up, settings |
| `puzzles/` | one file for each kind of puzzle |
| `data/` | the story, the rooms, the levels, the spoken lines |
| `kit/` | the workshop everything is built from: shapes, paints, Kip, places |
| `tools/` | level makers and picture makers (Python) |
| `tools/scenes/` | the model town, its rooms and its machines (Blender, from Python) |
| `docs/DESIGN.md` | how the game is meant to feel |

The first version, made with Phaser, is kept in the history of `main`, at commit `5e3eba9`.
The lettering is Fredoka, under the SIL Open Font License (`art/Fredoka-OFL.txt`).
