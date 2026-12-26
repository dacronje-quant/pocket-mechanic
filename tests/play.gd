extends Node
## Pictures of puzzles: run.gd -- play folder "room size[.turn] [solved | N moves] [frames]" ...
var args: PackedStringArray

func _ready() -> void:
	var r := Node3D.new()
	add_child(r)
	RoomSet.lights(r)
	var c := Camera3D.new()
	c.fov = RoomSet.FOV
	c.position.z = RoomSet.DIST
	r.add_child(c)
	for n in range(1, args.size()):
		var a := args[n].split(" ")
		var d := Rooms.find(a[0])
		var s := RoomSet.new(d.paint, d.get("mirror", false))
		r.add_child(s)
		var k := Kip.new()
		k.position = Vector3(-6.45, s.floor_y, 1.2)
		k.scale = Vector3.ONE * 1.2
		s.add_child(k)
		var at := a[1].split(".")
		var l := Rooms.level(a[0], int(at[0]), int(at[1]) if at.size() > 1 else 0)
		var p: Puzzle = (load("res://puzzles/%s.gd" % l.get("kind", d.kind)) as GDScript).new()
		s.add_child(p)
		p.kip = k
		p.start(l.duplicate(true), int(at[0]), s, a.size() > 2 and a[2] == "solved")
		if a.size() > 2 and a[2].is_valid_int():
			for i in int(a[2]):
				(p.hint().run as Callable).call()
		for f in (int(a[3]) if a.size() > 3 else 25): await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/pm_shot_%02d.png" % [args[0], n])
		s.queue_free()
		await get_tree().process_frame
	get_tree().quit()
