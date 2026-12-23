extends Stage
## How loud things are, and whether the spoken words are also written. Each in three steps.

const ROWS := [["music", "music"], ["sound", "sfx"], ["talk", "voice"]]
var place: Place
var _b: Array[Btn] = []
var _bars: Bars
var _words: Btn


func begin() -> void:
	place = Place.new("shop", "room")
	add_child(place)
	add_child(Kit.once("setboard", func(k: Kit) -> void:
		k.mat("clean:gold").prism(RoomSet._round(Vector2(0, 0.9), 11.2, 6.8, 0.8), -2.4, -2.1, 0.08)
		k.mat(RoomSet.shade("#33484e", 0.0)).prism(RoomSet._round(Vector2(0, 0.9), 10.6, 6.2, 0.6), -2.1, -2.0, 0.0), false))
	var k := Wear.kip()
	k.position = Vector3(-6.4, Place.LEDGE, 1.1)
	k.scale = Vector3.ONE * 1.5
	add_child(k)
	button("back", Vector2(0, 0), Vector2(66, 66), back, 88.0)
	for i in 3:
		_b.append(button(ROWS[i][0], Vector2(0.5, 0.5), Vector2(-250, -190 + i * 108), _step.bind(ROWS[i][1]), 92.0))
	_words = button("words", Vector2(0.5, 0.5), Vector2(-250, 134), func() -> void:
		Save.settings.words = not Save.settings.words
		Save.write(), 92.0)
	_bars = Bars.new()
	ui.add_child(_bars)
	Snd.music("shop")


func back() -> void:
	Save.write()
	Game.it.go("shop" if Save.players[Save.who] and Save.did("prologue") else "title")


func _step(what: String) -> void:
	var v := float(Save.settings[what])
	_set_to(what, 0.0 if v >= 0.99 else minf(1.0, v + 0.25))


func _set_to(what: String, v: float) -> void:
	Save.settings[what] = v
	Snd.volumes()
	Save.write()
	if what == "voice": Snd.say("room.fixed")
	elif what == "sfx": Snd.play("ding")


func down(_f: Puzzle.Finger, p: Vector2) -> void:
	var mid := get_viewport().get_visible_rect().size * 0.5
	for i in 3:
		for q in 5:
			if p.distance_to(mid + Vector2(-140 + q * 92, -190 + i * 108)) < 48.0:
				_set_to(ROWS[i][1], q / 4.0)
				return
	if Rect2(mid + Vector2(-190, 90), Vector2(420, 90)).has_point(p):
		Save.settings.words = not Save.settings.words
		Save.write()
		Snd.play("click")


class Bars:
	extends Control
	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		var mid := get_viewport_rect().size * 0.5
		var dark := Color("#2b1a12")
		for i in 3:
			var v := float(Save.settings[ROWS[i][1]])
			for q in 5:
				var p := mid + Vector2(-140 + q * 92, -190 + i * 108)
				var on := v >= q / 4.0 - 0.01 and (q > 0 or v < 0.01)
				if q == 0:
					draw_circle(p, 26, dark, true, -1, true)
					draw_circle(p, 20, Color("#e8604a") if on else Color("#6d7f84"), true, -1, true)
					draw_line(p + Vector2(-9, -9), p + Vector2(9, 9), dark, 5, true)
					draw_line(p + Vector2(9, -9), p + Vector2(-9, 9), dark, 5, true)
				else:
					var h := 26.0 + q * 11.0
					var r := Rect2(p + Vector2(-26, 32 - h), Vector2(52, h))
					var sb := StyleBoxFlat.new()
					sb.bg_color = Color("#ffcf4a") if on else Color("#6d7f84")
					sb.border_color = dark
					sb.set_border_width_all(6)
					sb.set_corner_radius_all(14)
					draw_style_box(sb, r)
		var w: bool = Save.settings.words
		var sb2 := StyleBoxFlat.new()
		sb2.bg_color = Color("#7ccf55") if w else Color("#6d7f84")
		sb2.border_color = dark
		sb2.set_border_width_all(6)
		sb2.set_corner_radius_all(32)
		draw_style_box(sb2, Rect2(mid + Vector2(-166, 102), Vector2(130, 64)))
		draw_circle(mid + Vector2(-68 if w else -134, 134), 24, Color("#fff3d6"), true, -1, true)
		draw_arc(mid + Vector2(-68 if w else -134, 134), 24, 0, TAU, 32, dark, 5, true)
