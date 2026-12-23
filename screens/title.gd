extends Stage
## The street at dusk in front of the shop, the name in brass letters, and one big button.
## Below it three medals: who is playing.

const FACES := ["copper", "blue", "red"]
var place: Place
var kip: Kip
var _heads: Array = []
var _name: Node3D
var _t := 0.0
var _sure := -1
var _bin: Btn


func begin() -> void:
	place = Place.new("street", "dusk")
	add_child(place)
	_name = Node3D.new()
	add_child(_name)
	_name.position = Vector3(0, 2.6, 0.5)
	var logo := Puppet.picture("res://art/ui/logo.webp", 3.5)
	logo.position = Vector3(0, -1.75, 0.2)
	logo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_name.add_child(logo)
	_name.add_child(_gear_dot())
	kip = Wear.kip()
	kip.scale = Vector3.ONE * 2.0
	kip.position = Vector3(-5.0, Place.LEDGE, 1.0)
	kip.face = 0.45
	kip.mood = "happy"
	add_child(kip)
	kip.do("wave", 1.8)
	var c := Puppet.new("pudding", 2.2)
	c.position = Vector3(5.6, Place.LEDGE, 0.5)
	Plate.under(c, c.wide * 1.1)
	add_child(c)
	for i in 3:
		var k := Kip.new()
		k.body_paint = Wear.PAINTS[FACES[i]]
		if Save.players[i]:
			k.body_paint = Wear.PAINTS.get(Save.players[i].paint, "copper")
			k.hat = Save.players[i].hat
		k.position = Vector3((i - 1) * 2.1, -3.78, 2.4)
		add_child(k)
		_heads.append(k)
	var b := button("play", Vector2(0.5, 0.5), Vector2(0, 74), _go, 176.0)
	b.pulse = true
	button("cog", Vector2(1, 0), Vector2(-66, 66), func() -> void: Game.it.go("settings"), 88.0)
	_bin = button("bin", Vector2(0.5, 1), Vector2(330, -56), _wipe, 70.0)
	var m := Medals.new()
	m.title = self
	ui.add_child(m)
	ui.move_child(m, 0)
	Snd.music("title")
	_pick(Save.who, false)


func _gear_dot() -> Node3D:
	var n := Node3D.new()
	for s: float in [-1.0, 1.0]:
		var g := Kit.once("titlegear", func(k: Kit) -> void:
			k.mat("clean:brass").rim(Parts.gear_outline(12), 0.42, -0.1, 0.1, 0.03)
			k.disc(0.2, -0.1, 0.12, 0.03)
			for i in 3: k.put(Vector3.ZERO, Basis(Vector3.BACK, PI * i / 3)).box(Vector3.ZERO, Vector3(1.0, 0.12, 0.14), 0.02))
		g.position = Vector3(s * 4.35, 0.75, 0)
		g.set_meta("way", s)
		n.add_child(g)
	n.name = "Gears"
	return n


func back() -> void:
	if not OS.has_feature("web"): get_tree().quit()


func _pick(i: int, loud := true) -> void:
	Save.who = i
	_sure = -1
	if loud:
		_heads[i].cheer()
		Snd.play("robot_" + ["classic", "bubbly", "retro"][i])
		Save.write()
	if Save.players[i]:
		Wear.dress(kip)
	else:
		kip.hat = ""
		kip.key_kind = "eight"
		kip.body_paint = Wear.PAINTS[FACES[i]]
	kip.rebuild()
	kip.boing()


## Throwing a game away takes two presses.
func _wipe() -> void:
	if Save.players[Save.who] == null: return
	if _sure != Save.who:
		_sure = Save.who
		Snd.play("nuhUh")
		_heads[Save.who].do("shake")
		_heads[Save.who].mood = "sad"
	else:
		Save.players[Save.who] = null
		Save.write()
		Game.it.go("title")


func _go() -> void:
	if Save.players[Save.who] == null:
		Save.me.paint = FACES[Save.who]
		if FACES[Save.who] != "copper": Save.me.gifts.append("paint:" + FACES[Save.who])
	Save.write()
	Game.it.go("shop" if Save.did("prologue") else "story:prologue")


func down(_f: Puzzle.Finger, p: Vector2) -> void:
	for i in 3:
		if p.distance_to(cam.unproject_position(_heads[i].position + Vector3(0, 0.9, 0))) < 74.0:
			_pick(i)
			return
	if p.distance_to(cam.unproject_position(kip.position + Vector3(0, 1.8, 0))) < 120.0:
		kip.cheer()
		Snd.play("robot_classic")


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	_name.position.y = 2.5 + sin(_t * 1.3) * 0.06
	_name.rotation.y = sin(_t * 0.7) * 0.07
	for g: Node3D in _name.get_node("Gears").get_children(): g.rotation.z += dt * 0.8 * float(g.get_meta("way"))
	for i in 3:
		var on := i == Save.who
		_heads[i].scale = _heads[i].scale.lerp(Vector3.ONE * (0.98 if on else 0.72), minf(1.0, dt * 9.0))
		if _sure != i: _heads[i].mood = "happy" if on else "calm"
	_bin.shown = Save.players[Save.who] != null and not (Save.players[Save.who].story as Array).is_empty()
	var at := cam.unproject_position(Vector3(4.6, -3.0, 2.4))      # beside the three, whatever the shape of the screen
	var v := get_viewport().get_visible_rect().size
	_bin.off = at - Vector2(v.x * 0.5, v.y)
	_bin.pulse = _sure == Save.who


class Medals:
	extends Control
	var title: Node

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		var f := Stage.lettering(650)
		for i in 3:
			var p: Vector2 = title.cam.unproject_position(title._heads[i].position + Vector3(0, 0.0, 0))
			var n := 0
			if Save.players[i]:
				var was := Save.who
				Save.who = i
				n = Save.gear_count()
				Save.who = was
			if i == Save.who:
				draw_arc(p + Vector2(0, -58), 76, 0, TAU, 60, Color(1, 0.88, 0.5), 7, true)
			if n > 0:
				var r := Rect2(p + Vector2(-34, -20), Vector2(68, 28))
				var sb := StyleBoxFlat.new()
				sb.bg_color = Color(0.17, 0.1, 0.07, 0.95)
				sb.set_corner_radius_all(14)
				draw_style_box(sb, r)
				draw_texture_rect(Btn.art("gold"), Rect2(r.position + Vector2(4, 3), Vector2(22, 22)), false)
				draw_string(f, r.position + Vector2(29, 21), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.93, 0.78))
