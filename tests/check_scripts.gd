extends Node
## Every script can be read, and every picture that a scene, a room or a machine asks for is there.

var args: PackedStringArray

var bad := 0

func _ready() -> void:
	_dir("res://")
	_pictures()
	print("scripts bad: %d" % bad)
	get_tree().quit(1 if bad else 0)


func _dir(p: String) -> void:
	for d in DirAccess.get_directories_at(p):
		if not d.begins_with("."):
			_dir(p.path_join(d))
	for f in DirAccess.get_files_at(p):
		if f.ends_with(".gd"):
			var s := load(p.path_join(f)) as GDScript
			if s == null or not s.can_instantiate():
				print("BAD ", p.path_join(f))
				bad += 1


func _want(pic: String) -> void:
	if ResourceLoader.exists("res://art/%s.webp" % pic): return
	print("BAD no picture ", pic)
	bad += 1


func _pictures() -> void:
	for id: String in Tale.SCENES:
		var s: Dictionary = Tale.SCENES[id]
		if s.has("room"): continue
		var time: String = s.get("time", "day")
		if s.place == "shop": _want("scenes/shop-" + time)
		else:
			var where := "street" if s.place == "party" else str(s.place)
			_want("scenes/%s-%s_near" % [where, "feast" if s.place == "party" or s.get("feast", false) else time])
			_want("scenes/%s-%s_far" % ["street" if where in ["hill", "fair"] else where, time])
	for r: Dictionary in Rooms.ALL:
		var m := Outside.facts(r.what)
		if (m.cells as Array).size() < (r.rooms as Array).size():
			print("BAD too few windows: ", r.what)
			bad += 1
		for q: String in ["", "_lit"]: _want("things/%s%s" % [r.what, q])
		_want("scenes/" + str(r.what))
		for part: String in m.parts: _want("scenes/%s_%s" % [r.what, part])
		for q: Dictionary in r.rooms: _want("scenes/room-" + str(Rooms.find(q.id).paint))
	for n: String in ["stand", "room-attic", "fair-day_wheel", "fair-day_cabins", "cloud-1", "cloud-2", "cloud-3"]: _want("scenes/" + n)
