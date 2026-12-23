class_name Lines
extends RefCounted
## Every recorded line: who says it, the words, the file. See tools/pick_voices.py.

static var _d: Dictionary


static func all() -> Dictionary:
	if _d.is_empty():
		_d = JSON.parse_string(FileAccess.get_file_as_string("res://data/lines.json"))
	return _d


static func has(id: String) -> bool:
	return all().has(id)


static func words(id: String) -> String:
	return all()[id].text if has(id) else ""


static func who(id: String) -> String:
	return all()[id].who if has(id) else ""


static func path(id: String) -> String:
	return "res://audio/voice/%s.ogg" % all()[id].file if has(id) else ""
