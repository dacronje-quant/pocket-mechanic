extends Stage
## Plays one scene of data/story.gd: card people on a wooden stage, Kip in front.

const THINGS := {"clock": 4.0, "musicbox": 2.7, "train": 2.5, "radio": 3.2, "tea": 3.7, "bertie": 3.9, "orrery": 3.5, "tower": 4.2}
var place: Node3D
var stage: Place
var people: Dictionary[String, Puppet] = {}
var kip: Kip
var tess: Kip
var thing: MeshInstance3D
var _thing_t := -1.0
var _light := 1.0
var _light_now := 1.0
var _veil: ColorRect
var _hurry := false          # a tap: on with it
var _over := false
var _dance: Puppet
var _t := 0.0
var _bird: MeshInstance3D
var _bird_t := -1.0
var beats: Array
var at := 0


func begin() -> void:
	var s: Dictionary = Tale.SCENES[arg]
	beats = s.beats
	if s.has("room"):
		place = RoomSet.new(s.room, false, Color.WHITE, false)
		var l := Node3D.new()
		add_child(l)
		RoomSet.lights(l)
	else:
		stage = Place.new(s.place, s.get("time", "day" if s.place != "shop" else "room"), s.get("feast", false))
		place = stage
	add_child(place)
	_veil = ColorRect.new()
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.color = Color(0.04, 0.04, 0.12, 0)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_veil)
	ui.move_child(_veil, 0)
	Snd.music(s.get("music", ""))
	button("skip", Vector2(1, 0), Vector2(-66, 66), finish, 84.0)
	_run.call_deferred()


func back() -> void: finish()


func _run() -> void:
	await wait(0.6)
	while at < beats.size() and not _over:
		await _beat(beats[at])
		at += 1
	if not _over: finish()


func finish() -> void:
	if _over: return
	_over = true
	for i in range(at, beats.size()):
		if beats[i][0] == "gift": Wear.gift(beats[i][1], beats[i][2])
		if beats[i][0] == "give": _found(beats[i][1])
	Save.mark(arg)
	Snd.hush()
	Game.it.go(house_or(Tale.after(arg)))


## Scenes inside a machine lead back into it.
func house_or(next: String) -> String:
	return {"mr": "house:r4", "mn": "house:r8"}.get(arg, next)


func _found(what: String) -> void:
	if not what in Save.me.treasures: Save.me.treasures.append(what)


func rest(s: float) -> void:
	if Game.it.quick:
		await get_tree().process_frame
		return
	var end := Time.get_ticks_msec() + int(s * 1000)
	while Time.get_ticks_msec() < end and not _hurry and not _over: await get_tree().process_frame
	_hurry = false


func down(_f: Puzzle.Finger, _p: Vector2) -> void:
	_hurry = true
	if Snd.speaking != "": Snd.hush()


func _z() -> float: return -1.35 if stage == null or stage.kind != "nest" else -1.2


func _beat(b: Array) -> void:
	match b[0]:
		"wait": await rest(b[1])
		"say": await _say(b[1])
		"sfx": Snd.play(b[1], b[2] if b.size() > 2 else 1.0)
		"music": Snd.music(b[1])
		"light": _light = b[1]
		"cam": eye = Vector3(b[1], b[2], 16.8 * float(b[3]))
		"bell":
			Snd.play("dingDong")
			if stage: stage.ring_bell()
			await rest(0.7)
		"fx":
			Bits.throw(self, Vector3(b[2], b[3], 1.6), b[1], {"steam": 14, "hearts": 9, "stars": 16, "gears": 14}.get(b[1], 60))
			if b[1] in ["stars", "hearts"]: Snd.play("sparkle", 1.1, 0.7)
		"on": await _on(b[1], b[2], b[3] if b.size() > 3 else "pop")
		"off":
			var q := people[b[1]]
			q.face_to(true)
			q.walk_to(Vector3(q.position.x + 9.0, 9.0, 1.0), 12.0)
			await rest(0.8)
		"jump": people[b[1]].jump()
		"turn": people[b[1]].face_to(b[2])
		"dance": _dance = people[b[1]]
		"thing": await _bring(b[1], b[2])
		"kip", "tess": await _kip(b[0], b)
		"give": await _give(b[1], b[2])
		"gift": await _gift(b[1], b[2])
		"feather": await _find("feather", b[1])
		"plan": await _find("map", b[1])
		"find": await _find(b[1], b[2])
		"shadow": _shadow()
		"nest":
			var n := Place.nest_mesh()
			n.position = Vector3(b[1], Place.LEDGE, 0.4)
			Plate.under(n, 3.4)
			n.scale = Vector3.ONE * 1.25
			add_child(n)


