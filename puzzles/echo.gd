extends Puzzle
## A choir of hum-bugs. They sing a phrase; sing it back by touching them in the same order.
## lv: {notes: [scale steps], songs: [[bug, ...], ...]}

const MID := Vector2(0, 0.35)

var part := 0             # which phrase
var step := 0             # how much of it was sung back
var _bugs: Array[Node3D] = []
var _glow: Array[MeshInstance3D] = []
var _hop: Array[float] = []
var _show_t := -1.2       # the choir is singing: seconds into the phrase
var _shown := -1
var _lamps: Array[Parts.Lamp] = []
var _stick: Node3D
var _wait := 0.0
const PACE := 0.52


func build() -> void:
	var n: int = lv.notes.size()
	for i in n:
		var a := PI * (0.94 - 0.88 * i / maxf(n - 1, 1))
		var b := bug(i)
		b.position = Vector3(cos(a) * 4.1, MID.y - 0.9 + sin(a) * 2.35, 0.2)
		b.scale = Vector3.ONE * (1.35 if n < 6 else 1.2)
		add_child(b)
		_bugs.append(b)
		_hop.append(0.0)
		var g := Parts.glow(Color(Parts.SEVEN[i]), 3.6)
		g.position = b.position + Vector3(0, 0, -0.4)
		add_child(g)
		Parts.shine(g, 0.0)
		_glow.append(g)
		var perch := Kit.once("perch", func(k: Kit) -> void:
			k.mat("brass").post(0.62, 0.5, -0.12, 0.0, 0.04, 26)
			k.tube([Vector3(0, -0.1, 0), Vector3(0, -0.5, -0.3)], 0.07))
		perch.position = b.position + Vector3(0, -0.62 * b.scale.x, 0)
		add_child(perch)
	for i in lv.songs.size():
		var l := Parts.Lamp.new("#ffd35c", 0.2)
		l.position = Vector3((i - (lv.songs.size() - 1) * 0.5) * 0.8, 3.35, 0)
		add_child(l)
		_lamps.append(l)
	# the conductor's stick: a touch makes the choir sing again
	_stick = Node3D.new()
	_stick.position = Vector3(0, -0.55, 0.3)
	_stick.add_child(Kit.once("horn", func(k: Kit) -> void:
		k.mat("gold").put(Vector3.ZERO, Basis(Vector3.RIGHT, PI / 2)).lathe([Vector2(0.62, 0.42), Vector2(0.5, 0.3), Vector2(0.24, 0.12), Vector2(0.12, -0.2)], 28, true)
		k.put(Vector3.ZERO).mat("plain:#4a2f1c").disc(0.44, 0.24, 0.26, 0.0, 26)
		k.mat("#e8503c").disc(0.16, 0.24, 0.34, 0.03)))
	add_child(_stick)
	var r := Parts.ring(2.0)
	_stick.add_child(r)
	r.position.z = -0.2
	r.name = "ring"


static func bug(i: int) -> Node3D:
	return Kit.once("humbug%d" % i, func(k: Kit) -> void:
		k.mat(Parts.SEVEN[i]).ball(Vector3(0, 0, 0), 0.5, Vector3(1.0, 1.05, 0.85), 14, 24)
		k.mat("#2b2420")
		for y: float in [-0.22, 0.02]:
			k.torus(Vector3(0, y, 0), 0.5 * sqrt(1.0 - pow(y / 0.53, 2)) * 0.99, 0.045, Vector3.UP, 26, 6)
		k.mat("cream").ball(Vector3(0, 0.3, 0.26), 0.3, Vector3(1.1, 0.8, 0.7))
		k.mat("#1b1512")
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(0.12 * s, 0.34, 0.46), 0.055, Vector3(1, 1.3, 0.6))
			k.tube([Vector3(0.12 * s, 0.5, 0.1), Vector3(0.2 * s, 0.75, 0.12), Vector3(0.34 * s, 0.84, 0.16)], 0.028)
			k.ball(Vector3(0.34 * s, 0.84, 0.16), 0.07)
		k.torus(Vector3(0, 0.2, 0.46), 0.045, 0.018)
		k.mat("glass:#e8f4ff90")
		for s: float in [-1.0, 1.0]:
			k.put(Vector3(0.52 * s, 0.22, -0.12), Basis(Vector3.BACK, -0.9 * s)).ball(Vector3.ZERO, 0.24, Vector3(0.75, 1.7, 0.15), 8, 14)
		k.put(Vector3.ZERO).mat("cream").put(Vector3(0, -0.1, 0.4))
		Parts.mark(k, i, 0.13, 0.0, 0.06)
		k.put(Vector3.ZERO))


func _sing(i: int, loud := 1.0) -> void:
	_hop[i] = 1.0
	Snd.note(int(lv.notes[i]), "bug", loud)


func _again() -> void:
	step = 0
	_show_t = -0.5
	_shown = -1


func press(f: Finger) -> bool:
	var q := f.on(0.3)
	if q.distance_to(Vector2(_stick.position.x, _stick.position.y)) < 0.85:
		_again()
		return true
	for i in _bugs.size():
		if q.distance_to(Vector2(_bugs[i].position.x, _bugs[i].position.y)) < 0.95:
			if done:
				_sing(i)
				return true
			_touch(i)
			return true
	return false


func _touch(i: int) -> void:
	_show_t = 99.0
	_sing(i)
	if i == int(lv.songs[part][step]):
		step += 1
		if step == lv.songs[part].size():
			step = 0
			part += 1
			_lamps[part - 1].on = true
			Snd.play("ding", 1.0 + part * 0.12, 0.7)
			_show_t = -1.0
			_shown = -1
			check()
	else:
		_wait = 0.0
		step = 0
		_show_t = -0.9
		_shown = -1
		Snd.play("giggle", 1.2, 0.5)


func solved_now() -> bool:
	return part >= lv.songs.size()


func save_state() -> Variant:
	return null


func undo() -> void:
	_again()


func hint() -> Dictionary:
	var i := int(lv.songs[part][step])
	return {from = _bugs[i].position, run = func() -> void: _touch(i)}


func tick(dt: float) -> void:
	if not done and part < lv.songs.size():
		var song: Array = lv.songs[part]
		if _show_t < 50.0:
			_show_t += dt
			var k := floori(_show_t / PACE)
			if _show_t >= 0.0 and k != _shown and k < song.size():
				_shown = k
				_sing(int(song[k]), 0.8)
			if k > song.size():
				_show_t = 99.0
	elif done:
		# the whole song together
		_wait += dt
		var all: Array = lv.songs[-1]
		var k := int(_wait / 0.3)
		if k != _shown and k < all.size():
			_shown = k
			_sing(int(all[k]))
	for i in _bugs.size():
		_hop[i] = move_toward(_hop[i], 0.0, dt * 2.6)
		var h := sin(_hop[i] * PI)
		var s := 1.35 if _bugs.size() < 6 else 1.2
		_bugs[i].scale = Vector3(s * (1.0 - h * 0.1), s * (1.0 + h * 0.18), s)
		_bugs[i].rotation.z = sin(t * 1.7 + i * 2.0) * 0.05 + (sin(t * 8.0 + i) * 0.12 if done else 0.0)
		Parts.shine(_glow[i], h)
	var r := _stick.get_node("ring") as MeshInstance3D
	r.visible = not done
	Parts.shine(r, 0.35 + 0.2 * sin(t * 3.0))


func solve_all() -> void:
	super()
	for l in _lamps: l.now(true)


func finish() -> void:
	_wait = -0.6
	_shown = -1
