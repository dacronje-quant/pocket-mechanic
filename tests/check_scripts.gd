extends Node

var args: PackedStringArray

var bad := 0

func _ready() -> void:
	_dir("res://")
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
