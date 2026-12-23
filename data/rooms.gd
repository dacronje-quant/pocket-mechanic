class_name Rooms
extends RefCounted
## The eight broken treasures and the rooms inside them. The puzzles themselves are in
## levels.json, made and checked by tools/levels.

const ALL := [
	{"id": "r1", "what": "clock", "owner": "albert", "rooms": [
		{"id": "1-1", "kind": "gears", "name": "The Gear Gallery", "say": "1-2.intro", "hints": ["1-2.hint.1"]},
		{"id": "1-2", "kind": "balance", "name": "The Weight Well", "say": "", "hints": []},
		{"id": "1-3", "kind": "shadow", "name": "Finch's Tool Wall", "say": "", "hints": []},
		{"id": "1-4", "kind": "pendulum", "name": "The Pendulum Hall", "say": "", "hints": []},
		{"id": "1-5", "kind": "gears", "name": "The Hands Room", "say": "1-5.intro", "hints": ["1-5.hint.1"]},
	]},
]

static var _levels: Dictionary


static func levels(room: String) -> Array:
	if _levels.is_empty():
		_levels = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	return _levels.get(room, [])


## A room with all it needs: its levels and the painting of its machine.
static func find(id: String) -> Dictionary:
	for r: Dictionary in ALL:
		var i := 0
		for d: Dictionary in r.rooms:
			if d.id == id:
				var out := d.duplicate()
				out.paint = "music" if r.what == "musicbox" else r.what
				out.mirror = i % 2 == 1
				out.levels = levels(id)
				return out
			i += 1
	return {}
