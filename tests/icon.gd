extends Node
## Renders Kip for the icon: run.gd -- icon folder
var args: PackedStringArray

func _ready() -> void:
	var v := SubViewport.new()
	v.size = Vector2i(1024, 1024)
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	v.msaa_3d = Viewport.MSAA_4X
	add_child(v)
	var w := Node3D.new()
	v.add_child(w)
	RoomSet.lights(w)
	for c in w.get_children():
		if c is WorldEnvironment: c.environment.background_color = Color(0, 0, 0, 0)
	var k := Kip.new()
	w.add_child(k)
	k.mood = "happy"
	k.face = 0.28
	k.do("wave", 100.0)
	var cam := Camera3D.new()
	cam.fov = 20
	cam.position = Vector3(0.05, 0.9, 5.9)
	v.add_child(cam)
	for i in 40: await get_tree().process_frame
	v.get_texture().get_image().save_png(args[0] + "/kip.png")
	get_tree().quit()