func _say(id: String) -> void:
	var who := Lines.who(id)
	for w in people:
		people[w].talking = w == who
		people[w].lit = 1.0 if w == who or not people.has(who) else 0.8
	if people.has(who):
		var m := people[who].mouth()
		for k: Kip in [kip, tess]:
			if k: k.watch(m)
	Snd.say(id)
	_hurry = false
	if Game.it.quick: await get_tree().process_frame
	else:
		await get_tree().process_frame
		if Snd.speaking == "":       # voices are off: time enough to read
			var end := Time.get_ticks_msec() + 1200 + Lines.words(id).length() * 45
			words.hold(id)
			while Time.get_ticks_msec() < end and not _hurry and not _over: await get_tree().process_frame
			words.hold("")
		while Snd.speaking == id and not _over: await get_tree().process_frame
	for w in people:
		people[w].talking = false
		people[w].lit = 1.0
	if not _over: await rest(0.22)


func _on(who: String, x: float, how: String) -> void:
	var p := Puppet.new(who)
	people[who] = p
	add_child(p)
	var to := Vector3(x, Place.FEET, _z() - 0.02 * people.size())
	match how:
		"pop": p.position = to
		"L", "R", "door":
			p.position = to + Vector3(-10.0 if how == "L" else 8.5, 0, 0)
			if how == "door":
				p.position = Vector3(12.5, to.y, to.z)
			p.walk_to(to, 9.0)
			p.face_to(how == "L")
			Snd.play("swish", 0.8, 0.4)
			await rest(0.9)
			for i in 40:      # nobody speaks before they are here, however slow the machine
				if not p.walking() or Game.it.quick: break
				await get_tree().create_timer(0.05).timeout
				if leaving: return
			p.face_to(x < 0.0)
			return
		"up":
			to = Vector3(x, Place.LEDGE, 0.7)
			p.position = to + Vector3(7, 8, 0)
			p.walk_to(to, 12.0)
			p.face_to(false)
			Snd.play("flap")
			await rest(1.0)
		"ledge":
			p.position = Vector3(x, Place.LEDGE, 0.7)
			Plate.under(p, p.wide * 1.1)
		"window":
			p.position = Vector3(x, 0.15, -2.95)
			p.scale = Vector3.ONE * 0.62
		"nest": p.position = Vector3(x, Place.LEDGE + 0.75, 0.3)
		"clock":
			p.position = Vector3(x, Place.LEDGE + 2.0, 0.6)
			p.scale = Vector3.ONE * 0.05
			create_tween().tween_property(p, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			create_tween().tween_property(p, "position", Vector3(x, Place.LEDGE + (thing.mesh as QuadMesh).size.y * 0.93 if thing else 0.0, 0.7), 0.45)
			Snd.play("sproing")
	# people on the right look to the left, towards Kip
	p.face_to(x < 0.0 if who != "nana" else true)
	p.flip = p._side


func _bring(what: String, x: float) -> void:
	thing = Puppet.picture("res://art/things/%s%s.webp" % [what, "_lit" if arg.ends_with("r") else ""], THINGS[what])
	add_child(thing)
	_thing_t = 0.0
	thing.position = Vector3(x, Place.LEDGE, 0.62)
	Plate.under(thing, (thing.mesh as QuadMesh).size.x * 1.15)
	Snd.play("clunk", 0.8)
	Snd.play("obj_" + what, 1.0, 0.0001)
	await rest(0.6)


func _kip(who: String, b: Array) -> void:
	var k := kip if who == "kip" else tess
	if k == null:
		k = Wear.kip() if who == "kip" else Wear.tess()
		k.scale = Vector3.ONE * 1.3
		add_child(k)
		if who == "kip": kip = k
		else: tess = k
		k.position = Vector3(float(b[2]) if b.size() > 2 and b[2] is float else -1.5, Place.LEDGE, 1.25)
		k.face = 0.3
	match b[1]:
		"in":
			var to := Vector3(b[2], Place.LEDGE, 1.25)
			k.position = to + Vector3(-1.6, -2.4, 0.4)
			k.hop_to(to, 2.2, 0.6)
			Snd.play("robot_" + ("classic" if who == "kip" else "musicbox"), 1.0, 0.5)
			await rest(0.7)
			k.face = 0.35 if float(b[2]) < 2.0 else -0.35
		"asleep":
			k.position = Vector3(b[2], Place.LEDGE, 1.25)
			k.mood = "sleep"
		"walk": k.walk_to(b[2])
		"hop":
			k.hop_to(Vector3(b[2], Place.LEDGE, 1.25))
			await rest(0.6)
		"mood": k.mood = b[2]
		"cheer":
			k.cheer()
			Snd.play("robot_chirpy", 1.0, 0.6)
		"watch":
			if b[2] == "thing" and thing: k.watch(thing.position + Vector3(0, 1.4, 0))
			elif b[2] == "window": k.watch(Vector3(-8, 2, -3))
			elif people.has(b[2]): k.watch(people[b[2]].mouth())
		"into":
			if thing:
				for q: Kip in [tess, kip]:
					if q == null: continue
					q.hop_to(thing.position + Vector3(0, 1.3, 0.3), 1.8, 0.55)
					create_tween().tween_property(q, "scale", Vector3.ONE * 0.15, 0.5)
					Snd.play("sproing")
					await rest(0.5)
					q.visible = false
				eye = Vector3(thing.position.x, thing.position.y + 1.4, 6.0)
				Snd.play("whoosh")
				await rest(0.45)
		_:
			if b[1] in ["wave", "nod", "shake", "think", "push", "polish", "shiver"]: k.do(b[1])


## A thing shows itself large in the middle, turning, and then goes where it belongs.
func _present(n: Node3D, from: Vector3, big := 1.6) -> void:
	add_child(n)
	n.position = from
	n.scale = Vector3.ONE * 0.05
	n.rotation.y = -1.3
	var g := Parts.glow(Color(1, 0.86, 0.5), 3.4)
	Parts.shine(g, 0.4)
	n.add_child(g)
	g.position.z = -0.4
	var t := create_tween().set_parallel()
	t.tween_property(n, "position", Vector3(eye.x + 0.2, eye.y + 1.0, 3.2), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "scale", Vector3.ONE * big, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "rotation:y", 0.0, 1.1).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await rest(1.25)


func _away(n: Node3D, to: Vector3) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(n, "position", to, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(n, "scale", Vector3.ONE * 0.3, 0.4)
	await rest(0.42)
	n.queue_free()


func _give(what: String, who: String) -> void:
	_found(what)
	var n := Treasure.make(what)
	Snd.play("sparkle")
	await _present(n, kip.position + Vector3(0, 1.4, 0.4), 1.7)
	var p := people[who]
	await _away(n, p.position + Vector3(0, p.tall * 0.5, 0.6))
	p.jump()
	Snd.play("pop")
	await rest(0.25)


func _gift(kind: String, id: String) -> void:
	Wear.gift(kind, id)
	var n := Node3D.new()
	var m := Wear.show_thing(kind, id)
	n.add_child(m)
	m.position.y = -0.2
	Snd.play("fanfare")
	await _present(n, Vector3(0, 5, 0), 2.6)
	await _away(n, kip.position + Vector3(0, 1.6, 0.3))
	Wear.dress(kip)
	kip.rebuild()
	kip.boing()
	kip.cheer()
	Bits.throw(self, kip.position + Vector3(0, 1.5, 0.3), "stars", 14)
	await rest(1.1)


func _find(what: String, x: float) -> void:
	var n := Treasure.make(what)
	add_child(n)
	n.position = Vector3(x, 5.5, 1.6)
	n.scale = Vector3.ONE * 1.1
	if what == "map":
		n.position.y = Place.LEDGE + 0.6
		return
	var t := create_tween().set_parallel()
	t.tween_property(n, "position:y", Place.LEDGE + 1.1, 2.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "position:x", x - 0.8, 2.0).set_trans(Tween.TRANS_ELASTIC)
	t.tween_property(n, "rotation:z", 1.2, 2.0).set_trans(Tween.TRANS_BACK)
	await rest(1.9)
	if kip: kip.watch(n.position)


## Somebody with wings passes behind everybody. Nobody notices yet.
func _shadow() -> void:
	_bird = Puppet.picture("res://art/cast/magnus.webp", 2.2)
	add_child(_bird)
	(_bird.material_override as StandardMaterial3D).albedo_color = Color(0.1, 0.1, 0.2)
	_bird_t = 0.0
	Snd.play("flap", 1.1, 0.6)


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	_light_now = move_toward(_light_now, _light, dt * 1.6)
	_veil.color.a = (1.0 - _light_now) * 0.72
	if thing and _thing_t >= 0.0:
		_thing_t += dt
		var u := minf(_thing_t * 3.0, 1.0)
		thing.position.y = Place.LEDGE + (1.0 - u) * 3.5 + absf(sin(maxf(_thing_t - 0.33, 0.0) * 12.0)) * 0.5 * exp(-_thing_t * 5.0)
	if _dance:
		_dance.hop = absf(sin(_t * 4.6)) * 0.45
		_dance.rotation.z = sin(_t * 4.6) * 0.09
	if _bird_t >= 0.0:
		_bird_t += dt
		_bird.position = Vector3(-13 + _bird_t * 11.0, 2.2 + sin(_bird_t * 9.0) * 0.4, -2.7 if stage and stage.kind == "shop" else -5.0)
		_bird.scale.y = 1.0 + sin(_bird_t * 18.0) * 0.16
		if _bird.position.x > 14.0:
			_bird_t = -1.0
			_bird.queue_free()
