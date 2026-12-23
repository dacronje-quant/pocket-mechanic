extends Stage
## Dressing up: everything Kip has been given, on a rail. A touch puts it on.

const ROWS := {"hat": ["", "party", "captain", "feather", "top", "grad", "crown", "chef", "bow", "flowers"], "key": ["eight", "heart", "whisk", "note", "star", "anchor"], "paint": ["copper", "teal", "red", "blue", "gold", "plum"]}
var place: Place
var kip: Kip
var tess: Kip
var who: Kip
var tab := "hat"
var _things: Array = []
var _tabs: Dictionary[String, Btn] = {}
var _swap: Btn
var _t := 0.0


func begin() -> void:
	place = Place.new("shop", "room")
	add_child(place)
	add_child(Kit.once("mirror", func(k: Kit) -> void:
		k.mat("clean:gold").prism(RoomSet._round(Vector2(-4.4, 0.9), 5.0, 7.0, 2.4), -2.7, -2.4, 0.08)
		k.mat("plain:#a9cfd6").prism(RoomSet._round(Vector2(-4.4, 0.9), 4.3, 6.3, 2.1), -2.4, -2.36, 0.0)
		k.mat(RoomSet.shade("#33484e", 0.0)).prism(RoomSet._round(Vector2(3.4, 0.95), 8.6, 6.4, 0.6), -2.6, -2.4, 0.05), false))
	kip = Wear.kip()
	add_child(kip)
	if Save.did("tb"):
		tess = Wear.tess()
		add_child(tess)
		_swap = button("again", Vector2(0, 1), Vector2(80, -80), _other, 104.0)
	who = kip
	button("back", Vector2(0, 0), Vector2(66, 66), back, 88.0)
	for i in 3:
		var n: String = ["hat", "key", "paint"][i]
		_tabs[n] = button(["hat", "key", "brush"][i], Vector2(0.5, 1), Vector2(110 + i * 130, -76), _open.bind(n), 108.0)
	Snd.music("shop")
	Snd.say("shop.paint")
	_open("hat")


func back() -> void:
	Save.write()
	Game.it.go("shop")


func _other() -> void:
	who = tess if who == kip else kip
	_open("hat" if tab == "paint" else tab)
	who.cheer()
	Snd.play("robot_" + ("musicbox" if who == tess else "classic"))


func _open(what: String) -> void:
	tab = what
	for t in _things: (t[0] as Node3D).queue_free()
	_things.clear()
	var i := 0
	for id: String in ROWS[what]:
		var have := id == "" or Wear.has(what, id)
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3(0.3 + (i % 4) * 2.05, 2.75 - (i / 4) * 2.0, -1.6)
		if id == "":
			n.add_child(Kit.once("nohat", func(k: Kit) -> void:
				k.mat("cream").torus(Vector3.ZERO, 0.42, 0.07)
				k.tube([Vector3(-0.3, -0.3, 0), Vector3(0.3, 0.3, 0)], 0.07, 8)))
		elif have:
			var m := Wear.show_thing(what, id)
			m.scale = Vector3.ONE * (1.55 if what == "hat" else 1.9)
			m.position.y = -0.3 if what == "hat" else 0.0
			n.add_child(m)
		else:
			n.add_child(Kit.once("notyet", func(k: Kit) -> void:
				k.mat("plain:#4d666c").disc(0.5, -0.05, 0.05, 0.02, 30)
				k.mat("plain:#6f8a90").torus(Vector3(0, 0.12, 0.06), 0.14, 0.045)
				k.box(Vector3(0, -0.1, 0.08), Vector3(0.4, 0.3, 0.06), 0.02), false))
		if not have or id == "":
			for c: GeometryInstance3D in n.get_children(): c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_things.append([n, id, have])
		i += 1
	for k in _tabs: _tabs[k].pulse = k == what


func down(_f: Puzzle.Finger, p: Vector2) -> void:
	for t in _things:
		if p.distance_to(cam.unproject_position((t[0] as Node3D).position)) < 72.0:
			if not t[2]:
				Snd.play("nuhUh", 1.2, 0.5)
				return
			var pre := "tess_" if who == tess else ""
			if tab == "paint": Save.me.paint = t[1]
			else: Save.me[pre + tab] = t[1]
			Wear.dress(who)
			who.rebuild()
			who.boing()
			who.cheer()
			Snd.play("sparkle", 1.2, 0.7)
			return
	for k: Kip in [kip, tess]:
		if k and p.distance_to(cam.unproject_position(k.position + Vector3(0, 1.8, 0))) < 130.0:
			if k != who: _other()
			else:
				k.do("wave")
				Snd.play("robot_bubbly")


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	for k: Kip in [kip, tess]:
		if k == null: continue
		var me := k == who
		var to := Vector3(-4.5, Place.LEDGE, 1.0) if me else Vector3(-7.4, Place.LEDGE, 0.2)
		k.position = k.position.lerp(to, 1.0 - exp(-dt * 7.0))
		k.scale = k.scale.lerp(Vector3.ONE * (2.3 if me else 1.2), 1.0 - exp(-dt * 7.0))
		k.face = 0.35 + (sin(_t * 0.8) * 0.5 if me else 0.0)
	var on := str(Save.me.paint if tab == "paint" else Save.me[("tess_" if who == tess else "") + tab])
	for t in _things:
		var n: Node3D = t[0]
		n.rotation.y = sin(_t * 1.4 + n.position.x) * 0.4
		n.scale = n.scale.lerp(Vector3.ONE * (1.22 if t[1] == on else 0.95), minf(1.0, dt * 8.0))
	_tabs.paint.shown = who == kip
