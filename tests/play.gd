extends Node
## A picture of a puzzle: run.gd -- play out.png room size [solved | N moves] [wait]
var args: PackedStringArray

func _ready() -> void:
	var a := args
	var d := Rooms.find(a[1])
	var r := Node3D.new()
	add_child(r)
	RoomSet.lights(r)
	var s := RoomSet.new(d.paint, d.get("mirror", false))
	r.add_child(s)
	var c := Camera3D.new()
	c.fov = RoomSet.FOV
	c.position.z = RoomSet.DIST
	r.add_child(c)
	var k := Kip.new()
	k.position = Vector3(-6.5, s.floor_y, 1.2)
	k.scale = Vector3.ONE * 1.35
	r.add_child(k)
	var p: Puzzle = (load("res://puzzles/%s.gd" % d.kind) as GDScript).new()
	s.add_child(p)
	p.kip = k
	p.start(d.levels[int(a[2])], int(a[2]), s, a.size() > 3 and a[3] == "solved")
	if a.size() > 3 and a[3].is_valid_int():
		for i in int(a[3]):
			(p.hint().run as Callable).call()
	for f in (int(a[4]) if a.size() > 4 else 25): await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[0])
	get_tree().quit()
