extends SceneTree
## Runs a test once the whole game is awake: godot -s tests/run.gd -- name [args]
func _init() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args()
	var s := load("res://tests/%s.gd" % a[0]) as GDScript
	if s == null or not s.can_instantiate():
		print("cannot run ", a[0])
		quit(1)
		return
	var n: Node = s.new()
	n.set("args", a.slice(1))
	root.add_child(n)
