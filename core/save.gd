extends Node
## What is remembered: up to three players, and how loud things are.

const PATH := "user://pocket.json"
const EMPTY := {"story": [], "gears": {}, "turns": {}, "gifts": [], "treasures": [], "hat": "", "key": "eight", "paint": "copper", "tess_hat": "", "tess_key": "heart"}

var settings := {"music": 1.0, "sfx": 1.0, "voice": 1.0, "words": true, "calm": false}
var players: Array = [null, null, null]
var who := 0
var frozen := false   # tests write nothing


func _enter_tree() -> void:
	if DisplayServer.get_name() == "headless" or "nosave" in OS.get_cmdline_user_args():
		frozen = true
		return
	var kept := _in_browser()
	if kept == "" and FileAccess.file_exists(PATH): kept = FileAccess.get_file_as_string(PATH)
	if kept != "":
		var d: Variant = JSON.parse_string(kept)
		if d is Dictionary:
			settings.merge(d.get("settings", {}), true)
			var ps: Array = d.get("players", [])
			for i in mini(3, ps.size()):
				if ps[i] is Dictionary:
					players[i] = (ps[i] as Dictionary).merged(EMPTY.duplicate(true))
			who = clampi(int(d.get("who", 0)), 0, 2)


func write() -> void:
	if frozen:
		return
	var all := JSON.stringify({"settings": settings, "players": players, "who": who})
	if OS.has_feature("web"):      # at once, even if the page is closed the next moment
		JavaScriptBridge.eval("try { localStorage.setItem('pocket-godot', %s) } catch (e) {}" % JSON.stringify(all), true)
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f: f.store_string(all)


func _in_browser() -> String:
	if not OS.has_feature("web"): return ""
	var v: Variant = JavaScriptBridge.eval("(() => { try { return localStorage.getItem('pocket-godot') || '' } catch (e) { return '' } })()", true)
	return v if v is String else ""


var me: Dictionary:
	get:
		if players[who] == null:
			players[who] = EMPTY.duplicate(true)
		return players[who]


## Story steps that have happened, such as "r1" (mended) or "tess".
func did(what: String) -> bool:
	return what in me.story


func mark(what: String) -> void:
	if not did(what):
		me.story.append(what)
		write()


## Golden gears of a room: a bit for each size of puzzle.
func gears(room: String) -> int:
	return int(me.gears.get(room, 0))


func win(room: String, size: int) -> bool:
	var had := gears(room)
	var n := turn(room, size)
	me.gears[room] = had | (1 << size)
	me.turns["%s/%d" % [room, size]] = n + 1
	write()
	return had & (1 << size) == 0


## How often a puzzle of this size was finished here: whoever comes again gets another one.
func turn(room: String, size: int) -> int:
	var v: Variant = me.turns.get("%s/%d" % [room, size], gears(room) >> size & 1)
	return int(v) if v is float or v is int else 0


func gear_count() -> int:
	var n := 0
	for r: String in me.gears:
		var b := gears(r)
		n += (b & 1) + (b >> 1 & 1) + (b >> 2 & 1)
	return n
