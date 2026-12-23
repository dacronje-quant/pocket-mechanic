class_name Rooms
extends RefCounted
## The eight broken treasures and the rooms inside them. The puzzles themselves are in
## levels.json, made and checked by tools/levels.

const ALL := [
	{"id": "r1", "what": "clock", "owner": "albert", "rooms": [
		{"id": "1-1", "kind": "gears", "name": "The Gear Gallery"},
		{"id": "1-2", "kind": "balance", "name": "The Weight Well"},
		{"id": "1-3", "kind": "tools", "name": "Finch's Tool Wall"},
		{"id": "1-4", "kind": "pendulum", "name": "The Pendulum Hall"},
		{"id": "1-5", "kind": "gears", "name": "The Hands Room"},
	]},
	{"id": "r2", "what": "musicbox", "owner": "rosa", "rooms": [
		{"id": "2-1", "kind": "sort", "name": "The Velvet Drawer"},
		{"id": "2-2", "kind": "pins", "name": "The Pin Garden"},
		{"id": "2-3", "kind": "gears", "name": "The Governor's Fan"},
		{"id": "2-4", "kind": "slide", "name": "Abuela's Locket"},
		{"id": "2-5", "kind": "cams", "name": "Clementine's Stage"},
	]},
	{"id": "r3", "what": "train", "owner": "theo", "rooms": [
		{"id": "3-1", "kind": "track", "name": "Toy Town Station"},
		{"id": "3-2", "kind": "cake", "name": "The Twins' Cake"},
		{"id": "3-3", "kind": "rush", "name": "The Shunting Yard"},
		{"id": "3-4", "kind": "pack", "name": "The Cargo Car"},
		{"id": "3-5", "kind": "points", "name": "The Party Express"},
	]},
	{"id": "r4", "what": "radio", "owner": "marigold", "rooms": [
		{"id": "4-1", "kind": "wires", "name": "Copper Crossroads"},
		{"id": "4-2", "kind": "sudoku", "name": "The Fuse Box"},
		{"id": "4-3", "kind": "echo", "name": "The Hum-bug Choir"},
		{"id": "4-4", "kind": "tune", "name": "The Dial Observatory"},
		{"id": "4-5", "kind": "knots", "name": "The Great Speaker"},
	]},
	{"id": "r5", "what": "tea", "owner": "pepperwhistle", "rooms": [
		{"id": "5-1", "kind": "jugs", "name": "The Water Tank"},
		{"id": "5-2", "kind": "pipes", "name": "The Pipe Maze"},
		{"id": "5-3", "kind": "recipe", "name": "The Tea Blender"},
		{"id": "5-4", "kind": "cams", "name": "The Pantry"},
		{"id": "5-5", "kind": "pistons", "name": "Piston Plaza"},
	]},
	{"id": "r6", "what": "bertie", "owner": "pockets", "rooms": [
		{"id": "6-1", "kind": "lights", "name": "The Button Board"},
		{"id": "6-2", "kind": "tilt", "name": "Marble Alley"},
		{"id": "6-3", "kind": "marble", "name": "The Marble Run"},
		{"id": "6-4", "kind": "cards", "name": "The Card Reader"},
		{"id": "6-5", "kind": "cards", "name": "The Dance Studio"},
	]},
	{"id": "r7", "what": "orrery", "owner": "juniper", "rooms": [
		{"id": "7-1", "kind": "light", "name": "Mirror Lane"},
		{"id": "7-2", "kind": "rings", "name": "The Planet Rings"},
		{"id": "7-3", "kind": "light", "name": "The Prism Garden"},
		{"id": "7-4", "kind": "stars", "name": "The Star Projector"},
		{"id": "7-5", "kind": "shadow", "name": "The Moon Theatre"},
	]},
	{"id": "r8", "what": "tower", "owner": "nana", "rooms": [
		{"id": "8-1", "kind": "crane", "name": "The Foundation Weights"},
		{"id": "8-2", "kind": "pipes", "name": "The Steam Lift"},
		{"id": "8-3", "kind": "gears", "name": "The Gear Cathedral"},
		{"id": "8-4", "kind": "pendulum", "name": "The Pendulum Bridge"},
		{"id": "8-5", "kind": "light", "name": "The Four Faces"},
		{"id": "8-6", "kind": "nest", "name": "Magnus's Nest"},
	]},
]

static var _levels: Dictionary


## All puzzles of a room: for each of the three sizes a few to choose from.
static func levels(room: String) -> Array:
	if _levels.is_empty():
		_levels = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	return _levels.get(room, [])


## The puzzle of that size for the `turn`th visit.
static func level(room: String, size: int, turn := 0) -> Dictionary:
	var some: Array = levels(room)[size]
	return some[posmod(turn, some.size())]


## A room with all it needs: what it is and the painting of its machine.
static func find(id: String) -> Dictionary:
	for r: Dictionary in ALL:
		var i := 0
		for d: Dictionary in r.rooms:
			if d.id == id:
				var out := d.duplicate()
				out.paint = "music" if r.what == "musicbox" else r.what
				out.mirror = i % 2 == 1
				return out
			i += 1
	return {}
