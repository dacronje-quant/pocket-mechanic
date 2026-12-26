# Pocket Mechanic: how the game is meant to feel

Kip, a wind-up robot the size of a thumb, climbs inside broken treasures and mends them.
For children of 4 to 10. Made with Godot 4.7; it runs in a browser and on Android.

## Promises
1. **Machines, not boards.** Every puzzle is a real machine you can see work. Mending it makes something happen.
2. **Nothing needs reading.** A white-gloved hand shows how, Nana says it aloud, numbers and words are extras.
3. **Nobody loses.** Wrong tries wobble, undo never runs out, the bulb always helps.
4. **Every spoken word is a recording.** No line without its voice; new beats are played out silently.
5. **One thing to collect.** Each room has a small, a middle and a big puzzle: one golden gear each. No money, no shop, no timers.

## A repair
Doorbell and story → the machine opens like a doll's house → room by room → the great lever: the power runs
through every room you mended in one long shot → the owner's joy, a lost treasure given back, a gift for Kip.

## Pictures
- **One world, one workshop.** Streets, rooms and machines are models, built and photographed in Blender by the scripts in
  `tools/scenes`. The broken clock on the counter, the clock whose windows you climb into, the mended clock on the shelf and
  the walls inside it are one and the same model, so nothing ever looks different from what it was a moment ago.
- **A toy theatre.** Each picture is laid over simple shapes in Godot from the spot where it was taken (`kit/plate.gd`), near and
  far apart, so there is depth when the eye moves. What lives is moved in Godot: clouds, rain, lamps, dust in the light, the
  big wheel, the hands of the clock, the lid of the tea machine, the wheels of the train.
- **Calm behind, clear in front.** Every room tells whose inside it is at its edges and stays quiet in the middle, behind the
  board. Only things you can touch have an ink outline and shine.
- **Kip and Tess are toys**, built and moved in Godot. **The townsfolk are paintings** cut out of paper: they breathe, sway,
  look about and nod while they speak, so the two never look like the same kind of thing.
- One big green button is always the way on.

## How puzzles get harder
Each kind is met small. The middle and big ones add one idea (a switch that turns by itself, a colour that must be mixed),
never just more pieces. No machine asks the same thing twice unless there is something new in it. For every size there are three
puzzles: whoever comes back to a finished one gets the next. Dots beside each size show how many
of them are done, the yellow button after a puzzle brings another like it, and a mended window keeps its play button while something new waits. What Nana says, the name of the room and the board must fit together. Levels are made backwards from their solution or checked by a solver, and sorted by the moves they need.
